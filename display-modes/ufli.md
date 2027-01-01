---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "UFLI: hires bitmap with a bad line every two lines, over six wide sprites; tested code."
keywords: [UFLI, UIFLI, underlayed FLI, sprite underlay, FLI every two lines, 288 pixels]
---

# UFLI: hires FLI over wide sprites
UFLI puts six wide sprites under a hires bitmap and gives the bitmap new colors every two lines. A group of 8 × 2 pixels then has three colors. This page explains where each color comes from, what the program does on each pair of lines, and how a UFLI file is laid out.

## facts
- UFLI has a hires bitmap with a layer of six hires sprites **under** it. The sprites are twice as wide and twice as high, so six of them cover 288 pixels: columns 3–38.
- The bitmap gets new colors every two lines, where [FLI](fli.md) gives new ones on every line. That leaves time for the sprites.
- A group of 8 × 2 pixels has three colors: two from the matrix, and the color of the sprite behind it.
- Sprite pixels are two pixels wide and one line high. The sprite rows are doubled, but every second line shows another sprite pointer or row.

| bitmap pixel | sprite pixel | color from |
|---|---|---|
| `1` | any | matrix, high nibble |
| `0` | `1` | `$D027`–`$D02C`, one color per 48 pixels |
| `0` | `0` | matrix, low nibble |

## pictures
![Test pattern in all colors, with dotted columns](../images/ufli.png)

Columns 3 and 4, lines 0–7, sixteen times larger. The left half of each cell has bitmap `1`. The right half has bitmap `0`, and a dot from the sprite that moves on every line:

![Color blocks of two lines, with red dots two pixels wide](../images/ufli-zoom.png)

Column 3:

| lines | `1` | `0` | sprite 0 |
|---|---|---|---|
| 0–1 | ![cyan](../images/color-3.png) cyan | ![dark gray](../images/color-b.png) dark gray | ![red](../images/color-2.png) red |
| 2–3 | ![purple](../images/color-4.png) purple | ![medium gray](../images/color-c.png) medium gray | ![red](../images/color-2.png) red |
| 4–5 | ![green](../images/color-5.png) green | ![light green](../images/color-d.png) light green | ![red](../images/color-2.png) red |
| 6–7 | ![blue](../images/color-6.png) blue | ![light blue](../images/color-e.png) light blue | ![red](../images/color-2.png) red |

## lookup — two lines
Six sprites leave the CPU 48 cycles on a line, 7–54.

| line | cycles | work |
|---|---|---|
| second line of a pair | 7–54 | `$D018` for the next pair; sprite pointers or Y when needed |
| first line of a pair | 7–14 | `$D011`: bad line after cycle 14 |
| first line of a character row | — | normal bad line, so the row has no FLI bug here |

## lookup — file of UFLI, `.ufl`, 16,194 bytes unpacked
| offset, with the 2-byte load address | content |
|---|---|
| `$0002` | 60 sprites: 12 for every 40 lines |
| `$0FF1` | 1: each sprite has its own color, from `$0FF4`; otherwise one color, `$0FF2` |
| `$1002` | 4 matrices |
| `$2002` | bitmap |

UIFLI, `.uif`, is two UFLI pictures in turn.

## constraints
- Columns 0–2 have the FLI bug on three of four pairs, and no sprite. Column 39 has no sprite either.
- The sprites need new Y registers every 42 lines, and new pointers every 40.

## examples
The whole program: [../examples/display-modes/ufli.asm](../examples/display-modes/ufli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 204
.const WINDOW = 48                  // free cycles on every second line
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first line of the picture
.const SPRY  = 49                   // sprite rows change on lines 50, 52, 54, ...
// ...
stable:
    lda #SPRY                       // set here: earlier, the sprites would also start in line 305
    .for (var i = 0; i < 6; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now
    .for (var p = 0; p < 100; p++) {
        // second line of pair p: 48 cycles
        .var free = WINDOW
        lda #matrix(p + 1) << 4 | $48
        sta $d018                   // colors and sprite pointers for the next pair
        .eval free -= 6
        .if (mod(p, 20) >= 16 && p < 96) {
            // Matrix of this pair is not needed for three pairs: next set of sprites
            .for (var c = 0; c < 6; c++) {
                lda #sprite(p + 4, c)
                sta $53f8 + matrix(p)*$400 + c
            }
            .eval free -= 36
        }
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 6; i++) sta $d001 + i*2
            .eval free -= 26
        }
        .if (mod(p, 4) == 3) {
            lda #$3b                // the next line gets a normal bad line
            sta $d011
            .eval free -= 6
        }
        wait(free)
        // first line of pair p + 1: 9 cycles before the VIC-II may take the bus
        .if (p >= 98) {
            wait(48)                // no bad line after line 247
        } else .if (mod(p, 4) == 3) {
            wait(5)
        } else {
            wait(2)
            lda #$38 | mod(FIRST + 2*p + 2, 8)
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- A copy with `DELAY` = 203 fails the test, as it should.

## links
- with new sprite colors too, and the full width: [nufli.md](nufli.md)
- hires or multicolor sprites: [mufli.md](mufli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeUfl`, `DecodeUif` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
