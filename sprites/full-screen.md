---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Cover the whole width and nearly all lines, borders too, with 88 sprite fields; tested."
keywords: [sprites over whole screen, sprite wall, full width sprites, sprites in all borders, 88 sprites]
---

# Cover the whole screen with sprites
Eight sprites, used again in 11 rows, can cover the whole width of the picture and nearly all its lines, borders too. This page shows how, and what you have to give up for it.

## facts
- Eight sprites with double width are 8 × 48 = 384 pixels wide. That is the whole width of the PAL picture in VICE, side borders included.
- The program uses the same eight sprites again every 21 lines. 11 rows cover 231 lines, from line 36 to 266. This gives 88 fields.
- Every field has its own image, and could have its own color. The example gives each row one color.
- There is no text or bitmap behind the sprites, because the program removes all [bad lines](../concepts/vic-bad-lines.md).

## pictures
![A balloon with the C= sign in 11 colors over the whole picture, divided by dotted lines into 8 x 11 fields](../images/sprite-full-screen.png)

| what | meaning |
|---|---|
| dotted lines | the edges of the 88 fields |
| solid frame | the normal 320 × 200 screen |
| striped area | the border on a normal screen |
| ![light blue](../images/color-e.png) light blue<br>above and below | the border color, on lines without sprites |

## sequence — one line, 46 cycles
Eight sprites take 17 of the 63 cycles here. [cost.md](cost.md) counts 19, but up to 3 of them are lost only while the CPU reads (see [../vic/timing.md](../vic/timing.md)), and this loop writes at that time. The program uses the rest like this:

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
- You cannot show text or a bitmap at the same time. On a bad line with eight sprites, the CPU stands still at the moment when it must open the side border.
- The CPU is busy on all 231 lines. You can only use the 34 cycles per line, in fixed portions. The rest of the frame, about 70 lines, is free for music and movement.
- With double width, one dot is two pixels wide. With normal width, eight sprites cover only 192 pixels.
- In hires, each field has one color. Multicolor sprites give three, but with double width their dots are four pixels wide.
- The 88 images take 5,632 bytes of memory.
- The first `DEC $D016` must start on one exact cycle. We tried the delays 323–330, and only 328 gave a right picture.
- The timing is for PAL.

## examples
The whole program: [../examples/sprites/full-screen.asm](../examples/sprites/full-screen.asm)

The most important lines:

```kickass excerpt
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
// ...
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- A copy with `DELAY` = 329 fails the test, as it should.

## links
- music in the little time that is left: [../music/tight-time.md](../music/tight-time.md)
- a large object that moves over text: [giant-object.md](giant-object.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg), by Alien426 — CC BY-SA 4.0
