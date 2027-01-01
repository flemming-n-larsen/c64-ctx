---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "A plot area of 128 x 128 pixels made of 256 characters; one plot in 29 cycles, tested."
keywords: [character matrix, 16x16 matrix, plot area, plot pixel, software bitmap, char bitmap]
---

# A small bitmap made of characters
Put 256 different characters in a square and you get an area of 128 × 128 pixels where you can set single dots, in normal text mode. This page explains how the characters are numbered and how to find the byte and bit of a pixel.

## facts
- 16 × 16 different characters side by side work as a small bitmap of 128 × 128 pixels. The screen is in normal text mode.
- The characters are numbered **down the columns**: 0–15 in the first column, then 16–31 beside them. The 128 bytes of one column then follow each other from top to bottom.
- You can therefore add Y directly. In a bitmap there is a jump of 312 bytes after every eighth line.
- One plot takes 29 cycles. It uses three tables of 128 bytes.
- The area takes 2 KB, a quarter of a bitmap. It is quick to clear, and double buffering (drawing on one copy while the other is shown) needs one `$D018` write.
- The area can be anywhere on the screen. To move it, move the screen codes.

## pictures
![Dotted curves in a square area, with a new color every two character rows](../images/char-matrix.png)

The picture has 2048 plots. Each character cell can have its own color; here two rows share one color.

## lookup — address of a pixel
| part | value |
|---|---|
| byte | character set + (X / 8) × 128 + Y |
| bit | `$80` shifted right by X modulo 8 |
| character at column c, row r of the area | 16 × c + r |

## constraints
- All 256 characters are in use. Text beside the area needs another character set, which a raster interrupt switches to.
- Cells outside the area show a character too. The example gives them the background color, so you do not see them.
- X and Y must be 0–127. The routine does not check them.
- Each cell of 8 × 8 pixels has one color, and all cells share the background.

## examples
The whole program: [../examples/display-modes/char-matrix.asm](../examples/display-modes/char-matrix.asm)

The most important lines:

```kickass excerpt
.const CHARS  = $3000                   // character set
.const LEFT   = 12                      // place on the screen
.const TOP    = 4
.const ptr    = $fb
// ...
.macro plot() {                         // sets pixel X, Y; both 0-127
    lda low,x
    sta ptr
    lda high,x
    sta ptr + 1
    lda (ptr),y
    ora mask,x
    sta (ptr),y
}

* = $0810
```

The program only reaches `right` when one plot takes exactly 29 cycles, measured with a CIA timer.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- A copy with 128 replaced by 64 in the table `low` fails the test, as it should.

## links
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- text and bitmap modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- idea: codebase64.net, [16x16 Char Matrix](https://codebase64.net/doku.php?id=base:16x16_char_matrix), by Monte Carlos — CC BY-NC-SA 4.0
