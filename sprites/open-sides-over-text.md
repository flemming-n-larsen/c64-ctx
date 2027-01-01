---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Sprites over text and through open side borders at the same time: at most four; tested."
keywords: [side border with text, open side border, bad line side border, four sprites, sprite 0, hyperscreen text]
---

## facts
- Text, open side borders and sprites are possible together, with **at most four sprites on a line, and never sprite 0**.
- Four sprites with double width are 192 pixels wide. Used again in seven rows, they make a balloon of 192 × 147 pixels here.
- It flies over a normal text screen, with all bad lines, and out on the left and right.

## pictures
| out on the left | over the text | out on the right |
|---|---|---|
| ![Half of a giant balloon at the left edge, over text](../images/open-sides-1.png) | ![The balloon over the text](../images/open-sides-2.png) | ![Half of the balloon at the right edge](../images/open-sides-3.png) |

The border is ![blue](../images/color-6.png) blue blue. On the lines of the balloon the sides are open: ![black](../images/color-0.png) black black.

## facts — why four
To open the side border, `$D016` must change from 40 to 38 columns with a write in cycle 56 of **every** line. Before the next line it must go back to 40: two writes, `STX` and `STA`, 8 cycles.

- On a bad line the CPU stops in cycle 12 and gets the bus back in cycle 55. That is just in time: it reads the last byte of `STA $D016` in cycle 55 and writes in cycle 56.
- **Sprite 0 takes cycle 55.** With it, the write always comes too late.
- The hard place is from the line before a bad line to the bad line. This many cycles are left between the two writes:

| neighboring sprites, without 0 | cycles | enough for 8 |
|---:|---:|:---:|
| none | 20 | yes |
| 3 | 11 | yes |
| 4 | 9 | yes |
| 5 | 7 | **no** |

- With four sprites there is one cycle too many, and no instruction takes one cycle. `STA $D016,Y` with Y = 0 takes 5 cycles instead of 4.
- Sprites 1–4, 2–5, 3–6 and 4–7 all work.
- One bad line alone can be opened with sprites 1–7, but then the line before stays closed.

## sequence — one line
| line | cycles | instructions |
|---|---:|---|
| normal | 52 | `STX $D016`, 44 cycles for other work, `STA $D016` |
| bad | 9 | `STX $D016`, `STA $D016,Y` |

New pointers are written on the last line of each sprite row, and the next Y four or five lines into the row.

## constraints
- **Four sprites on a line**, numbers next to each other, without 0. For eight sprites there must be no text: [giant-object-borders.md](giant-object-borders.md).
- **The balloon does not move up and down.** The program is written out line by line, and the bad lines must be at fixed places in it. Another height needs another version of the code.
- **The last line of a sprite row must not be a bad line.** With seven rows that leaves two of eight heights: Y modulo 8 must be 0 or 3. The example has 72.
- **The CPU is busy** from line 60 to line 219. The rest of the frame is free, about 150 lines, but bad lines take their part there too.
- **XSCROLL is fixed**, because the same register is used for the border.
- **One dot is two pixels wide.** With normal width four sprites cover 96 pixels.
- A sprite with X from 357 to about 376 shows 8 extra dots one line early. The example keeps it black until its first real line; see [giant-object-borders.md](giant-object-borders.md).
- Of the delays 627–632 only 630 gave a right picture.
- The timing is for PAL.

## examples
The whole program: [../examples/sprites/open-sides-over-text.asm](../examples/sprites/open-sides-over-text.asm)

The most important lines:

```kickass excerpt
.const ROWS  = 7
.const SPRY  = 72                       // the balloon is seen on lines 73-219
.const LINE  = 60                       // irq1; stable point two lines later
.const DELAY = 630
.const PTR   = $80                      // images from $2000
.const late  = $20                      // sprite that stays black on its first line
// ...
stable:
    wait(DELAY)
    lda #0                              // 38 columns
    ldx #8                              // 40 columns
    ldy #0
open:
    sta $d016                           // the write must come in cycle 56 of every line
    .for (var v = 0; v < ROWS*21; v++) {
        .var line = SPRY + 1 + v
        .var r = mod(v, 21)
        .var next = floor(v/21) + 1
        .var n = 44
        stx $d016
        .if ((line & 7) == 3) {         // bad line: 9 cycles, one more than STX and STA take
            sta $d016,y
        } else {                        // 52 cycles
            .if (v == 0) {
                ldy late                // the beam has not reached that sprite yet
                lda #7
                sta $d027,y
                ldy #0
                lda #0
                .eval n -= 14
            }
            .if (next < ROWS && r == 20) {      // last line of a row: new pointers
                .for (var c = 0; c < 4; c++) {
                    lda #PTR + next*4 + c
                    sta $07f9 + c
                }
                lda #0
                .eval n -= 26
            }
            .if (next < ROWS && (r == 4 || (r == 5 && ((line - 1) & 7) == 3))) {
                lda #SPRY + next*21     // Y of the next row
                .for (var c = 0; c < 4; c++) sta $d003 + c*2
                lda #0
                .eval n -= 20
            }
            wait(n)
            sta $d016
        }
    }
    stx $d016
balloon1:
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    lda #249
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels at 42 X positions from −100 to 269, and at 4 moments of the flight. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `DELAY` = 631.
- The table "why four" comes from a program that opens lines 98 and 99 (a bad line), with other sprites and delays. The test does not repeat it.

## links
- eight sprites over text, sides closed: [giant-object.md](giant-object.md)
- eight sprites over all borders, no text: [giant-object-borders.md](giant-object-borders.md)
- cycles after a bad line: [cost.md](cost.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- cycle 56: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.1
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
