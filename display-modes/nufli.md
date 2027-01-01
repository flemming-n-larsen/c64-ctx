---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "NUFLI: 320 x 200 hires with three free colors in 8 x 2 pixels, no flicker; tested code."
keywords: [NUFLI, NUIFLI, MUIFLI, new underlayed FLI, racing the beam, FLI bug cover, 320x200]
---

# NUFLI: full-width hires with sprite colors
NUFLI shows a picture of 320 × 200 hires pixels without flicker, with three colors in every group of 8 × 2. It uses a hires bitmap and eight sprites, and six of the sprites get new colors every two lines. This page explains how the work fits in the free cycles, and how a NUFLI file is laid out.

## facts
- NUFLI shows 320 × 200 hires pixels with three colors in every group of 8 × 2, without flicker. It is [UFLI](ufli.md) with two improvements:
- **New sprite colors every two lines.** `LDA #` + `STA` takes 6 cycles. In 6 cycles the beam draws 48 pixels, which is the width of one double sprite. So the program writes each sprite's color just before the beam gets there.
- **The FLI bug is covered.** Two sprites of normal width lie over columns 0–2: sprite 0 in hires, and sprite 7 in multicolor behind it. Together they give four colors there.

| sprites | columns | mode |
|---|---|---|
| 0 | 0–2 | hires, 24 pixels |
| 1–6 | 3–38 | hires, 48 pixels each |
| 7 | 0–2 | multicolor, 24 pixels |

Column 39 has only the bitmap.

## pictures
![A striped sun in a dotted evening sky, over a purple grid. Colored bars at the left](../images/nufli.png)

The sun is made of sprites and changes color down the picture. The sky and the ground are the bitmap. The bars at the left are the two sprites that cover the FLI bug.

The right edge of the sun, eight times larger, with lines around each 8 × 2 group:

![Sky pixels are narrow, sun pixels are two wide](../images/nufli-zoom.png)

| lines | bitmap `1` | bitmap `0` | sprite |
|---|---|---|---|
| 60–61 | ![orange](../images/color-8.png) orange | ![red](../images/color-2.png) red | ![light red](../images/color-a.png) light red<br>![light red](../images/color-a.png) light red |
| 62–63 | ![orange](../images/color-8.png) orange | ![red](../images/color-2.png) red | ![light red](../images/color-a.png) light red<br>![light red](../images/color-a.png) light red |

Sprite colors change on the second line of a pair, so the two layers change one line apart.

## lookup — 44 cycles
Eight sprites leave the CPU cycles 11–54 of the second line, and 11–14 of the first.

| work | cycles |
|---|---:|
| six sprite colors, `LDA #` + `STA` | 36 |
| `$D018` for the next pair | 6 |
| `LDA #` for `$D011` | 2 |
| **second line** | **44** |
| `STA $D011` on the first line: the bad line starts after cycle 14 | 4 |

No cycles are left. When the program has other work to do, it writes fewer colors:

| pair | other work | colors written |
|---|---|---:|
| before each character row | `$D011`, so the row starts with a normal bad line | 5 |
| once in 42 lines | Y of eight sprites | 0 |
| before line 128 | `$D011` and `$DD00` | 4 |

## facts — why 128 lines
- The matrices and the bitmap alone need 16 KB, so the VIC bank changes at line 128.
- Each bank shows 8 matrices in turn, and one round takes 16 lines. Sprite rows repeat after 42 lines. No row of a sprite is needed twice in 128 lines, so 64 sprites are enough and the program never writes a pointer.
- The program writes `$DD00` in cycle 55. By then the VIC-II has read the last character, but not yet the sprite pointers.

## lookup — NUFLI file, `.nuf`, 23,042 bytes
The offsets come from the RECOIL decoder and include the 2-byte load address.

| offset | content |
|---|---|
| `$2002` | 8 matrices for lines 0–127, in reverse order |
| `$4002` | bitmap for lines 0–127 |
| `$0002` | 4 matrices for lines 128–199 |
| `$1402` | bitmap for lines 128–199 |
| `$0402`, `$0482`, `$0802`, `$0882`, `$0C02`, `$0C82` | color table for sprites 1–6, one byte per pair of lines |
| `$1FF2`, `$1FF3`, `$1FF8`, `$1FF9` | colors over the FLI bug |

The high nibble of a table byte can choose another color register. One write of a pair can then change a color over the FLI bug instead. NUIFLI is two such pictures in turn.

## examples
The whole program: [../examples/display-modes/nufli.asm](../examples/display-modes/nufli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 187
// ...
stable:
    lda #SPRY                       // set here: earlier, the sprites would also start in line 305
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now
    .for (var p = 0; p < 100; p++) {
        // Second line of pair p: 44 cycles, from cycle 11 to 54.
        // The sprite colors are written just before the beam reaches each sprite.
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 8; i++) sta $d001 + i*2
            lda #matrix(p + 1) << 4 | $08
            sta $d018
            wait(2)
        } else {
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
        // First line of pair p + 1: only 4 cycles before the VIC-II takes the bus.
        .if (p >= 98) {
            wait(2 + 44)            // no bad line after line 247
        } else .if (p == 63) {
            lda #$00
            wait(3)
            sta $dd00               // writes in cycle 55, after the last character: bank $c000
        } else .if (mod(p, 4) == 3) {
            wait(2)
        } else {
            .if (mod(p, 4) == 0) {
                lda $02             // 1 cycle more, because the normal bad line came 1 earlier
            } else {
                lda #$38 | mod(FIRST + 2*p + 2, 8)
            }
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. That is all 320 × 200, including the covered columns.
- A copy with `DELAY` = 190 fails the test, as it should.

## links
- the simpler version: [ufli.md](ufli.md)
- sprites that change between hires and multicolor: [mufli.md](mufli.md)
- programs that make NUFLI pictures: [../tools/graphics-converters.md](../tools/graphics-converters.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeNuf` — MIT
- c64-wiki.com: [NUFLI](https://www.c64-wiki.com/wiki/NUFLI) — GFDL
