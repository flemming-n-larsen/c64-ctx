---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Fire in multicolor text mode: each cell is the mean of four cells below it, tested code."
keywords: [fire, flames, heat, neighbour mean, multicolor characters, dithering]
---

# Fire
Yellow, orange and red flames rise from a row of fuel at the bottom of the screen. The page shows how to calculate them in multicolor text mode, with the screen itself as the table of heat.

## facts
- Each character cell holds a heat value, 0–63. That value is also the character code, so screen RAM is the heat table.
- For every new picture, each cell becomes the mean of four cells, minus 1: the three cells below it and the one two rows below. This makes the heat rise and cool.
- The two bottom rows are the fuel. Each cell there is set to 63 or 0 at random.
- The program changes the cells in place, so it needs no second table. It takes one column at a time from the left, and goes from the top down in each column. The left neighbor therefore already has its new value when it is read.
- The 64 characters show heat as four colors with dithering between them.

## pictures
| one moment | later |
|---|---|
| ![Yellow, orange and red flames above a row of yellow blocks](../images/fire-1.png) | ![The flames in another shape](../images/fire-2.png) |

| heat | 0 | 21 | 42 | 63 |
|---|---|---|---|---|
| color | ![black](../images/color-0.png) 0 | ![red](../images/color-2.png) 2 | ![orange](../images/color-8.png) 8 | ![yellow](../images/color-7.png) 7 |
| comes from | `$D021` | `$D022` | `$D023` | color RAM (`$0F`: multicolor, yellow) |

## examples
The whole program: [../examples/effects/fire.asm](../examples/effects/fire.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400           // the screen itself holds the heat, 0-63
.const CHARS  = $3000
.const FIRST  = 5               // rows 5-22 are calculated, 23 and 24 are the fuel
.const steps  = $c000
// ...
cell:
    .for (var r = FIRST; r < 23; r++) {
        lda SCREEN + (r+1)*40 - 1,x     // three below and one two rows below
        clc
        adc SCREEN + (r+1)*40,x
        adc SCREEN + (r+1)*40 + 1,x
        adc SCREEN + (r+2)*40,x
        lsr
        lsr
        tay
        lda cooler,y                    // a little colder
        sta SCREEN + r*40,x
    }
    inx
    cpx #40
    beq !+
    jmp cell
!:  inc steps
    bne !+
    inc steps+1
!:  jmp frame
```

## constraints
- Calculating 18 rows of 40 cells takes more than one frame. The example makes a new picture every second frame.
- The neighbors wrap at the sides: column 0 reads column 39 of its own row, and column 39 reads column 0 two rows below.
- For lower flames, subtract more than 1.
- The random numbers decide how the fire looks. See [rng.md](rng.md).

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The screen memory was compared with a separate model after 36 and 66 steps, random fuel included: 0 wrong cells of 1000. The test does not repeat this.
- A copy that starts one line later fails the test, as it should.

## links
- full-screen waves: [plasma.md](plasma.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- another fire, with 4 × 4 pixel cells: Bitbreaker, listed on codebase64.net [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
