---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "One-line text scroller: smooth x-scroll in $D016 plus moving the text, tested code."
keywords: [scroller, scrolltext, fine scroll, smooth scroll, 38 columns, greetings]
---

## facts
- `$D016` bits 0–2 (XSCROLL) move the picture 0–7 pixels to the **right**. Counting down from 7 to 0 moves the text to the left.
- After 8 pixels the program moves the text one column in screen RAM, puts a new character at the right edge, and starts again at 7.
- With 38 columns (`$D016` bit 3 = 0) the border hides the edge columns, so new characters are not seen appearing.
- `$D016` works on the whole picture. To scroll only one row, set it above the row and set it back below.

## lookup — `$D016`
| bits | meaning |
|---|---|
| 0–2 | XSCROLL, 0–7 pixels to the right |
| 3 | 1 = 40 columns, 0 = 38 columns |
| 4 | 1 = multicolor |

For vertical scrolling, `$D011` bits 0–2 (YSCROLL) and bit 3 (25 or 24 rows) do the same job.

## pictures
| one moment | 80,000 cycles later |
|---|---|
| ![Scroller row with the text entering from the right](../images/scrolltext-1.png) | ![The same row a few pixels further to the left](../images/scrolltext-2.png) |

The light blue blocks at both ends of the row are the wider border of the 38-column mode.

## examples
```kickass
// One-row text scroller, one pixel per frame, rest of the screen stands still.
BasicUpstart2(start)
//! run: cycles=8000000

.const ROW  = 12
.const LINE = 51 + ROW*8 - 2    // two lines above the row
.const TEXT = $0400 + ROW*40
.const fine = $07f0

* = $0810
start:
    sei
    ldx #39
    lda #$20
!:  sta TEXT,x
    dex
    bpl !-
    lda #7
    sta fine
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

irq:                            //! pal: line=145 hits>=100
    asl $d019
    lda $d012                   // write in the border, not inside the last line above
!:  cmp $d012
    beq !-
    lda fine                    // 38 columns and x-scroll 0-7
    sta $d016
    lda #LINE + 10              // first line below the row
!:  cmp $d012
    bne !-
    lda #$c8                    // 40 columns, x-scroll 0
    sta $d016
finished:                       //! pal: line=155 hits>=100
                                //! picture: images/scrolltext-1.png cycles=8000000
                                //! picture: images/scrolltext-2.png cycles=8080000
    dec fine
    bpl done
    lda #7                      // 8 pixels done: move the text one column
    sta fine
    ldx #0
!:  lda TEXT+1,x
    sta TEXT,x
    inx
    cpx #39
    bne !-
next:
    ldx #0
    lda message,x
    bne !+
    sta next+1                  // end of the text: start again
    lda message
!:  sta TEXT+39
    inc next+1
done:
    jmp $ea81

    .encoding "screencode_upper"
message:
    .text "A SCROLLER MOVES THE PICTURE WITH $D016 AND THE TEXT WITH THE CPU.   "
    .byte 0
```

## constraints
- Move the text while the beam is not drawing the row. The example does it just below the row.
- Keep the lines next to the scroller empty. The switch to 38 columns and back can be seen in the border on the line above and the line below.
- For more than one pixel per frame, count down by 2 or 4 and move the text at the wrap.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster lines. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places the ROM font at the expected pixel: 0 wrong pixels in the row in 6 frames with fine scroll 1, 2, 4, 6 and 7. The test does not repeat this, because the picture changes every frame.
- The test was seen to fail on a copy that starts one line later.

## links
- large letters as sprites on a wave: [sprite-wave.md](sprite-wave.md)
- text that moves up: [credits.md](credits.md)
- text as a wave: [dycp.md](dycp.md)
- wide sideways movement: [swing.md](swing.md)
- interrupt setup: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
