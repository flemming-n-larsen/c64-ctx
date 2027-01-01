---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Cover the whole width and nearly all lines, borders too, with 88 sprite fields; tested."
keywords: [sprites over whole screen, sprite wall, full width sprites, sprites in all borders, 88 sprites]
---

## facts
- Eight sprites with double width are 8 × 48 = 384 pixels: the whole width of the PAL picture in VICE, side borders included.
- The same eight sprites are used again every 21 lines. 11 rows cover 231 lines, from line 36 to 266: 88 fields.
- Every field has its own image, and could have its own color. The example gives each row one color.
- There is no text or bitmap behind the sprites, because the program removes all bad lines.

## pictures
![A balloon with the C= sign in 11 colors over the whole picture, divided by dotted lines into 8 x 11 fields](../images/sprite-full-screen.png)

| what | meaning |
|---|---|
| dotted lines | the edges of the 88 fields |
| solid frame | the normal 320 × 200 screen |
| striped area | the border on a normal screen |
| ![light blue](../images/color-e.png) light blue<br>above and below | the border color, on lines without sprites |

## sequence — one line, 46 cycles
Eight sprites take 17 of the 63 cycles.

| cycles | work |
|---:|---|
| 12 | `DEC $D016`, `INC $D016`: opens the side border |
| 34 | one of the jobs below, or waiting |

| line of the row | job |
|---:|---|
| 2 | Y of all sprites, for the next row |
| 3–4 | pointers of the next row, into the screen that is not in use |
| 20, the last | `$D018` changes all pointers with one write; then colors of sprites 0–3, just after the beam has passed them |
| 0 of the next row | colors of sprites 4–7, before the beam gets there |

| raster line | job |
|---:|---|
| 47 and 49 | display off and on again: no bad lines in this frame ([../effects/no-bad-lines.md](../effects/no-bad-lines.md)) |
| 249 | 24 rows: the bottom border stays open |

## constraints
- **No text and no bitmap** at the same time. On a bad line with eight sprites the CPU stands still at the moment when the side border must be opened.
- **The CPU is busy** on all 231 lines. Only the 34 cycles per line can be used, in fixed portions. The rest of the frame, about 70 lines, is free for music and movement.
- **Double width:** one dot is two pixels wide. With normal width eight sprites cover 192 pixels.
- **One color per field** in hires. Multicolor sprites give three, but with double width their dots are four pixels wide.
- Memory: 88 images take 5,632 bytes.
- The first `DEC $D016` must start on one exact cycle. Of the delays 323–330 only 328 gave a right picture.
- The timing is for PAL.

## examples
The whole program: [../examples/sprites/full-screen.asm](../examples/sprites/full-screen.asm)

The most important lines:

```kickass excerpt
.const LINE  = 28                       // irq1; stable point two lines later
.const SPRY  = 35                       // the first sprite line is 36
.const ROWS  = 11
.const DELAY = 328
.const FRAME = 14                       // border color, also above and below the sprites
.const PTR   = IMAGES/64
.const colors = List().add(4, 14, 3, 13, 7, 1, 7, 10, 8, 2, 9)
// ...
// What to do in the 34 free cycles of picture line v
.macro work(v) {
    .var row  = floor(v/21)
    .var r    = mod(v, 21)
    .var line = SPRY + 1 + v
    .var n    = 34
    .if (v == 0) {
        lda #0                          // black behind the sprites
        sta $d021
        .eval n -= 6
    }
    .if (v == ROWS*21 - 1) {
        lda #FRAME
        sta $d021
        .eval n -= 6
    }
    .if (line == 47 || line == 49 || line == 249 || line == 253) {
        // display off in line 48: no bad lines. 24 rows in line 249: open bottom border.
        lda #(line == 47 ? $0b : line == 249 ? $13 : $1b)
        sta $d011
        .eval n -= 6
    }
    .if (row < ROWS - 1) {
        .if (r == 2) {                  // Y of the next row
            lda #SPRY + (row + 1)*21
            .for (var c = 0; c < 8; c++) sta $d001 + c*2
            .eval n -= 34
        }
        .if (r == 3 || r == 4) {        // its pointers, in the screen that is not shown
            .for (var c = (r - 3)*4; c < (r - 2)*4; c++) {
                lda #PTR + (row + 1)*8 + c
                sta matrix(row + 1) + $3f8 + c
                .eval n -= 6
            }
        }
        .if (r == 20) {                 // last line: all pointers change with one write
            lda #(matrix(row + 1) >> 6) | 4
            sta $d018
            .eval n -= 6
            .for (var c = 0; c < 4; c++) {      // the beam has passed these sprites
                lda #colors.get(row + 1)
                sta $d027 + c
                .eval n -= 6
            }
        }
    }
    .if (row > 0 && r == 0) {           // and has not reached these
        .for (var c = 4; c < 8; c++) {
            lda #colors.get(row)
            sta $d027 + c
            .eval n -= 6
        }
    }
    wait(n)
}

* = $4000
// ...
stable:
    lda #SPRY
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    wait(DELAY)
lines:
    .for (var v = 0; v < ROWS*21; v++) {
        dec $d016                       // 38 columns just when the border would start
        inc $d016
        work(v)
    }
    dec $d016
    inc $d016
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- The test was seen to fail on a copy with `DELAY` = 329.

## links
- a large object that moves over text: [giant-object.md](giant-object.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
