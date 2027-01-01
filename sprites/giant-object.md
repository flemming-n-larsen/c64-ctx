---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Fly an object of 56 sprites over a text screen, up and down too, over bad lines; tested."
keywords: [giant sprite, huge sprite object, sprite bad line, flying object, sprites over text]
---

## facts
- Eight sprites side by side, used again in seven rows, make an object of 192 × 147 pixels. It moves in all directions over a normal text screen.
- The top and bottom borders are open, so it can go into them.
- It is one picture in 56 parts. All parts must change on time, or a stripe of the object is wrong.

## pictures
| one moment | later |
|---|---|
| ![A giant yellow balloon with the C= sign over lines of text](../images/giant-object-1.png) | ![The balloon at another place, partly in the top border](../images/giant-object-2.png) |

## facts — the problem: bad lines
- A new row needs new image pointers on one exact line, the last line of the row above. One write to `$D018` changes all eight, from a second screen with the same text; see [big-objects.md](big-objects.md).
- When the object moves up and down, that line is sometimes a bad line. With eight sprites the CPU then has one cycle left, and the write comes too late.
- Rows are 21 lines apart and bad lines 8. So with several rows, nearly every height has a row that meets one.

## facts — the solution: change earlier
- The pointers may change some lines too early, if the new images hold the end of the row above in their last lines. The VIC-II reads line 20 of the sprite from the new image; it must look like line 20 of the old one.
- Those lines of the new image are free: its own last lines are shown by the row after it, which also comes early.

| lines of an image | normal | changed 1 line early | changed 2 lines early |
|---|---|---|---|
| 0–18 | own row | own row | own row |
| 19 | own row | own row | **row above** |
| 20 | own row | **row above** | **row above** |

- Further down the object the change may come earlier, but never later again. Two lines are enough for seven rows.
- After the last row one more change shows the end of that row.
- The assembler works out which images are needed: 16 rows instead of 7.

## constraints
- **Side borders are closed.** To open them, a write must come on an exact cycle in every line, and on a bad line with eight sprites the CPU stands still then. The object can go behind the side borders, but is not seen there. Without text it can: [giant-object-borders.md](giant-object-borders.md).
- **Two screens** with the same text are needed, 2 KB. Color RAM is shared.
- **Memory:** 128 images take 8 KB, `$2000`–`$3FFF`.
- **All eight sprites** are used on the lines of the object. No other sprites fit there.
- **Height:** Y of the last change, `y + 147`, must be below line 248, where the bottom border is opened. In the example y goes from 26 to 98.
- **X below 256** for the first sprite. For places further left or right, handle the ninth bit for each sprite.
- Other interrupts must not delay the changes.
- The object has one color in the example.

## examples
The whole program: [../examples/sprites/giant-object.asm](../examples/sprites/giant-object.asm)

The most important lines:

```kickass excerpt
.const ROWS = 7
.const TOP  = 8                         // line for the work of each frame
.const PTR  = $80                       // images from $2000
.const xx   = $20                       // zero page: X of the first sprite
.const seam = $21                       // next row to start, 0-7
.const next = $22                       // $D018 for that row
.const rowy = $28                       // Y of each row; also the last line of the row before
.const line = $30                       // line where the pointers of each row are switched on
.const img  = $38                       // first image of each row
// ...
// The pointers of row k are due on line rowy(k). When that is a bad line, eight sprites leave no
// time for it. Then the switch is made s lines earlier, and the last s rows of the new images
// hold the end of the row above. s never gets smaller further down. After the last row comes
// one more switch, for the end of that row.
.function early(y, k) {                 // y = sprite Y of the first row
    .var s = 0
    .for (var j = 1; j <= k; j++) {
        .if (mod(y + 21*j - s, 8) == 3) .eval s++
    }
    .return s
}
.var need = List()                      // row*4 + s: the image rows that are needed at all
.for (var y = 0; y < 8; y++) {
    .for (var k = 0; k <= ROWS; k++) {
        .var found = k == ROWS && early(y, k) == 0      // nothing left to show
        .for (var j = 0; j < need.size(); j++) .if (need.get(j) == k*4 + early(y, k)) .eval found = true
        .if (!found) .eval need.add(k*4 + early(y, k))
    }
}
// ...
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
- The test was seen to fail on a copy that opens the bottom border on line 247.

## links
- pointers changed without a hurry, with two screens: [behind-text.md](behind-text.md)
- the whole picture covered, side borders too, but without text: [full-screen.md](full-screen.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
