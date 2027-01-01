---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Color RAM at $D800: four bits per character, what a read gives, and a fast fill."
keywords: [color RAM, text color, D800, fill color, upper nibble, four bits]
---

# Color RAM
Color RAM holds the color of each character on the screen. Here you can see where each color is stored, how to read one correctly, and how to fill the whole screen with one color fast.

## facts
- The color of each character on the screen is at `$D800` + 40 × row + column. In multicolor bitmaps, the same place holds the third color of a cell.
- A cell has only four bits. The upper half of a byte that you write is lost.
- **When you read a color, the upper half of the byte is rubbish.** It is the upper half of the byte that the VIC-II has just read. Use `AND #$0F` before you compare.
- Color RAM is always at `$D800`. There is only one, so you cannot switch to another with one write, as you can switch the screen with `$D018`.

## lookup
| address | holds |
|---|---|
| `$D800`–`$DBE7` | color of the 1000 characters |
| `$DBE8`–`$DBFF` | 24 cells that are never seen: free for small values |

## examples
The whole program: [../examples/io/color-ram.asm](../examples/io/color-ram.asm)

The most important lines:

```kickass excerpt
// Give all 1000 characters the color in A
fillcolor: {
    ldx #250
!:  sta $d800 - 1,x
    sta $d800 + 249,x
    sta $d800 + 499,x
    sta $d800 + 749,x
    dex
    bne !-
    rts
}
fillcolor_end:
// ...
// Read the color of character X in the first 256. Only four bits are real.
getcolor: {
    lda $d800,x
    and #%00001111
    rts
}
```

## constraints
- I/O MUST be on. With `$01` = `$34` the program writes to the RAM below, and the colors stay as they were.
- In multicolor text, a color from 8 to 15 makes the character multicolor. Only colors 0 to 7 are then left: see [../graphics/screen-modes.md](../graphics/screen-modes.md).
- Color RAM is the same for every VIC bank.
- Scrolling the colors costs much more time than scrolling the screen: see [../game/scrolling.md](../game/scrolling.md).

## verification
- Covers: the facts on this page, in VICE. Real hardware has not been run.
- The test checks the fill and its cycles, the lost half, the rubbish in two cases, and the RAM below.
- The test of [../memory/map.md](../memory/map.md) writes and reads all 1024 cells.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the `AND` after the read fails the test, as it should.

## links
- colors: [../colors/palette.md](../colors/palette.md)
- screen and banks: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
