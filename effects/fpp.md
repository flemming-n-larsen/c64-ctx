---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "FPP: show any line of a picture on any raster line, to stretch and bend it up and down."
keywords: [FPP, flexible pixel position, stretcher, line doubling, rubber picture, D018, D011]
---

# FPP: stretch and bend a picture up and down
Show any line of a picture on any raster line. You can then stretch the picture, squeeze it or make it wave up and down without moving it in memory. A second program changes the picture only on every second line. That leaves time for light on the waves and for calculating the next frame.

## facts
- FPP means Flexible Pixel Position. On every raster line, the program chooses which line of the picture is shown. It can stretch the picture, squeeze it, turn it upside down or wave it up and down, without moving one byte of it.
- `$D018` chooses the line. It selects one of 6 screens, each with other characters, and one of 8 character sets. That makes 48 lines in one VIC bank.
- `$D011` makes every line a bad line, and does it early in the line. The VIC-II then starts the same row of characters again and shows its top line once more. Only the top line of each character is ever used.
- The loop corrects its own timing. The VIC-II stops the CPU at the same cycle on every line, so an interrupt that comes up to 6 cycles late does no harm.
- Of the 20 cycles per line, 6 are free. That is enough for one `LDA #` and one `STA`.

- **Only every second line:** if only one line of two is a bad line, each choice shows two lines of the picture: the top two lines of a character. The same 48 places in memory then hold a picture of 96 lines.
- The CPU then has 83 cycles for two lines, and only 14 of them are needed for `$D018` and `$D011`.

## lookup
| | FLI | FPP |
|---|---|---|
| bad line starts | after cycle 14 | before cycle 12 |
| CPU cycles left per line | 23 | 20 |
| row counter | goes on, so the 8 lines of a character are shown | starts again, so only line 0 is shown |
| left edge | 3 columns with the FLI bug | all 40 columns are correct |
| start | 3 cycles are possible | 7 cycles are possible, so no stable raster is needed |

| | a bad line on every line | on every second line |
|---|---|---|
| lines in one VIC bank | 48 | 96, in pairs |
| cycles for the CPU | 20 for each line | 83 for two lines |
| two colors for each pair | no time | 16 cycles |
| calculating the next frame | after the picture, until line 38 to 42 | during the picture, 27 cycles for each pair |
| still free | 6 cycles for each line | 24 cycles for each pair |

| memory in the VIC bank | use |
|---|---|
| 6 screens, first 40 bytes of each | 6 × 40 different characters |
| 8 character sets, line 0 of each character | 8 × 6 = 48 lines |
| the other 7 bytes of every character | free |

## pictures
| one moment | 41 frames later |
|---|---|
| ![The word STRETCH, tall, with thin and thick parts](../images/stretch-1.png) | ![The same word with other parts stretched](../images/stretch-2.png) |

Every second line, with light on the waves:

| one moment | 30 frames later |
|---|---|
| ![A carpet with diamonds, light at the top and bottom and dark blue in the middle](../images/carpet-1.png) | ![The same carpet, dark at the top and light below](../images/carpet-2.png) |

## examples
The whole program: [../examples/effects/fpp.asm](../examples/effects/fpp.asm)

The most important lines:

```kickass excerpt
.const FIRST = 51                       // first line of the picture
.const DELAY = 34                       // the first STA to $D018 ends in the right border
.const COUNT = 192                      // lines on the screen
.const LINES = 48                       // lines in memory
.const BANK  = $4000                    // VIC bank 1
// ...
irq:
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    wait(DELAY)
loop:
    .for (var i = 0; i < COUNT; i++) {  // 20 cycles: all a bad line leaves over
        lda which + i                   // which line of the picture is shown here
        sta $d018
        lda #$18 | mod(FIRST + i, 8)    // a bad line again: the VIC starts the same row once more
        sta $d011
        .fill 3, $ea                    // free: 6 cycles
    }
    lda #$7c                            // a forbidden mode: black until the next picture
    sta $d011
    asl $d019
// ...
// ---- the picture in memory ----
// The VIC only shows the first row of the screen, and only the top line of each character.
// A screen uses 40 characters. 6 screens with other characters, times 8 character sets, make 48 lines.
.const codes = List()                   // characters 0-4 and 128-132 lie under the screens; 255 stays empty
.for (var c = 5; c < 255; c++) .if (c < 128 || c > 132) .eval codes.add(c)
.for (var s = 0; s < 6; s++) {
    * = BANK + s*$400 "screen"
    .fill 40, codes.get(s*40 + i)
}
.for (var m = 0; m < 8; m++) {
    .for (var s = 0; s < 6; s++) .for (var c = 0; c < 40; c++) {
        * = BANK + m*$800 + codes.get(s*40 + c)*8 "line"
        .var b = 0
        .for (var x = 0; x < 4; x++) .eval b = b*4 + pixel(c*4 + x, m*6 + s)
        .byte b
    }
}
.function d018(line) .return (mod(line, 6) << 4) | (floor(line / 6) << 1)
```

The carpet, a bad line on every second line: [../examples/effects/carpet.asm](../examples/effects/carpet.asm). The loop has four copies of this code, because the value for `$D011` comes back after 8 lines.

```kickass excerpt
        lda which,x                     // which pair of lines is shown here
        sta $d018
        lda #$18 | mod(FIRST + 2*i, 8)  // a bad line: the VIC starts the same row once more
        sta $d011
        .label lit1 = * + 1
        lda light1,x                    // the light, in the border
        sta $d022
        .label lit2 = * + 1
        lda light2,x
        sta $d023
        clc                             // the same pair of lines in the next frame:
        .label way = * + 1
        lda step,x                      // 0 to 1 further in the carpet
        adc part
        sta part
        tya
        adc #0
        tay
        lda show,y
        sta which,x
        inx
```

## constraints
- With every second line, the picture can only be stretched in steps of two lines. The two lines of a pair always stay together.
- The carpet writes its two colors after the first line of a pair has started. The new light therefore begins on the second line of the pair.
- The loop for every second line MUST take exactly 83 cycles for two lines. None of its tables may cross a page while it reads them.
- The first store to `$D018` MUST end in the right border of line 50. The interrupt MUST come straight from `$FFFE`. With the KERNAL vector, wait 29 cycles less.
- Every line MUST become a bad line before cycle 12. If you write `$D011` later, the VIC-II does not start the row again, and the line shows another part of the characters.
- The picture ends at line 242. Line 247 is the last possible bad line.
- Only the first 40 places of the screen and of the color memory are used. Each column therefore has one color of its own (bit pair `11`), and that color is the same on all lines.
- Do not show sprites on these lines. They take cycles that the loop does not have.
- The CPU can do nothing else from line 50 to 243.
- After the picture, the example calculates the next 192 lines. It is ready on line 38 to 42 of the next frame, and the picture starts again on line 50. Little time is left.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model. The model reads the table and the character shapes from memory and places the pixels of 192 lines. There were 0 wrong pixels in all 40 columns, in 3 moments. The test does not repeat this, because the picture changes every frame.
- The carpet was compared with a model in the same way, colors included. There were 0 wrong pixels in 10 moments. The test does not repeat this.
- With a stable raster, 7 start cycles in a row were tried the same way, and all gave a correct picture. One cycle later the picture was wrong. The interrupt in the example comes at all 7, as the test shows.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits 8 cycles more fails the test, as it should. So do copies of the carpet that take 2 cycles more or less for most pairs.

## links
- a plasma with the same loop: [line-plasma.md](line-plasma.md)
- a bar that turns, with the same loop: [twister.md](twister.md)
- new colors on every line: [../display-modes/fli.md](../display-modes/fli.md)
- movement to the sides, line by line: [swing.md](swing.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
