---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Fly a giant sprite object out over all four borders and corners, without text; tested."
keywords: [giant sprite, sprite over border, sprite in corner, open all borders, fly off screen, flying object]
---

# A giant object over all borders
How to fly an object of 56 sprites out over all four borders and the corners of the screen. This only works without text behind it. The page explains why, and lists the other limits.

## facts
- The object is 192 × 147 pixels: 56 sprites, made by using eight again and again. It flies out over the left, right, top and bottom border, and over the corners.
- **With eight sprites you can have text or open side borders, but not both.** Text needs [bad lines](../concepts/vic-bad-lines.md). On a bad line with eight sprites, the CPU stands still when it must open the side border.
- Over text, the object can still go into the top and bottom border: [giant-object.md](giant-object.md).

## lookup — which borders
| behind the object | top and bottom border | side borders |
|---|---|---|
| text | yes | only with four sprites or fewer: [open-sides-over-text.md](open-sides-over-text.md) |
| nothing: a frame without bad lines | yes | yes, on the lines beside the object |

## pictures
| | left | right |
|---|---|---|
| top | ![Half of the balloon in the upper left corner](../images/giant-corner-1.png) | ![The balloon in the upper right corner](../images/giant-corner-2.png) |
| bottom | ![The balloon in the lower left corner](../images/giant-corner-3.png) | ![Half of the balloon in the lower right corner](../images/giant-corner-4.png) |

The border is ![blue](../images/color-6.png) blue. Where it is ![black](../images/color-0.png) black, it is open. The side borders are only open beside the balloon, and the top and bottom border all the time.

## sequence — one frame
| lines | work |
|---|---|
| 303–311 | stable raster, then the new position, with the same number of cycles each time |
| 0 | Y of the first row. Not earlier: the VIC-II also compares Y at line Y + 256. |
| down to the object | loop of 63 cycles for each line |
| the object, 147 lines | 46 cycles for each line: open the side border, write `$D011` from a table, and Y, pointers and `$D018` for the next row |
| below, until 253 | the loop of 63 cycles again |

The display is off in line 48, so the frame has no bad lines; see [../effects/no-bad-lines.md](../effects/no-bad-lines.md). In lines 249–252 the program sets 24 rows, so the bottom border stays open.

## constraints
- The frame has no text and no bitmap.
- The CPU is busy from line 303 until line 253, or until the object ends. In each frame, only about 50 lines are left for a music player and other work, and fewer when the object is far down. The player must be finished before line 303.
- The object uses all eight sprites on its lines.
- Everything before the object MUST take the same number of cycles in every frame. That is why the X positions come from tables and not from additions with branches. We tried the delays 363–367, and only 365 gave a right picture.
- Y goes from 8 to 150. At 8, the top 7 lines are above the picture that VICE shows. At 150, the last 10 lines are below it. To move the object completely out of the picture you must leave rows out, and the example does not do that.
- At the right side, a sprite with X from 357 to about 376 shows 8 extra dots one line above its first line. The example keeps that sprite black until its first real line. Only one of the eight can be there at a time.
  - The VIC-II itself makes this early line. From X = 356 on, it switches a sprite on (cycle 58) before the beam reaches it. The VIC-II article says the same.
  - We only know from VICE which dots are seen there. It has not been compared with a real C64.
- At the left side, count back from the end of the line. A line has 504 places, so 20 pixels left of 0 is X = 484.
- The timing is for PAL.

## examples
The whole program: [../examples/sprites/giant-object-borders.asm](../examples/sprites/giant-object-borders.asm)

The most important lines:

```kickass excerpt
above:                                  // 63 cycles: a line without sprites
    display()
    wait(48)
    dex
    bne above
balloon0:
    .for (var v = 0; v < ROWS*21; v++) {
        .var row = floor(v/21)
        .var r = mod(v, 21)
        .var n = 24
        dec $d016                       // 38 columns just when the border would start
        inc $d016
        display()
        .if (v == 0) {                  // the beam has not reached that sprite yet
            ldx late
            lda #7
            sta $d027,x
            .eval n -= 10
        }
        .if (row < ROWS - 1) {
            .if (r == 2 || r == 3) {    // Y of the next row
                lda rowy + row + 1
                .for (var c = (r - 2)*4; c < (r - 1)*4; c++) sta $d001 + c*2
                .eval n -= 19
            }
            .if (r == 4 || r == 5) {    // its pointers, in the screen that is not shown
                .for (var c = (r - 4)*4; c < (r - 3)*4; c++) {
                    lda #PTR + (row + 1)*8 + c
                    sta matrix(row + 1) + $3f8 + c
                }
                .eval n -= 24
            }
            .if (r == 20) {             // last line: all pointers change with one write
                lda #(matrix(row + 1) >> 6) | 4
                sta $d018
                .eval n -= 6
            }
        }
        wait(n)
    }
    dec $d016
    inc $d016
    ldx count + 1
    beq done
    bmi done                            // the balloon ended below line 253
!:  display()
    wait(48)
    dex
    bne !-
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels for all 143 heights, each with another X from −100 to 270, and at 6 moments of the flight. The test does not repeat this, because the picture moves.
- A copy with `DELAY` = 366 fails the test, as it should.

## links
- text and open sides together, with four sprites: [open-sides-over-text.md](open-sides-over-text.md)
- over text: [giant-object.md](giant-object.md)
- the whole picture covered: [full-screen.md](full-screen.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- sprites right of X = 356: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.8.1
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg), by Alien426 — CC BY-SA 4.0
