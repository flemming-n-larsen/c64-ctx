---
type: reference
domain: concepts
granularity: atomic
verified: vice
summary: "Where the picture and the borders are, in raster lines and sprite coordinates; tested."
keywords: [screen geometry, border, raster lines, visible area, display window, sprite position]
---

# Where the picture and the borders are
Where the picture starts and ends, in raster lines and sprite coordinates. Use the tables to place a sprite in a corner, at an edge or over a character.

## lookup — the picture
| setting | lines | sprite X | size |
|---|---|---|---|
| 25 rows, 40 columns | 51–250 | 24–343 | 320 × 200 |
| 24 rows (`$D011` bit 3 = 0) | 55–246 | | 192 lines |
| 38 columns (`$D016` bit 3 = 0) | | 31–334 | 304 pixels |

Everything outside is border. With 24 rows, the picture loses 4 lines at the top and 4 at the bottom. With 38 columns, it loses 7 pixels at the left and 9 at the right.

## lookup — sprites
A sprite with Y = n appears on lines n + 1 to n + 21. X is the same as in the table above.

| place, normal size sprite | X | Y |
|---|---:|---:|
| top left corner | 24 | 50 |
| top right corner | 320 | 50 |
| bottom left corner | 24 | 229 |
| bottom right corner | 320 | 229 |
| at the left edge, only the last column of the sprite is seen | 1 | |
| at the right edge, only its first column is seen | 343 | |
| at the top, only its last line is seen | | 30 |
| at the bottom, only its first line is seen | | 249 |

The character at (column, row) of the text screen starts at X = 24 + 8 × column, Y = 50 + 8 × row.

## pictures
![White screen; four sprites fill its corners, four more show thin lines at the edges](../images/screen-geometry.png)

| sprite | X, Y | seen |
|---|---|---|
| ![red](../images/color-2.png) red | 24, 50 | whole, top left |
| ![green](../images/color-5.png) green | 320, 50 | whole, top right |
| ![blue](../images/color-6.png) blue | 24, 229 | whole, bottom left |
| ![yellow](../images/color-7.png) yellow | 320, 229 | whole, bottom right |
| ![orange](../images/color-8.png) orange | 1, 100 | one column at the left |
| ![light red](../images/color-a.png) light red | 343, 100 | one column at the right |
| ![light green](../images/color-d.png) light green | 100, 30 | one line at the top |
| ![purple](../images/color-4.png) purple | 200, 249 | one line at the bottom |

## examples
The whole program: [../examples/concepts/screen-geometry.asm](../examples/concepts/screen-geometry.asm)

The most important lines:

```kickass excerpt
!:  lda pos,x
    sta $d000,x
    dex
    bpl !-
    lda msb
    sta $d010
    ldx #7
!:  lda #$c0
    sta $07f8,x
    lda cols,x
    sta $d027,x
    dex
    bpl !-
    lda #$ff
// ...
// Four sprites in the corners, and four that show one column or one line
.var xs = List().add(24, 320, 24, 320, 1, 343, 100, 200)
.var ys = List().add(50, 50, 229, 229, 100, 100, 30, 249)
pos: .for (var i = 0; i < 8; i++) .byte xs.get(i) & 255, ys.get(i)
.var m = 0
.for (var i = 0; i < 8; i++) .eval m = m | (xs.get(i) >> 8) << i
msb: .byte m
cols: .byte 2, 5, 6, 7, 8, 10, 13, 4
```

## constraints
- When X is above 255, set the sprite's bit in `$D010`.
- How much of the border people see depends on their television or monitor. Do not put anything important there.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The numbers were read from the pixels of the picture, and from a second run with 24 rows and 38 columns.
- A copy with one sprite moved by one pixel fails the test, as it should.

## links
- lines per frame for PAL and NTSC: [../vic/variants.md](../vic/variants.md)
- sprites in the border: [../effects/open-borders.md](../effects/open-borders.md)
- sprite setup: [../sprites/display.md](../sprites/display.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
