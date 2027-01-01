---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Hires FLI: two new colors in every 8 x 1 pixels, with tested code."
keywords: [AFLI, advanced FLI, hires FLI, HFLI, AFL, per-line color]
---

# AFLI: a hires picture with new colors on every line
AFLI is FLI for hires pictures. FLI makes the VIC-II read new colors on every raster line, and here that gives two free colors in every 8 × 1 pixels. This page shows what to change in the FLI program, and how the files of AFLI-Editor are laid out.

## facts
- AFLI is FLI with a **hires** bitmap: 1 bit per pixel instead of 2. The program is the one in [fli.md](fli.md) with one value changed: `$D016` is `$08` instead of `$18`.
- Every group of 8 × 1 pixels has two free colors. Both come from the screen matrix of that line, the block of screen RAM that holds its colors: `1` pixels take the high nibble, `0` pixels the low.
- Color RAM and `$D021` are not used.
- The usable width is 296 pixels, because the FLI bug takes the first three columns. Both pixel values are light gray there.

| mode | pixel width | colors in 8 × 1 pixels | from |
|---|---|---:|---|
| hires bitmap | 1 | 2, the same in all 8 lines | one screen matrix |
| **AFLI** | 1 | 2 | eight screen matrices |
| FLI | 2 | 4, two of them new on each line | eight matrices, color RAM, `$D021` |

## pictures
![Narrow color stripes that change on every line, gray at the left](../images/afli.png)

Columns 2–5 of the first two rows, ten times larger. Each cell is split in the middle: `1` pixels in the left half, `0` pixels in the right half.

![One gray column, then cells with two colors on every line](../images/afli-zoom.png)

Column 3 in the first row. The bitmap byte is `%11110000` on all eight lines:

| line | matrix | byte | `1` pixels | `0` pixels |
|---:|---|---|---|---|
| 0 | `$4000` | `$3B` | ![cyan](../images/color-3.png) cyan | ![dark gray](../images/color-b.png) dark gray |
| 1 | `$4400` | `$4C` | ![purple](../images/color-4.png) purple | ![medium gray](../images/color-c.png) medium gray |
| 2 | `$4800` | `$5D` | ![green](../images/color-5.png) green | ![light green](../images/color-d.png) light green |
| 3 | `$4C00` | `$6E` | ![blue](../images/color-6.png) blue | ![light blue](../images/color-e.png) light blue |
| 4 | `$5000` | `$7F` | ![yellow](../images/color-7.png) yellow | ![light gray](../images/color-f.png) light gray |
| 5 | `$5400` | `$80` | ![orange](../images/color-8.png) orange | ![black](../images/color-0.png) black |
| 6 | `$5800` | `$91` | ![brown](../images/color-9.png) brown | ![white](../images/color-1.png) white |
| 7 | `$5C00` | `$A2` | ![light red](../images/color-a.png) light red | ![red](../images/color-2.png) red |

## lookup — file of AFLI-Editor (`.afl`)
| offset, with the 2-byte load address | size | content |
|---|---:|---|
| `$0002` | 8 × 1024 | screen matrices for line 0–7 of the cells |
| `$2002` | 8000 | bitmap |

## constraints
- All timing rules of [fli.md](fli.md) apply: the same loop, the same start cycle, and no sprites on these lines.

## examples
The whole program: [../examples/display-modes/afli.asm](../examples/display-modes/afli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 43                   // measured: 42, 43 and 44 give a correct picture
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first FLI line
// ...
stable:
    wait(200 + DELAY)
    ldx #0
line:                               // 23 cycles: all a bad line leaves over
    lda d018,x
    sta $d018
    lda d011,x
    sta $d011
    inx
    cpx #200
    bne line
    lda #$3c
    sta $d011
// ...
// Test picture: in line k of a cell the left half (1 bits) is color (column + row + k) & 15,
// and the right half (0 bits) is 8 more. Both nibbles come from matrix k.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .for (var i = 0; i < 1000; i++) {
        .var c = mod(mod(i, 40) + floor(i / 40) + k, 16)
        .byte c << 4 | mod(c + 8, 16)
    }
}
* = $6000
    .fill 8000, %11110000
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: no wrong pixel in lines 1–199. On line 0 the gray area is one column wide, as in [fli.md](fli.md).
- A copy with `DELAY` = 40 fails the test, as it should.

## links
- the multicolor version, and the timing: [fli.md](fli.md)
- two AFLI pictures in turn: [eci.md](eci.md)
- editors: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeAfl` and `DecodeC64HiresFrame` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
