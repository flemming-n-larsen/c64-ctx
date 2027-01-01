---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Fly an object of 56 sprites over a text screen, up and down too, over bad lines; tested."
keywords: [giant sprite, huge sprite object, sprite bad line, flying object, sprites over text]
---

# A giant object over text
How to fly an object of 56 sprites over a text screen in all directions, using only the eight hardware sprites. The hard part is the bad lines, where the CPU has almost no time. This page shows a way around them.

## facts
- Eight sprites side by side, used again in seven rows, make an object of 192 × 147 pixels. It moves in all directions over a normal text screen.
- The top and bottom borders are open, so the object can go into them.
- The object is one picture in 56 parts. All of them must change on time, or a stripe of the object is wrong.

## pictures
| one moment | later |
|---|---|
| ![A giant yellow balloon with the C= sign over lines of text](../images/giant-object-1.png) | ![The balloon at another place, partly in the top border](../images/giant-object-2.png) |

## facts — the problem: bad lines
- A new row needs new image pointers on one exact line, the last line of the row above; see [big-objects.md](big-objects.md). The new pointers lie in a second screen with the same text, so one write to `$D018` changes all eight.
- When the object moves up and down, that line is sometimes a bad line, where the VIC-II stops the CPU to read text. With eight sprites the CPU then has one cycle left, and the write comes too late.
- Rows are 21 lines apart and bad lines 8. So with several rows, nearly every height of the object has a row that meets a bad line.

## facts — the solution: change earlier
- You may change the pointers some lines too early if the last lines of the new images hold the end of the row above. The VIC-II then reads line 20 of the sprite from the new image, so that line must look like line 20 of the old one.
- Those lines of the new image are free to use. Its own last lines are shown by the row after it, which also comes early.

| lines of an image | normal | changed 1 line early | changed 2 lines early |
|---|---|---|---|
| 0–18 | own row | own row | own row |
| 19 | own row | own row | **row above** |
| 20 | own row | **row above** | **row above** |

- From row to row the change may come earlier, but never later again. Two lines are enough for seven rows.
- After the last row, one more change shows the end of that row.
- The assembler works out which images are needed: 16 rows instead of 7.

## constraints
- The side borders are closed. To open them, a write must come on an exact cycle in every line, and on a bad line with eight sprites the CPU stands still then. The object can go behind the side borders, but nobody sees it there. Without text behind it, it can be seen there too: [giant-object-borders.md](giant-object-borders.md).
- You need two screens with the same text, which take 2 KB. They share the color RAM.
- The 128 images take 8 KB, `$2000`–`$3FFF`.
- The object uses all eight sprites on its lines, so no other sprites fit there.
- The last change, at Y = `y + 147`, must come before line 248, where the program opens the bottom border. In the example y goes from 26 to 98.
- X of the first sprite must be below 256. To go further left or right, handle the ninth bit of X for each sprite.
- Other interrupts must not delay the changes.
- The object has one color in the example.

## examples
The whole program: [../examples/sprites/giant-object.asm](../examples/sprites/giant-object.asm)

The most important lines:

```kickass excerpt
switch:                                 // all eight pointers change with one write
    pha
    lda next
    sta $d018
    eor #$20
    sta next
    txa
    pha
    ldx seam
    cpx #ROWS
    bne !+
    jmp last
!:  lda rowy,x                          // wait until the VIC-II has started the new row
!:  cmp $d012
    bcs !-
    cpx #ROWS - 1                       // no row comes after the last one
    beq !+
    lda rowy + 1,x                      // Y for the row after it
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
!:
    lda next                            // its pointers, in the screen that is not shown
    and #$20
    bne second
    lda img + 1,x
    clc
    .for (var c = 0; c < 8; c++) {
        sta $07f8 + c
        adc #1
    }
    jmp ready
second:
    lda img + 1,x
    clc
    .for (var c = 0; c < 8; c++) {
        sta $0ff8 + c
        adc #1
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels for all 73 heights, and at 12 moments of the flight. The test does not repeat this, because the picture moves.
- Without early changes, 12 of 16 heights gave wrong pixels.
- A copy that opens the bottom border on line 247 fails the test, as it should.

## links
- pointers changed without a hurry, with two screens: [behind-text.md](behind-text.md)
- the whole picture covered, side borders too, but without text: [full-screen.md](full-screen.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg), by Alien426 — CC BY-SA 4.0
