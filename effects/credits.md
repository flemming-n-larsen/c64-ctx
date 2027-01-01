---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Text that scrolls up over the whole screen with $D011, one pixel per frame, one screen."
keywords: [credits, vertical scroll, scroll up, D011, YSCROLL, 24 rows, end text]
---

# Text that scrolls up
Text for credits or an ending that moves up over the whole screen, one pixel per frame. The page shows how to do it with only one screen in memory.

## facts
- YSCROLL (`$D011` bits 0–2) moves the picture 0 to 7 pixels down. When you count from 7 to 0, the text moves up.
- After 8 pixels the program copies all rows one row up and writes a new row at the bottom. YSCROLL then starts again at 7.
- With 24 rows (`$D011` bit 3 = 0) you see lines 55 to 246. The border hides the new row while it is written.
- One screen is enough. The copy begins at the top, just after the picture is finished, and stays ahead of the beam. Copying 6 rows takes about 2400 cycles, and the beam needs 7000 to come back to the first row.
- In 7 of 8 frames the program only has to do one write.

## lookup
| event | raster line (PAL) |
|---|---:|
| interrupt | 250 |
| all rows moved, every 8th frame | 104–105 of the next frame |

| `$D011` | bits | here |
|---|---|---|
| YSCROLL | 0–2 | 7 down to 0 |
| rows | 3 | 0 = 24 rows |
| screen on | 4 | 1 |

## pictures
![White lines of text in the middle of the screen, cut off at the top](../images/credits.png)

## examples
The whole program: [../examples/effects/credits.asm](../examples/effects/credits.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
.const fine = $fb
.const from = $fc                       // the next line of the text
// ...
irq:
    asl $d019
    dec fine
    bmi row
    jsr write
    jmp $ea81
row:
    lda #7                              // 8 pixels: everything goes one row up
    sta fine
    jsr write
    .for (var part = 0; part < 4; part++) {     // from the top, 6 rows at a time
        ldx #39
!:      .for (var r = part*6; r < part*6 + 6; r++) {
            lda SCREEN + r*40 + 40,x
            sta SCREEN + r*40,x
        }
        dex
        bpl !-
    }
    ldy #39                             // the new row is hidden by the border now
!:  lda (from),y
    sta SCREEN + 24*40,y
    dey
    bpl !-
moved:
    lda from
    clc
    adc #40
    sta from
    bcc !+
    inc from+1
!:  lda from
    cmp #<text_end
    lda from+1
    sbc #>text_end
    bcc !+
    lda #<text                          // start again
    sta from
    lda #>text
    sta from+1
!:  jmp $ea81
```

## constraints
- `$D011` MUST be written after line 247 and before line 48. Between those lines, another YSCROLL makes or removes a bad line.
- **The bad lines move with the text.** Code that counts cycles has to know YSCROLL in every frame. Examples are raster bars or open side borders on the same screen.
- Copying takes about 165 lines in every 8th frame. Music and effects must fit in the time that is left in that frame.
- The colors stay where they are. If they must follow the text, copy the color memory too. That takes the same time once more.
- At 50 pixels per second, a row is on the screen for less than 4 seconds. For slower text, count down only in every second frame.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that places the ROM font at the expected pixel: 0 wrong pixels in 4 frames with YSCROLL 4, 5 and 6. The test does not repeat this, because the picture changes every frame.
- One run with NTSC was looked at, and the text was correct there too. Its lines were not measured.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that starts one line later fails the test, as it should.

## links
- text that moves to the left: [scrolltext.md](scrolltext.md)
- game levels that scroll in all directions: [../game/scrolling.md](../game/scrolling.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
