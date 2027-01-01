---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Text that scrolls up over the whole screen with $D011, one pixel per frame, one screen."
keywords: [credits, vertical scroll, scroll up, D011, YSCROLL, 24 rows, end text]
---

## facts
- YSCROLL (`$D011` bits 0–2) moves the picture 0 to 7 pixels down. Counting from 7 to 0 moves the text up.
- After 8 pixels, all rows are copied one row up, a new row is written at the bottom, and YSCROLL starts again at 7.
- With 24 rows (`$D011` bit 3 = 0) lines 55 to 246 are seen. The border hides the new row when it is written.
- One screen is enough. The copy begins at the top, just after the picture is finished, and stays ahead of the beam: 6 rows take about 2400 cycles, and the beam needs 7000 to come back to the first row.
- In 7 of 8 frames there is only one write to do.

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
The program is complete.

```kickass
// Text that scrolls up over the whole screen, one pixel per frame.
BasicUpstart2(start)
//! run: cycles=12000000

.const SCREEN = $0400
.const fine = $fb
.const from = $fc                       // the next line of the text

* = $0810
start:
    sei
    ldx #0
!:  lda #' '
    .for (var p = 0; p < 4; p++) sta SCREEN + p*250,x
    lda #1
    .for (var p = 0; p < 4; p++) sta $d800 + p*250,x
    inx
    cpx #250
    bne !-
    lda #0
    sta $d020
    sta $d021
    lda #7
    sta fine
    lda #<text
    sta from
    lda #>text
    sta from+1
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #250
    sta $d012
    lda #$17                            // 24 rows, YSCROLL 7
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                                    //! pal: line=250 hits>=100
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
moved:                                  //! picture: images/credits.png cycles=8000000
                                        //! pal: line=104-105 hits>=20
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
write:                                  // after line 247, so no bad line is made or lost
    lda fine
    ora #$10
    sta $d011
    rts

.encoding "screencode_upper"
.macro Line(s) {
    .fill floor((40 - s.size()) / 2), ' '
    .text s
    .fill 40 - s.size() - floor((40 - s.size()) / 2), ' '
}
text:
    Line("A GAME BY")
    Line("")
    Line("NOBODY IN PARTICULAR")
    Line("")
    Line("")
    Line("GRAPHICS")
    Line("")
    Line("SOMEBODY WITH A JOYSTICK")
    Line("")
    Line("")
    Line("MUSIC")
    Line("")
    Line("THREE VOICES AND A FILTER")
    Line("")
    Line("")
    Line("TESTING")
    Line("")
    Line("A CAT ON THE KEYBOARD")
    Line("")
    Line("")
    Line("THANK YOU FOR PLAYING")
    Line("")
    Line("* * *")
    Line("")
    Line("")
    Line("")
    Line("")
text_end:
```

## constraints
- `$D011` MUST be written after line 247 and before line 48. In between, another YSCROLL makes or removes a bad line.
- **The bad lines move with the text.** Code that counts cycles, such as raster bars or open side borders on the same screen, has to know YSCROLL in every frame.
- Copying takes about 165 lines in every 8th frame. Music and effects must fit in what is left then.
- The colors stay where they are. For colors that follow the text, copy the color memory too: it costs the same time once more.
- 50 pixels per second means that a row is on the screen for less than 4 seconds. For slower text, count down in every second frame.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that places the ROM font at the expected pixel: 0 wrong pixels in 4 frames with YSCROLL 4, 5 and 6. The test does not repeat this, because the picture changes every frame.
- One run with NTSC was looked at, and the text was right there too. Its lines were not measured.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts one line later.

## links
- text to the left: [scrolltext.md](scrolltext.md)
- levels in all directions: [../game/scrolling.md](../game/scrolling.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
