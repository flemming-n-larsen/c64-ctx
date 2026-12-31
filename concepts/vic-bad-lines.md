---
type: reference
domain: concepts
granularity: atomic
verified: vice
summary: "When a line is a bad line, what it costs, and how to avoid or force one; tested."
keywords: [bad lines, badline, cycle theft, DMA steal, YSCROLL, DEN]
---

## facts
- On a bad line the VIC-II reads 40 character codes and 40 colors for the next eight lines. The CPU loses up to 43 cycles.
- A line is a bad line when all of this is true:
  1. it is one of the lines 48–247,
  2. the lowest three bits of the line number equal YSCROLL, bits 0–2 of `$D011`,
  3. the display was on (`$D011` bit 4) at some time in line 48 of this frame.
- A normal screen has 25 bad lines for every value of YSCROLL. With the usual value 3 they are lines 51, 59, 67 … 243.
- The comparison goes on all the time. A write to YSCROLL can therefore remove a bad line, move it, or make a new one.

## lookup — one frame, screen part
| program | bad lines | cycles lost |
|---|---:|---:|
| display on, YSCROLL 0, 1, 2 … 7 | 25 | 1,075 |
| display off | 0 | 0 |
| display on only in line 48 | 25 | 1,075 |
| display on, but off in line 48 | 0 | 0 |

## lookup — use
| goal | how | page |
|---|---|---|
| no bad lines, but sprites and raster bars | display off in line 48, on again from line 49 | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) |
| no bad lines, nothing to show | display off all the time; the border then covers sprites too | [../vic/timing.md](../vic/timing.md) |
| move the screen down | keep YSCROLL different from the line number | [../effects/fld.md](../effects/fld.md) |
| new colors on every line | make every line a bad line | [../display-modes/fli.md](../display-modes/fli.md) |
| free time beside the picture | work in lines 248–311 and 0–47 | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) |

## examples
The program measures the four rows of the table and all eight values of YSCROLL. It reaches `passed` only when every number is right:

```kickass
// When is a line a bad line? The timer counts what a whole screen costs.
BasicUpstart2(start)
//! run: cycles=8000000

.const time = $fb

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc04
    sta $dc05
again:
    lda #$0b                    // display off in the whole frame
    sta before
    sta in48
    sta after
    jsr measure
    lda time
    sta none
    lda time+1
    sta none+1

    ldx #7                      // display on, every value of YSCROLL: 25 bad lines
yscroll:
    txa
    ora #$18
    sta before
    sta in48
    sta after
    jsr check25
    dex
    bpl yscroll

    lda #$0b                    // display on only in line 48: still 25 bad lines
    sta before
    sta after
    lda #$1b
    sta in48
    jsr check25

    lda #$0b                    // display on, but not in line 48: no bad lines
    sta in48
    lda #$1b
    sta after
    jsr measure
    jsr subtract
    bne failed
    lda time+1
    bne failed
passed:                         //! pal: line=256 hits>=10
    jmp again
failed:
    inc $d020
    jmp failed

check25:
    jsr measure
    jsr subtract
    cmp #<(25*43)
    bne failed
    lda time+1
    cmp #>(25*43)
    bne failed
    rts

measure:
    lda #46
!:  bit $d011
    bmi !-
    cmp $d012
    bne !-
    lda #$11
    sta $dc0e
    lda before: #0
    sta $d011
    .fill 62, NOP
    lda in48: #0                // in line 48
    sta $d011
    .fill 26, NOP
    lda after: #0               // in line 49
    sta $d011
    .fill 6000, NOP             // more than the rest of the screen
    lda #0
    sta $dc0e
    lda $dc04
    sta time
    lda $dc05
    sta time+1
!:  bit $d011
    bpl !-
    rts

subtract:
    sec
    lda none
    sbc time
    sta time
    lda none+1
    sbc time+1
    sta time+1
    lda time
    rts

none: .word 0
```

## constraints
- To avoid a bad line, YSCROLL MUST be changed before that line starts.
- Switching the display off after line 48 does not stop the bad lines of that frame.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on copies that write in line 47 instead of 48, and that expect 24 bad lines.

## links
- a frame without bad lines: [../effects/no-bad-lines.md](../effects/no-bad-lines.md)
- cycles per line, with sprites: [../vic/timing.md](../vic/timing.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
