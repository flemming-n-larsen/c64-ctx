---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Fill any number of bytes, or a whole screen, with one value; bytes and cycles."
keywords: [memory clear, fill memory, clear screen, zero fill]
---

## facts
- For a fixed area, `STA address,X` with several stores in one loop is fastest: a whole screen in 6251 cycles, about 6 cycles per byte.
- For an address and length that are only known when the program runs, use `STA (pointer),Y`: about 11 cycles per byte.
- A loop that counts X down from 250 and stores four times fills exactly 1000 bytes. Filling 1024 bytes would overwrite the sprite pointers at `$07F8` to `$07FF`.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `fill` | X × 256 + Y bytes | A = value, X, Y, `ptr` | `ptr` is changed | 29 | 2839 |
| `screen` | 1000 bytes at `$0400` | A = value | X = 0 | 18 | 6251 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| area | routine | cycles |
|---|---|---:|
| 256 bytes | `fill` | 2839 |
| 1000 bytes | `fill` | 11039 |
| 1000 bytes | `screen` | 6251 |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=14000000

.const ptr = $fb                // address, low byte first

* = $0810
// Fill X:Y bytes (X = pages, Y = the rest) from ptr with A
fill: {
    sty rest
    ldy #0
    cpx #0
    beq last
page:
    sta (ptr),y
    iny
    bne page
    inc ptr+1
    dex
    bne page
last:
    ldy rest: #0
    beq done
!:  dey
    sta (ptr),y
    bne !-                      // STA does not change the flags from DEY
done:
    rts
}
fill_end:

// Fill the 1000 characters of a screen with A
screen: {
    ldx #250
!:  dex
    sta $0400,x
    sta $0400 + 250,x
    sta $0400 + 500,x
    sta $0400 + 750,x
    bne !-
    rts
}
screen_end:

// ---- test ----
.const area = $2000
.const n = $02
.const len = $03
.errorif fill_end - fill != 29, "size"
.errorif screen_end - screen != 18, "size"

start:
    TestInit()
    lda #0
    sta len
again:                          // lengths 0 to 1020, in steps of 4 pages / 256
    jsr clean
    lda #<area + 3
    sta ptr
    lda #>area
    sta ptr+1
    lda #0
    sta pages
    lda len
    asl
    rol pages
    asl
    rol pages
    tay
    ldx pages
    lda #$aa
    jsr fill
    lda #<area                  // 3 bytes before, len * 4 bytes, and the rest
    sta ptr
    lda #>area
    sta ptr+1
    ldy #0
    ldx #3
!:  lda (ptr),y
    cmp #$55
    Equal()
    jsr up
    dex
    bne !-
    ldx len
    beq after
!:  lda (ptr),y
    jsr up
    and (ptr),y
    jsr up
    and (ptr),y
    jsr up
    and (ptr),y
    jsr up
    cmp #$aa
    Equal()
    dex
    bne !-
after:
    lda (ptr),y
    cmp #$55
    Equal()
    inc len
    bne again

    ldx #0                      // 256 bytes: the numbers for the table
    stx ptr
    lda #>area
    sta ptr+1
    ldy #0
    ldx #1
    Timed(fill)
    Cycles(2839, 2839)
    lda #>area                  // 1000 bytes
    sta ptr+1
    ldx #3
    ldy #232
    Timed(fill)
    Cycles(11039, 11039)
    ldx #0                      // the screen: bytes 1000 to 1023 are kept
    lda #$55
!:  sta $0700,x
    inx
    bne !-
    lda #$20
    Timed(screen)
    Cycles(6251, 6251)
    ldx #250
!:  dex
    lda $0400,x
    and $0400 + 250,x
    and $0400 + 500,x
    and $0400 + 750,x
    cmp #$20
    Equal()
    cpx #0
    bne !-
    ldx #23
!:  lda $07e8,x
    cmp #$55
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
up: inc ptr
    bne !+
    inc ptr+1
!:  rts
clean:
    ldx #0
    lda #$55
!:  sta area,x
    sta area + $100,x
    sta area + $200,x
    sta area + $300,x
    sta area + $400,x
    inx
    bne !-
    rts
pages: .byte 0

#import "measure.asm"
```

## constraints
- `ptr` MUST be in zero page.
- `fill` takes 0 to 65535 bytes. X = 0 and Y = 0 fills nothing.
- Even `screen` takes about a third of a PAL frame. Do it while the screen is off, or below the picture.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `fill`: 256 lengths from 0 to 1020 bytes, with a check of the bytes before and after. `screen`: all 1000 bytes, and the 24 after it are kept.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that filled 249 bytes in each part.

## links
- copy: [memory-move.md](memory-move.md)
- faster still: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
