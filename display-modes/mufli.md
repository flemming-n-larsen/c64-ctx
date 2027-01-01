---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "MUFLI: like UFLI, but sprites switch between hires and multicolor every two lines."
keywords: [MUFLI, MUIFLI, multicolor underlayed FLI, D01C per line, multicolor underlay]
---

# MUFLI: sprites that change mode under the picture
MUFLI lays six wide sprites under a hires bitmap and gives each of them a new color and a new mode, hires or multicolor, every two lines. A group of 8 × 2 pixels can then show five colors. This page explains the colors, the time it takes, and the MUFLI file.

## facts
- MUFLI is [UFLI](ufli.md) with one addition: each of the six sprites gets a new color **and** a new mode, hires or multicolor, every two lines.
- A multicolor sprite adds three colors instead of one: its own, and `$D025` and `$D026`, which all sprites share. Its pixels are four pixels wide, because the sprites are doubled.
- A group of 8 × 2 pixels can then show five colors: two from the matrix and three from the sprite.
- No sprite covers the FLI bug, so the picture is 296 pixels wide.

| sprite pixels | in hires | in multicolor |
|---|---|---|
| `00` | bitmap color `0` | bitmap color `0` |
| `01` | own color in the right half | `$D025` |
| `10` | own color in the left half | own color |
| `11` | own color | `$D026` |

## pictures
![Test pattern in all colors](../images/mufli.png)

Columns 7–10, lines 0–15, eight times larger. Sprite 2 begins at column 9. The two sprites are in different modes, and change mode every two lines:

![Dots of two and four pixels in different colors](../images/mufli-zoom.png)

Sprite 1, columns 3–8. `$D025` is ![white](../images/color-1.png) white and `$D026` ![black](../images/color-0.png) black:

| lines | mode | own color |
|---|---|---|
| 0 | hires | ![cyan](../images/color-3.png) cyan |
| 1–2 | multicolor | ![purple](../images/color-4.png) purple |
| 3–4 | hires | ![green](../images/color-5.png) green |
| 5–6 | multicolor | ![blue](../images/color-6.png) blue |

## facts — two cycles for the right numbers
- The program uses sprites 1–6, not 0–5. The VIC-II reads sprite 1 two cycles later than sprite 0, so the CPU gets cycles 55 and 56 between the bad line and the sprites.
- These cycles are moved, not won: see [../sprites/cost.md](../sprites/cost.md). They let the program finish the `$D01C` write before the beam reaches the first sprite.

| work in 50 cycles | cycles |
|---|---:|
| `$D01C` | 6 |
| six sprite colors | 36 |
| `$D018` | 6 |
| padding | 2 |

## lookup — MUFLI file, `.muf`, 21,826 bytes
The offsets come from the RECOIL decoder and include the 2-byte load address.

| offset | content |
|---|---|
| `$1202` | sprite modes, one byte per pair of lines |
| `$0302` and on | sprite colors, one byte per pair of lines |
| `$1EF2`, `$1EF3` | shared sprite colors |
| `$3F02` | bitmap for lines 0–127 |

MUIFLI, `.mui`, 44,034 bytes, is two MUFLI pictures in turn.

## examples
The whole program: [../examples/display-modes/mufli.asm](../examples/display-modes/mufli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 196
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first line of the picture
.const SPRY  = 49                   // sprite rows change on lines 50, 52, 54, ...
// ...
stable:
    lda #SPRY                       // set here: earlier, the sprites would also start in line 305
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now
    .for (var p = 0; p < 100; p++) {
        // Second line of pair p: 50 cycles: 55 and 56 of the line before, and 9-56.
        // The sprite colors are written just before the beam reaches each sprite.
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 8; i++) sta $d001 + i*2
            lda #matrix(p + 1) << 4 | $08
            sta $d018
            wait(10)
        } else {
            lda #modes(p + 1)
            sta $d01c               // hires or multicolor
            .for (var c = 1; c <= colors(p); c++) {
                lda #spritecol(p + 1, c)
                sta $d027 + c
            }
            .if (mod(p, 4) == 3) {
                lda #$3b            // the next line gets a normal bad line
                sta $d011
            }
            lda #matrix(p + 1) << 4 | $08
            sta $d018               // colors and sprite pointers for the next pair
        }
        // First line of pair p + 1: only 6 cycles before the VIC-II takes the bus.
        .if (p >= 98) {
            wait(2 + 46)            // no bad line after line 247
        } else .if (p == 63) {
            lda #$00
            nop
            sta $dd00               // writes in cycle 56, after the last character: bank $c000
            wait(3)
        } else .if (mod(p, 4) == 3) {
            wait(2 + 3)
        } else {
            .if (newy(p) == 0) wait(2)
            lda #$38 | mod(FIRST + 2*p + 2, 8)
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- A copy with `DELAY` = 199 fails the test, as it should.

## links
- one mode and one color per sprite: [ufli.md](ufli.md)
- the same idea with the FLI bug covered: [nufli.md](nufli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeMuf`, `DecodeMui` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
