---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Color bars: a new border and background color on every raster line, with tested code."
keywords: [rasterbars, color bars, copper bars, raster splits, border color]
---

# Raster bars
Bars of color across the screen and the border, made by changing two color registers on every raster line. You can move the bars by changing one table of colors.

## facts
- To make raster bars, write a new color to `$D020` (border) and `$D021` (background) once per raster line. The colors come from a table.
- You do not have to open the borders, because `$D020` colors the closed border.
- To keep the edges clean, write both colors while the beam is outside the visible picture. On the 8565 this also hides the [gray dots](../vic/gray-dots.md).
- A normal PAL line has 63 cycles for the CPU. On a bad line, where the VIC-II takes cycles for itself, the code below has only 20. The two kinds of line therefore need different code. The example has no loop: it writes out the code for every line.

## pictures
![Gray bars across screen and border](../images/rasterbars.png)

| line | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| color | ![black](../images/color-0.png) 0 | ![dark gray](../images/color-b.png) 11 | ![medium gray](../images/color-c.png) 12 | ![light gray](../images/color-f.png) 15 | ![white](../images/color-1.png) 1 | ![light gray](../images/color-f.png) 15 | ![medium gray](../images/color-c.png) 12 | ![dark gray](../images/color-b.png) 11 |

The table repeats every 8 lines.

## examples
The whole program: [../examples/effects/rasterbars.asm](../examples/effects/rasterbars.asm)

The most important lines:

```kickass excerpt
.const LINE  = 41               // stable raster: irq1 here, irq2 on the next line
.const FIRST = 44               // first coloured line
.const COUNT = 64
.const DELAY = 11
.const PAD   = 1
// ...
stable:
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    .for (var i = 0; i < COUNT; i++) {
        lda colors,x            // 4 cycles
        sta $d020               // 4
        sta $d021               // 4
        inx                     // 2
        .if (((FIRST + i) & 7) == 3 && FIRST + i >= 51) {
            .fill 3, NOP        // bad line: 20 cycles, the VIC takes the rest
        } else {
            .fill 23, NOP       // 14 + 49 = 63 cycles
            bit $00
        }
    }
    lda #14
    sta $d020
    lda #6
    sta $d021
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
```

## constraints
- To move the bars, change the color table once per frame.
- The bars start at `FIRST`. The check for bad lines in the `.if` is made for YSCROLL 3, where the first bad line is 51. Change the check if you change `$D011`.
- The code on a bad line must take 20 cycles. With 22 cycles the lines after it slide, and colors change in the middle of the picture.
- Sprites on these lines take cycles too, so you then need to count the cycles again.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the picture was locked, all 64 lines were checked: each line has one color over the full width of 384 pixels, border included, and the colors follow the table.
- A copy with `DELAY` = 12 fails the test, as it should.

## links
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- colors: [../colors/README.md](../colors/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Bruce Vrieling, [C= Hacking 3](http://www.ffd2.com/fridge/chacking/c=hacking3.txt), "Rasters - What They Are and How to Use Them"
