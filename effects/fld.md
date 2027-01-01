---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Flexible Line Distance: push the screen down by delaying the next bad line."
keywords: [FLD, flexible line distance, vertical movement, bad line delay, bounce]
---

# FLD: move the whole screen down
Push the text screen down by any number of lines without copying any memory. You can use this to make the screen bounce.

## facts
- The VIC-II starts a text row on a bad line: a raster line whose lowest three bits are the same as YSCROLL (`$D011` bits 0–2).
- FLD means Flexible Line Distance. It changes YSCROLL on every line, so that no line matches. The next text row has to wait, and everything below it moves down.
- No memory is moved, so the screen can move any distance, including more than 8 lines.
- In the gap, the VIC-II shows the byte at the last address of its bank (`$3FFF` in bank 0), in black on the background color. Set that byte to 0 for an empty gap.
- The gap has no bad lines. When no sprites are shown, the CPU has all 63 cycles on each line of the gap.

## pictures
![Black stripes in a gap of 20 lines, with the normal text screen below it](../images/fld.png)

The gap is 20 lines high. The stripes are the byte `$3F` from `$3FFF`: two background pixels and six black ones.

## examples
The whole program: [../examples/effects/fld.asm](../examples/effects/fld.asm)

The most important lines:

```kickass excerpt
irq:
    asl $d019
    lda #$1b                    // normal position: first bad line on 51
    sta $d011
    ldx gap
    beq finished
wait:
    lda $d012
!:  cmp $d012                   // wait for the next line
    beq !-
    lda $d011                   // move the next bad line one line down
    clc
    adc #1
    and #7
    ora #$18
    sta $d011
    dex
    bne wait
finished:
    jmp $ea81
```

## constraints
- `$D011` must be back at its start value before line 48. One copy set it back on line 48, and a gap of 5 lines then did not work. YSCROLL was still 0 from the frame before, which made line 48 a bad line.
- Bad lines exist only on lines 48–247. A row that would start on line 248, 249 or 250 is not shown, and you see the byte from `$3FFF` there instead. Gaps of 5, 6 and 7 lines (and 13, 14, 15) show this at the bottom.
- To move only the lower part of the screen, start after the bad line of the last row that must stand still.
- To make the screen bounce, change `gap` once per frame, for example from a sine table.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Gaps of 0–16, 40, 83 and 150 lines were run. Each picture was compared with the picture without a gap, moved down by the same number of lines: 0 wrong pixels, except the cut row on lines 248–250 described above.
- A copy with a gap of 21 fails the test, as it should.

## links
- the other way, up: [line-crunch.md](line-crunch.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- text scrolling: [scrolltext.md](scrolltext.md)
- open borders: [open-borders.md](open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Marek Klampar, [C= Hacking 7](http://www.ffd2.com/fridge/chacking/c=hacking7.txt), "FLD - Scrolling the screen"
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
