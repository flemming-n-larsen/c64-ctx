---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Mandelbrot and Julia sets on the whole screen in about 32 seconds each, only with squares."
keywords: [fractal, Mandelbrot, Julia set, table of squares, fixed point]
---

## facts
- For each pixel, a point z is moved again and again: z = z² + c. If it gets more than 2 away from 0, it is outside, and the number of steps gives the color. If it is still near after 24 steps, it belongs to the set.
- **Mandelbrot:** c is the pixel. **Julia:** c is the same for all pixels, and z starts at the pixel. The loop is the same.
- In numbers: new x = x² − y² + cx, new y = 2xy + cy.
- No multiplication is needed, because 2xy = (x + y)² − x² − y². All three are squares, and squares come from a table.
- Numbers are two bytes, where 1024 is 1.0, and always even. So a number is at the same time the distance from the middle of the table to its square.
- Half of each picture is free: Mandelbrot is the same above and below the middle, and a Julia set is the same when it is turned half round.

## lookup
| | cycles | seconds on PAL |
|---|---:|---:|
| Mandelbrot, 160 × 200 pixels | 31,630,000 | 32 |
| Julia, 160 × 200 pixels | 30,920,000 | 31 |
| table of squares, 16 KB, made when the program starts | under 1,000,000 | under 1 |

| to change | where |
|---|---|
| more detail at the edge, slower | `STEPS` |
| zoom | `STEP_X`, `STEP_Y`: MUST be even |
| the Julia set | `CX`, `CY`. 1024 is 1.0 |

## pictures
| Mandelbrot | Julia, c = −0.8 + 0.156i |
|---|---|
| ![The Mandelbrot set in black, with blue and white bands around it](../images/mandelbrot.png) | ![Black spirals, with blue and white bands around them](../images/julia.png) |

## examples
It draws for a minute.

The whole program: [../examples/effects/fractals.asm](../examples/effects/fractals.asm)

The most important lines:

```kickass excerpt
.const BITMAP  = $e000
.const SCREEN  = $c000
.const squares = $6000                  // 16 KB: the square of every number from -8 to 8
.const STEPS   = 24                     // so many steps without leaving: the point belongs to the set
// ...
// Is the point at px, py in the set? Out: A = 0, or the color 1 to 3
point: {
    lda px
    sta x
    lda px+1
    sta x+1
    lda py
    sta y
    lda py+1
    sta y+1
    ldy #1
    ldx #STEPS
step:
    lda x                               // xx = x * x
    sta ptr
    lda x+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    lda (ptr),y
    sta xx+1
    dey
    lda (ptr),y
    sta xx
    lda y                               // yy = y * y
    sta ptr
    lda y+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    lda (ptr),y
    sta yy
    iny
    lda (ptr),y
    sta yy+1
    lda xx                              // outside when xx + yy is 4 or more
    clc
    adc yy
    sta sum
    lda xx+1
    adc yy+1
    cmp #>(4 * ONE)
    bcs outside
    sta sum2
    lda x                               // y = (x + y) * (x + y) - xx - yy + cy, which is 2xy + cy
    adc y
    sta ptr
    lda x+1
    adc y+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    dey
    lda (ptr),y
    sec
    sbc sum: #0
    sta y
    iny
    lda (ptr),y
    sbc sum2: #0
    sta y+1
    lda y
    clc
    adc cy
    sta y
    lda y+1
    adc cy+1
    sta y+1
    lda xx                              // x = xx - yy + cx
    sec
    sbc yy
    sta x
    lda xx+1
    sbc yy+1
    sta x+1
    lda x
    clc
    adc cx
    and #$fe
    sta x
    lda x+1
    adc cx+1
    sta x+1
    lda y
    and #$fe
    sta y
    dex
    beq inside
    jmp step
inside:
    txa                                 // in the set
    rts
outside:
    lda colors,x
    rts
}
```

## constraints
- The table takes 16 KB, for numbers from −8 to 8. It MUST start on a page.
- The smallest step between two numbers is 2, which is 1/512. Here a pixel is 24 wide and 12 high, so a zoom of more than 6 times gives the same point to several pixels.
- `STEPS` is the time for every pixel that belongs to the set, so large black areas are the slowest part.
- The mirror works only when the picture is in the middle: y = 0 between line 99 and 100, and for Julia also x = 0 between pixel 79 and 80.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- Both pictures were compared with the same calculation on a PC: 0 wrong pixels of 32,000. Against a calculation with exact numbers, 504 and 498 pixels are different.
- The Julia picture is checked with its hash.
- `scripts/test-vice.ps1` runs the program. It compares the hash of the last picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that adds the wrong part of c.

## links
- other fast multiplications: [../math/multiply.md](../math/multiply.md)
- numbers with a fraction: [../math/fixed-point.md](../math/fixed-point.md)
- colors in a bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
