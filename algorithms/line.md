---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Draw a line between two dots: 175 bytes, 35 to 50 cycles per dot in long lines."
keywords: [line, Bresenham, wireframe, vector graphics, draw line]
---

# Draw a line
A routine that draws a straight line between any two dots in a picture of 128 × 128 dots. The picture is made of characters, and two of them give moving graphics without flicker.

## facts
- The routine uses Bresenham's method. It goes one dot along the long side each time and adds up how far the short side is behind. When that reaches a whole dot, it takes a step there too. There is no multiplication and no division.
- The picture is made of 16 × 16 characters, with characters 0 to 15 in the first column. This puts the 128 lines of a column one after another in memory, so Y counts straight down through them.
- Around the picture, the color RAM has the same color as the background, so the picture can use all 256 characters.
- Two such pictures, at `$3000` and `$3800`, give a moving picture without flicker: see [3d-math.md](3d-math.md).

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
The whole program: [../examples/algorithms/line.asm](../examples/algorithms/line.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- Both ends MUST be inside the picture: 0 to 127. There is no clipping.
- `buffer` MUST be at `$x000` or `$x800`, in a place where the VIC-II sees RAM: not `$1000` or `$9000`.
- The routine changes its own code: it writes `INY` or `DEY` into the loops. It MUST therefore be in RAM.
- The routine sets dots with `ORA`. To take a line away, empty the picture.
- Unrolled code for each kind of slope is faster, but takes much more memory. This routine is made to be short.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The picture was compared with the exact lines. All 1737 dots are at most half a dot from a line, and no dot is missing.
- `image:` locks the picture.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy where the columns come in a wrong order fails the test, as it should.

## links
- a pixel anywhere on the whole screen: [../graphics/plot.md](../graphics/plot.md)
- turning cube with this routine: [3d-math.md](3d-math.md)
- your own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
