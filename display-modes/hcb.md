---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Half Char Bitmap: four new colors in every 4 x 4 pixels, also from color RAM; tested code."
keywords: [HCB, half char bitmap, color RAM per half row, 4x4 colors, forced bad line]
---

# HCB: new colors every four lines
HCB (half char bitmap) is a multicolor bitmap that gets new colors twice in every character row. Each block of 4 × 4 pixels then has four new colors. This page shows the timing of one row, compares the mode with FLI, and gives the layout of the HCB editor's file.

## facts
- HCB is a multicolor bitmap where each character row is split in two halves of four lines. Each half has its own screen matrix (a block of screen RAM with colors) and its own background color.
- The upper half has its normal [bad line](../concepts/vic-bad-lines.md), where the VIC-II reads the colors. The lower half gets an extra one: the program writes YSCROLL 7 to `$D011` on line 4, after cycle 14.
- **All of color RAM can be changed too.** The VIC-II reads color RAM only on bad lines, so the program can write to it on the three other lines. 37 `STA` and at most 16 `LDA #` take 180 cycles.
- This gives every block of 4 × 4 multicolor pixels four new colors. The whole width shares the background.
- FLI changes colors more often, but only two of them. HCB changes all four, and needs 2 matrices instead of 8.

| | colors change every | new colors at each change |
|---|---|---|
| multicolor bitmap | 8 lines | `01`, `10`, `11` |
| **HCB, the example** | 4 lines | `01`, `10`, `11`, `00` |
| FLI | 1 line | `01`, `10` |

## pictures
![Diagonal color stripes in small blocks](../images/hcb.png)

Columns 2–5 of the first two rows, ten times larger:

![One column with gray in the lower half, then cells where all colors change in the middle](../images/hcb-zoom.png)

Column 3 in the first row. The bitmap byte is `%01101100` on all eight lines:

| lines | `01` | `10` | `11` | `00` |
|---|---|---|---|---|
| 0–3 | ![cyan](../images/color-3.png) cyan | ![yellow](../images/color-7.png) yellow | ![dark gray](../images/color-b.png) dark gray | ![black](../images/color-0.png) black |
| 4–7 | ![purple](../images/color-4.png) purple | ![orange](../images/color-8.png) orange | ![medium gray](../images/color-c.png) medium gray | ![white](../images/color-1.png) white |
| from | matrix, high nibble | matrix, low nibble | color RAM | `$D021` |

## lookup — one character row
| line of the row | what happens |
|---|---|
| 0 | normal bad line: matrix 0 and color RAM are read |
| 0–3 | color RAM gets the colors for the lower half |
| 3, right border | `$D018` = `$18`, new `$D021` |
| 4, after cycle 14 | `$D011` = `$3F`: extra bad line, matrix 1 and color RAM are read |
| 4–7 | `$D011` = `$3B`; color RAM gets the colors for the next row |
| 7, right border | `$D018` = `$08`, new `$D021` |

## lookup — file of the HCB editor, 12,148 bytes
| offset, with the 2-byte load address | size | content |
|---|---:|---|
| `$0802` | 1024 | matrix for lines 0–3 |
| `$0C02` | 1024 | matrix for lines 4–7 |
| `$1002` | 8000 | bitmap |
| `$2F42` | 50 | background colors |

RECOIL does not use the 2,048 bytes before the matrices, and takes pair `11` from the same nibble as `10`.

## constraints
- The usable width is 296 hires pixels, because the extra bad line has the FLI bug in the first three columns. Only the lower halves are hit.
- Writing 40 columns of color RAM would take 192 cycles, and there is no room for that.
- The assembler writes out the code for a picture, about 8 KB. The code takes all CPU time while the picture is drawn.

## examples
The whole program: [../examples/display-modes/hcb.asm](../examples/display-modes/hcb.asm)

The most important lines:

```kickass excerpt
.const DELAY = 69
.const PAD   = 13
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first FLI line
// ...
stable:
    HalfColors(0)                   // color RAM for the first half row
    lda #$08
    sta $d018
    lda #bgcolor(0)
    sta $d021
    wait(DELAY)                     // to line 51, just before its bad line
rows:
    .for (var r = 0; r < 25; r++) {
        // first line of the row: a normal bad line has just read the colors
        HalfColors(r*2 + 1)         // 180 cycles
        lda #$18
        sta $d018
        lda #bgcolor(r*2 + 1)
        sta $d021                   // in the border, just before line 4 of the row
        wait(PAD)
        lda #$3f                    // bad line again, after cycle 14: screen 2, same bitmap row
        sta $d011
        lda #$3b                    // line 0 of the next row gets its normal bad line
        sta $d011
        .if (r < 24) {
            HalfColors(r*2 + 2)
            lda #$08
            sta $d018
            lda #bgcolor(r*2 + 2)
            sta $d021
            wait(12)
        }
    }
    wait(180)
    lda #0
    sta $d021
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: no wrong pixel in columns 3–39 on all 200 lines.
- A copy with `PAD` = 15 fails the test, as it should.

## links
- new colors on every line: [fli.md](fli.md)
- color of the bug area: [fli-background.md](fli-background.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeHcb` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
