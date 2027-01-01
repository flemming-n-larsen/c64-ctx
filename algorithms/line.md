---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Draw a line between two dots: 175 bytes, 36 to 50 cycles per dot."
keywords: [line, Bresenham, wireframe, vector graphics, draw line]
---

## facts
- Bresenham's way: go one dot along the long side each time. Add up how much the short side is behind, and take a step there when it is a whole dot. There is no multiplication and no division.
- The picture is made of 16 × 16 characters, with character 0 to 15 in the first column. Then the 128 lines of a column stand after one another in memory, and Y goes straight down through them.
- Around the picture, the color RAM has the color of the background. So all 256 characters can be used for the picture.
- Two such pictures at `$3000` and `$3800` make a moving picture without flicker: see [3d-math.md](3d-math.md).

![32 lines from one point to all sides, light green on black](../images/lines.png)

The same, larger. Lines near 45 degrees are thinner, because their dots are farther apart.

![The lines three times as large, with single dots visible](../images/lines-zoom.png)

## lookup
| line | dots | cycles | cycles per dot |
|---|---:|---:|---:|
| flat, 0 down | 128 | 5471 | 43 |
| flat, 64 down | 128 | 5727 | 45 |
| 45 degrees | 128 | 6358 | 50 |
| steep, 64 to the right | 128 | 5413 | 42 |
| straight down | 128 | 4433 | 35 |
| short: 4 right, 2 down | 5 | 307 | 61 |

Emptying the 2048 bytes takes 10883 cycles.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const ptr = $fb
.const mask = $fd
.const error = $fe
.const dx = $f7
.const dy = $f8
.const x1 = $f3                 // all 0 to 127
.const y1 = $f4
.const x2 = $f5
.const y2 = $f6
.const buffer = $3000           // 2048 bytes: 16 columns of 128 lines

* = $0810
// A line from x1,y1 to x2,y2, both ends drawn. Changes x1, y1, x2, y2.
line: {
    lda x2
    cmp x1
    bcs !+                      // always from left to right
    ldx x1
    stx x2
    sta x1
    lda y2
    ldx y1
    stx y2
    sta y1
    lda x2
!:  sec
    sbc x1
    sta dx
    lda x1                      // column x1/8, 128 bytes each
    lsr
    lsr
    lsr
    lsr
    ora #>buffer
    sta ptr+1
    lda #0
    ror
    sta ptr
    lda x1
    and #7
    tax
    lda bits,x
    sta mask
    ldx #INY
    lda y2
    sec
    sbc y1
    bcs !+
    eor #$ff
    adc #1
    ldx #DEY
!:  sta dy
    stx flat.step
    stx steep.step
    ldy y1
    cmp dx
    bcs steep
}
flat: {                         // one step to the right for each dot
    lda dx
    tax
    inx
    lsr
    sta error
dot:
    lda (ptr),y
    ora mask
    sta (ptr),y
    dex
    beq done
    lda error
    sec
    sbc dy
    bcs !+
    adc dx
step:
    iny                         // or DEY
!:  sta error
    lsr mask
    bcc dot
    ror mask                    // next column
    lda ptr
    eor #$80
    sta ptr
    bmi dot
    inc ptr+1
    bne dot
done:
    rts
}
steep: {                        // one step up or down for each dot
    tax
    inx
    lsr
    sta error
dot:
    lda (ptr),y
    ora mask
    sta (ptr),y
    dex
    beq done
step:
    iny                         // or DEY
    lda error
    sec
    sbc dx
    sta error
    bcs dot
    adc dy
    sta error
    lsr mask
    bcc dot
    ror mask
    lda ptr
    eor #$80
    sta ptr
    bmi dot
    inc ptr+1
    bne dot
done:
    rts
}
line_end:
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1

clear: {
    lda #0
    ldx #127
!:  .for (var i = 0; i < 16; i++) sta buffer+i*128,x
    dex
    bpl !-
    rts
}
clear_end:

// 16 x 16 characters in the middle: character 0 to 15 is the first column
window: {
    ldx #0
!:  lda #BLACK                  // around the window: characters in the background color
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    ldx #15
!:  .for (var y = 0; y < 16; y++) {
        lda columns,x
        ora #y
        sta $0400+(y+4)*40+12,x
        lda #LIGHT_GREEN
        sta $d800+(y+4)*40+12,x
    }
    dex
    bmi !+
    jmp !-
!:  lda #$1c                    // screen $0400, characters $3000
    sta $d018
    rts
columns: .fill 16, i * 16
}

// ---- test ----
.const n = $02
.errorif line_end - line != 175, "size"
.errorif clear_end - clear != 56, "size"

.macro Line(ax, ay, bx, by) {
    lda #ax
    sta x1
    lda #ay
    sta y1
    lda #bx
    sta x2
    lda #by
    sta y2
}
.macro Try(ax, ay, bx, by, cycles) {
    Line(ax, ay, bx, by)
    Timed(line)
    Cycles(cycles, cycles)
}
start:
    TestInit()
    lda #BLACK
    sta $d020
    sta $d021
    jsr window
    Timed(clear)
    Cycles(10883, 10883)
    Try(0, 0, 127, 0, 5471)
    Try(0, 0, 127, 64, 5727)
    Try(0, 0, 127, 127, 6358)
    Try(0, 0, 64, 127, 5413)
    Try(0, 0, 0, 127, 4433)
    Try(60, 60, 64, 62, 307)
    jsr clear
    lda #0                      // 32 lines from the middle to all sides
    sta n
fan:
    ldy n
    lda #64
    sta x1
    sta y1
    lda end_x,y
    sta x2
    lda end_y,y
    sta y2
    tya
    and #1                      // every second line in the other direction
    beq !+
    lda x2
    ldx x1
    stx x2
    sta x1
    lda y2
    ldx y1
    stx y2
    sta y1
!:  jsr line
    inc n
    lda n
    cmp #32
    bne fan
    lda #$1b
    sta $d011
    jsr test_line
    jsr test_line
shot:                           //! image: pal=3fc39aa139a870d1
                                //! picture: images/lines.png
                                //! zoom: images/lines-zoom.png from=images/lines.png area=128,65,130,132 scale=3
    jsr test_line
passed:                         //! pal: line=100 hits>=100
    jmp *-3

end_x: .fill 32, round(64 + 62 * cos(i * PI / 16))
end_y: .fill 32, round(64 + 62 * sin(i * PI / 16))

#import "measure.asm"
```

## constraints
- Both ends MUST be inside the picture: 0 to 127. There is no clipping.
- `buffer` MUST be at `$x000` or `$x800`, and be a place where the VIC-II sees RAM: not `$1000` or `$9000`.
- The routine changes itself: `INY` or `DEY` is written into the loops. It MUST be in RAM.
- The dots are set with `ORA`. To take a line away again, empty the picture.
- Unrolled code for each kind of slope is faster, but takes much more memory. This routine is made to be short.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The picture was compared with the exact lines: all 1737 dots are at most half a dot from a line, and no dot is missing.
- `image:` locks the picture.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy where the columns come in a wrong order.

## links
- a pixel anywhere on the whole screen: [../graphics/plot.md](../graphics/plot.md)
- turning cube with this routine: [3d-math.md](3d-math.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
