---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "One-line text scroller: smooth x-scroll in $D016 plus moving the text, tested code."
keywords: [scroller, scrolltext, fine scroll, smooth scroll, 38 columns, greetings]
---

# A text scroller
One row of text moves smoothly across the screen from right to left. The page shows how to combine a register that moves the picture by pixels with moving the text in memory.

## facts
- `$D016` bits 0–2 (XSCROLL) move the picture 0–7 pixels to the **right**. When you count down from 7 to 0, the text moves to the left.
- After 8 pixels the program moves the text one column in screen RAM, puts a new character at the right edge, and starts again at 7.
- With 38 columns (`$D016` bit 3 = 0), the border covers the columns at the edges. You then do not see new characters appear.
- `$D016` works on the whole picture. To scroll only one row, set it above the row and change it back below.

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
The whole program: [../examples/effects/scrolltext.asm](../examples/effects/scrolltext.asm)

The most important lines:

```kickass excerpt
.const ROW  = 12
.const LINE = 51 + ROW*8 - 2    // two lines above the row
.const TEXT = $0400 + ROW*40
.const fine = $07f0
// ...
irq:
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
finished:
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
```

## constraints
- Move the text while the beam is not drawing the row. The example does it just below the row.
- Keep the lines next to the scroller empty. In the border, you can see the switch to 38 columns and back on the line above and the line below.
- To move more than one pixel per frame, count down by 2 or 4, and move the text when the count starts again.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster lines. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places the ROM font at the expected pixel: 0 wrong pixels in the row in 6 frames with fine scroll 1, 2, 4, 6 and 7. The test does not repeat this, because the picture changes every frame.
- A copy that starts one line later fails the test, as it should.

## links
- letters two rows high: [big-letters.md](big-letters.md)
- large letters as sprites on a wave: [sprite-wave.md](sprite-wave.md)
- text that moves up the screen: [credits.md](credits.md)
- text as a wave: [dycp.md](dycp.md)
- wide sideways movement: [swing.md](swing.md)
- interrupt setup: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
