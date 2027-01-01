---
type: reference
domain: concepts
granularity: atomic
verified: vice
summary: "When a line is a bad line, what it costs, and how to avoid or force one; tested."
keywords: [bad lines, badline, cycle theft, DMA steal, YSCROLL, DEN]
---

# Bad lines
On every eighth line of the picture, the VIC-II stops the CPU to read the next row of text. These are the bad lines. They decide how much time a raster effect has, and many effects work by moving them or getting rid of them.

## facts
- On a bad line the VIC-II reads 40 character codes and 40 colors, enough for the next eight lines. This costs the CPU up to 43 cycles.
- A line becomes a bad line when all three of these are true:
  1. It is one of the lines 48–247.
  2. The lowest three bits of its number are the same as YSCROLL, bits 0–2 of `$D011`.
  3. The display was on (`$D011` bit 4) at some point during line 48 of this frame.
- A normal screen has 25 bad lines whatever YSCROLL is. With the usual value, 3, they are lines 51, 59, 67 … 243.
- The VIC-II compares the two numbers all the time, so a write to YSCROLL can remove a bad line, move it or make a new one.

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
| move a picture up | end the bad line in its first cycles: the row goes away | [../effects/line-crunch.md](../effects/line-crunch.md) |
| move a picture sideways | begin a bad line in the middle of a line | [../effects/dma-delay.md](../effects/dma-delay.md) |
| new colors on every line | make every line a bad line | [../display-modes/fli.md](../display-modes/fli.md) |
| free time beside the picture | work in lines 248–311 and 0–47 | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) |

## examples
The program measures the four rows of the table and all eight values of YSCROLL. It only reaches `passed` when every number is right.

The whole program: [../examples/concepts/vic-bad-lines.asm](../examples/concepts/vic-bad-lines.asm)

The most important lines:

```kickass excerpt
.const time = $fb
// ...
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
```

## constraints
- To avoid a bad line, you MUST change YSCROLL before that line starts.
- Switching the display off after line 48 is too late: that frame still has its bad lines.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Two faulty copies fail the test, as they should: one writes in line 47 instead of 48, and one expects 24 bad lines.

## links
- a frame without bad lines: [../effects/no-bad-lines.md](../effects/no-bad-lines.md)
- cycles per line, with sprites: [../vic/timing.md](../vic/timing.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
