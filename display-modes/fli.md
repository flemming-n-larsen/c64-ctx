---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Flexible Line Interpretation: new bitmap colors on every raster line, with tested code."
keywords: [FLI, flexible line interpretation, FLI bug, forced bad line, 23-cycle loop, per-line color]
---

# FLI: new bitmap colors on every line
A normal bitmap gets new colors once in eight lines. FLI makes the VIC-II read them again on every raster line, so each line can have its own. This page explains how that works, what it costs, and how to write the loop that does it.

## facts
- In a normal bitmap the VIC-II reads the colors in screen RAM once per character row, on a [bad line](../concepts/vic-bad-lines.md). FLI makes every raster line a bad line, so the VIC-II reads the colors again on every line.
- A line is a bad line when the lowest three bits of its number equal YSCROLL (`$D011` bits 0–2). FLI writes the matching YSCROLL on every line.
- FLI also writes `$D018` on every line, to choose one of eight screen matrices. A screen matrix is a block of 1000 bytes of screen RAM. Line `k` of every character row takes its colors from matrix `k`.
- In multicolor mode, bit pairs `01` and `10` then get new colors for each group of 4 × 1 pixels. Pair `11` comes from color RAM and cannot change per line, because there is no time to rewrite color RAM.
- A PAL line has 63 cycles and a bad line takes 40, so 23 are left. The loop in the example uses exactly 23.

## facts — limits seen in the picture
| area | what the example shows |
|---|---|
| columns 3–39, lines 0–196 | Correct colors on every line |
| columns 0–2 (24 pixels) | Light gray for bit pair `01`, whatever the matrices hold. This is the FLI bug. |
| columns 0–2 on line 0 | Depends on the start cycle: `DELAY` 42 gives no gray column, 43 one, 44 two |
| lines 197–199 | Repeat the colors of line 196: raster lines 248–250 are past the last possible bad line, 247 |

- In columns 0–2 the picture shows the matrix value `$FF`. Bit pair `11` gets its color there from the next opcode; see [fli-background.md](fli-background.md).
- Give those three columns a fixed look, or cover them: [fli-full-width.md](fli-full-width.md) shows the picture there with one sprite.

## pictures
![Colored stripes that change on every line, with a gray strip at the left](../images/fli.png)

The top left corner, ten times larger. It is six characters wide and two high. The gray lines are the character borders.

![Three gray characters, then characters with a new color on each line](../images/fli-zoom.png)

Column 8 in the first character row shows how it works. All eight lines have the same bitmap data, but each line takes its color from another matrix:

| line in character row | screen matrix | `$D018` | color |
|---:|---|---|---|
| 0 | `$4000` | `$08` | ![orange](../images/color-8.png) 8 |
| 1 | `$4400` | `$18` | ![brown](../images/color-9.png) 9 |
| 2 | `$4800` | `$28` | ![light red](../images/color-a.png) 10 |
| 3 | `$4C00` | `$38` | ![dark gray](../images/color-b.png) 11 |
| 4 | `$5000` | `$48` | ![medium gray](../images/color-c.png) 12 |
| 5 | `$5400` | `$58` | ![light green](../images/color-d.png) 13 |
| 6 | `$5800` | `$68` | ![light blue](../images/color-e.png) 14 |
| 7 | `$5C00` | `$78` | ![light gray](../images/color-f.png) 15 |

## lookup
| part | size | address in the example (VIC bank `$4000`) |
|---|---|---|
| screen matrices 0–7 | 8 × 1000 bytes | `$4000`, `$4400`, … `$5C00` |
| bitmap | 8000 bytes | `$6000` |
| color RAM | 1000 bytes | `$D800` |

| line in character row | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| `$D018` | `$08` | `$18` | `$28` | `$38` | `$48` | `$58` | `$68` | `$78` |

## sequence
1. Put the eight matrices and the bitmap in one VIC bank. Bank 1 or 3 is easiest: banks 0 and 2 show the character ROM at offset `$1000`, where matrix 4 belongs.
2. Set bitmap mode with a YSCROLL that does not match the line before the picture, so no early bad line starts.
3. Get a stable raster; see [../irq/stable-timing.md](../irq/stable-timing.md).
4. Wait until the first `$D018` and `$D011` writes land at the right time for line 51.
5. Run the 23-cycle loop for 200 lines.
6. Restore `$D011` after the last line.

## constraints
- The loop MUST start on the same cycle in every frame. In the example, 3 start positions work (`DELAY` 42–44). The others give wrong colors.
- The table reads (`lda d018,x`) MUST NOT cross a page, because then they take one more cycle.
- Sprites on FLI lines take cycles that the loop does not have.
- The CPU does nothing else while the picture is drawn. In the example that is from line 47 to 249, of 312.

## examples
In the test picture, every cell and line has its own expected color: `(column + row + line in row) and 15`.

The whole program: [../examples/display-modes/fli.asm](../examples/display-modes/fli.asm)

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
// Test picture: line k of every cell takes its color from screen matrix k.
// Expected color at (column, line) = (column + row + k) & 15.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .fill 1000, mod(mod(i, 40) + floor(i / 40) + k, 16) << 4
}
* = $6000
    .fill 8000, %01010101
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. `cycle=` shows that the raster is stable, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the picture was locked, it was compared with a separate model, using colors read from an ordinary text screen: 0 wrong pixels in lines 0–196, including the gray columns.
- `DELAY` 41 to 45 were run the same way. 42–44 are correct in lines 1–196; 41 and 45 are not. The test repeats only 43.
- A copy with `DELAY` = 40 fails the test, as it should.

## links
- a FLI picture of 400 lines that scrolls: [fli-400.md](fli-400.md)
- bad lines that start earlier, without the FLI bug: [../effects/fpp.md](../effects/fpp.md)
- two frames of FLI: [ifli.md](ifli.md)
- the hires version: [afli.md](afli.md)
- FLI with sprites under it: [ufli.md](ufli.md), [nufli.md](nufli.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- editors that save FLI pictures: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 4](http://www.ffd2.com/fridge/chacking/c=hacking4.txt), "FLI - more color to the screen"
- codebase64.net: [FLI](https://codebase64.net/doku.php?id=base:fli) — CC BY-NC-SA 4.0
