---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Write text with `CHROUT`, set the cursor with `PLOT`, or write to the screen directly."
keywords: [print text, CHROUT, PLOT, cursor position, screen codes]
---

# Print text on the screen
Three ways to put text on the screen: let the KERNAL write it at the cursor, choose the row and column first, or write straight to screen memory.

## facts
- `CHROUT` at `$FFD2` writes one PETSCII character at the cursor and moves the cursor. Codes for color, clear, new line and reverse work too.
- `PLOT` at `$FFF0` with carry clear sets the cursor: X = row, Y = column. With carry set, it reads where the cursor is.
- Writing straight to the screen is faster, but you must use screen codes, not PETSCII. You must also write the color to `$D800`.

## lookup
| code for `CHROUT` | does |
|---:|---|
| 147 | clear the screen, cursor to the top left corner |
| 19 | cursor to the top left corner |
| 13 | new line |
| 18, 146 | reverse on, off |
| 5, 28, 158 | white, red, yellow; all colors: [../charset/control-codes.md](../charset/control-codes.md) |
| 14, 142 | the set with lower case, the set with graphics |

| direct | address |
|---|---|
| character | `$0400` + 40 × row + column |
| color, 0 to 15 | `$D800` + 40 × row + column |

## examples
![White, red, reversed and yellow text on a blue screen](../images/print-to-screen.png)

The whole program: [../examples/tasks/print-to-screen.asm](../examples/tasks/print-to-screen.asm)

The most important lines:

```kickass excerpt
.const CHROUT = $ffd2
.const PLOT   = $fff0
// ...
// Text through the KERNAL: PETSCII, with codes for color, position and reverse
    ldx #0
!:  lda petscii,x
    beq !+
    jsr CHROUT
    inx
    bne !-
!:
// Row and column first
    clc                         // carry clear = set the cursor
    ldx #12                     // row
    ldy #14                     // column
    jsr PLOT
    lda #'*'
    jsr CHROUT

// Text straight to the screen: screen codes, and a color for every character
    ldx #direct_end - direct - 1
!:  lda direct,x
    sta $0400 + 20 * 40 + 4,x
    lda #7                      // yellow
    sta $d800 + 20 * 40 + 4,x
    dex
    bpl !-
// ...
petscii:
    .byte 147                   // clear the screen
    .byte 5                     // white
    .text "TEXT WITH CHROUT"
    .byte 13, 13                // two new lines
    .byte 28                    // red
    .text "RED "
    .byte 18                    // reverse on
    .text "REVERSE"
    .byte 146                   // reverse off
    .byte 158                   // yellow
    .byte 0                     // end
.encoding "screencode_upper"
```

## constraints
- `CHROUT` needs the KERNAL: `$01` with bit 1 set.
- `CHROUT` does not change X, so X can count the characters.
- In Kick Assembler, you MUST set `.encoding "petscii_upper"` for text that goes through `CHROUT`, and `"screencode_upper"` for text written straight to the screen. The letters have different numbers in the two.

## verification
- Covers: the picture, on PAL in VICE. Real hardware has not been run.
- The picture was compared with a separate model that places the characters of the ROM: 0 wrong pixels.
- `scripts/test-vice.ps1` runs the program. `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the star one column to the right fails the test, as it should.

## links
- screen codes: [../charset/screen-codes.md](../charset/screen-codes.md)
- PETSCII: [../charset/petscii.md](../charset/petscii.md)
- numbers: [../algorithms/number-conversion.md](../algorithms/number-conversion.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
