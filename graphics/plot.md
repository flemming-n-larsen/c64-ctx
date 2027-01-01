---
type: reference
domain: graphics
granularity: recipe
verified: vice
summary: "Set one pixel anywhere in a bitmap: 40 cycles in hires, 74 in multicolor. And where its byte is."
keywords: [plot, pixel, bitmap address, set pixel, hires, multicolor, 320x200]
---

## facts
- A bitmap is not stored line by line. 8 bytes make one cell of 8 × 8 pixels, from top to bottom. Then comes the cell to the right of it.
- So the byte is `bitmap + 320 × (y / 8) + 8 × (x / 8) + (y AND 7)`, and the bit is `$80 >> (x AND 7)`.
- A table for each y holds everything that depends on y. What is left is x without its lowest 3 bits, and that is at once the distance to the right byte: 8 × (x / 8).
- So X goes into Y with one `AND #$F8`, and nothing has to be multiplied or shifted.
- x goes up to 319 and needs a ninth bit. It is added to the high byte of the address.
- In multicolor, a dot is two pixels: 160 × 200. The dot has two bits, and the old ones must be removed first.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `plot` | one pixel in hires | X = low byte of x, `x_high` = high byte, Y = y | the bitmap | 25 | 40–42 |
| `plot_multi` | one dot in multicolor | A = bit pair 0–3, X = x from 0 to 159, Y = y | the bitmap | 52 | 74–80 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| step | bytes further |
|---|---:|
| one line down, inside the cell | 1 |
| one line down, from line 7 to the next cell | 313 |
| 8 pixels to the right | 8 |
| 8 lines down | 320 |

| to | instead of `ORA bit_of,X` |
|---|---|
| remove a pixel | `AND` with a table of the other 7 bits |
| turn it round | `EOR bit_of,X` |

## pictures
![Five ellipses around the middle of the screen, drawn pixel by pixel](../images/plot.png)

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=56000000

.const BITMAP = $2000
.const SCREEN = $0400
.const p = $fb
.const x_high = $fd             // 0, or 1 for x = 256 to 319

* = $0810
// One pixel in a hires bitmap. X = low byte of x, x_high = high byte, Y = y from 0 to 199
plot: {
    lda row_low,y
    sta p
    lda row_high,y
    clc
    adc x_high
    sta p+1
    txa
    and #$f8                    // the 8 bytes of a cell lie together: column * 8
    tay
    lda (p),y
    ora bit_of,x
    sta (p),y
    rts
}
plot_end:

// One dot in a multicolor bitmap. A = bit pair 0 to 3, X = x from 0 to 159, Y = y
plot_multi: {
    stx x
    asl
    asl
    sta pair
    lda row_low,y
    sta p
    lda row_high,y
    sta p+1
    txa
    asl                         // a dot is two pixels: column * 8 again
    bcc !+
    inc p+1
!:  and #$f8
    tay
    lda x: #0
    and #3
    tax
    lda (p),y
    and clear,x                 // remove the old dot
    sta keep
    txa
    ora pair: #0
    tax
    lda dots,x
    ora keep: #0
    sta (p),y
    rts
}
plot_multi_end:

row_low:  .fill 200, <(BITMAP + floor(i/8)*320 + (i & 7))
row_high: .fill 200, >(BITMAP + floor(i/8)*320 + (i & 7))
clear:    .byte %00111111, %11001111, %11110011, %11111100
dots:     .for (var c = 0; c < 4; c++) .fill 4, c << (6 - 2*i)
.align $100
bit_of:   .fill 256, $80 >> (i & 7)

// ---- test: every pixel, and every dot with all four pairs. The address is found by counting ----
.errorif plot_end - plot != 25, "size"
.errorif plot_multi_end - plot_multi != 52, "size"
.const e = $02                  // the byte where the pixel must be
.const line = $04               // the byte for x = 0 on this line
.const y = $06
.const xl = $07
.const old = $09
.const pair = $0a

start:
    TestInit()
    jsr wipe
    jsr first_line
lines:
    lda #0
    sta xl
    sta x_high
    lda line
    sta e
    lda line+1
    sta e+1
pixels:
    ldy #0
    lda (e),y
    sta old
    ldx xl
    ldy y
    Timed(plot)
    lda xl                      // old byte with one more bit
    and #7
    tax
    lda old
    ora bits,x
    ldy #0
    cmp (e),y
    Equal()
    inc xl
    bne !+
    inc x_high
!:  lda xl
    and #7
    bne !+
    lda e                       // next cell
    clc
    adc #8
    sta e
    bcc !+
    inc e+1
!:  lda x_high
    beq pixels
    lda xl
    cmp #<320
    bne pixels
    jsr next_line
    bne lines
    Cycles(40, 42)
    jsr full                    // all bits set, and nothing outside
    lda #3
    sta pair
pairs:
    jsr first_line
mlines:
    lda #0
    sta xl
    lda line
    sta e
    lda line+1
    sta e+1
mdots:
    lda pair
    ldx xl
    ldy y
    Timed(plot_multi)
    inc xl
    lda xl
    and #3
    bne !+
    ldy #0
    ldx pair                    // four dots of the same color in this byte
    lda four,x
    cmp (e),y
    Equal()
    lda e
    clc
    adc #8
    sta e
    bcc !+
    inc e+1
!:  lda xl
    cmp #160
    bne mdots
    jsr next_line
    bne mlines
    dec pair
    bmi !+
    jmp pairs
!:  Cycles(74, 80)

    // a picture: circles around the middle
    jsr wipe
    ldx #0
    lda #$10
!:  sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    .for (var r = 0; r < 5; r++) {
        ldx #0
ring:   stx xl
        lda ring_low + r*$100,x
        ldy ring_y + r*$100,x
        sta old
        lda ring_high + r*$100,x
        sta x_high
        ldx old
        jsr plot
        ldx xl
        inx
        bne ring
    }
    lda #0
    sta $d020
    lda #$18
    sta $d018
    lda #$3b
    sta $d011
    jsr test_line
    jsr test_line
shot:                           //! image: pal=397e3e341d0748e0
                                //! picture: images/plot.png
    jsr test_line
passed:                         //! pal: line=100 hits>=1
    jmp *-3
wipe: {
    lda #<BITMAP
    sta e
    lda #>BITMAP
    sta e+1
    ldx #32
    lda #0
    tay
!:  sta (e),y
    iny
    bne !-
    inc e+1
    dex
    bne !-
    rts
}
first_line:
    lda #<BITMAP
    sta line
    lda #>BITMAP
    sta line+1
    lda #0
    sta y
    rts
next_line: {                    // one byte further, and after 8 lines the next row of cells
    inc line
    bne !+
    inc line+1
!:  inc y
    lda y
    and #7
    bne !+
    lda line
    clc
    adc #<312
    sta line
    lda line+1
    adc #>312
    sta line+1
!:  lda y
    cmp #200
    rts
}
full: {
    lda #<BITMAP
    sta e
    lda #>BITMAP
    sta e+1
    ldy #0
next:
    lda e+1
    cmp #>(BITMAP + 8000)
    bne inside
    cpy #<(BITMAP + 8000)
    bcc inside
    lda (e),y
    Equal()
    jmp more
inside:
    lda (e),y
    cmp #$ff
    Equal()
more:
    iny
    bne next
    inc e+1
    lda e+1
    cmp #>(BITMAP + $2000)
    bne next
    rts
}
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1
four: .byte $00, $55, $aa, $ff
#import "measure.asm"
* = $5000
.function RX(r, i) .return round(160 + (r*30 + 35)*cos(toRadians(i*360/256)))
.function RY(r, i) .return round(100 + (r*14 + 35)*sin(toRadians(i*360/256)))
ring_low:  .for (var r = 0; r < 5; r++) .fill 256, <RX(r, i)
ring_high: .for (var r = 0; r < 5; r++) .fill 256, >RX(r, i)
ring_y:    .for (var r = 0; r < 5; r++) .fill 256, RY(r, i)
```

## constraints
- There is no check: x above 319 or y above 199 writes somewhere else.
- The tables `row_low`, `row_high` and `bit_of` take 656 bytes. `bit_of` MUST start on a page, or some calls take a cycle more.
- `plot` takes 42 cycles instead of 40 for some lines, because `row_low` and `row_high` cross a page here.
- For lines, circles and many pixels side by side, do not call this for each pixel. Walk from byte to byte: [../algorithms/line.md](../algorithms/line.md).
- The color comes from the cell: two colors in hires and four in multicolor, for 8 × 8 pixels. See [screen-modes.md](screen-modes.md).
- A bitmap under the KERNAL or the I/O area can be written at any time, but reading it needs `$01` changed first.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `plot` draws all 64,000 pixels. After each one the byte is compared, and its address is found by counting and not by the formula. At the end every bit is set, and nothing behind the bitmap has changed.
- `plot_multi` draws all 32,000 dots in all four bit pairs, and every byte is compared.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the ninth bit of x.

## links
- lines: [../algorithms/line.md](../algorithms/line.md)
- a smaller area where a column is 128 bytes in a row: [../display-modes/char-matrix.md](../display-modes/char-matrix.md)
- bitmap modes: [screen-modes.md](screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
