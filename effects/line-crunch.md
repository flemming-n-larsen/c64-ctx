---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Take text rows away with YSCROLL: move a whole bitmap up any distance, without copying it."
keywords: [line crunch, linecrunch, vertical scroll, VCBASE, bitmap scroll, move picture]
---

# Line crunch: move the whole picture up
Take rows away at the top of the screen, so that everything below moves up, 8 lines for each row. Together with [FLD](fld.md), which moves the picture down, a bitmap can go any distance without one byte being copied.

## facts
- A text row, or a row of cells in a bitmap, normally takes 8 raster lines. Line crunch makes it take one.
- The row begins as a bad line, and a write to `$D011` ends the bad line before the VIC-II has stopped the CPU. The VIC-II shows one line, counts 40 cells on, and is ready for the next row.
- It works once per raster line, so a row goes away on every line: 24 rows take 24 lines.
- A crunched line costs no extra cycles. The CPU has all 63, because the VIC-II does not read the 40 characters.
- Each crunched row moves the rest of the picture up 7 lines against the beam: 8 lines less to show, and one line used. To move the picture up by `p` lines, where `p` is more than 3, take `(p - 3) / 7` rows away, rounded up.
- The crunched lines show pixels from the picture. Hide them with ECM and bitmap on at the same time (`$D011` = `$78` + YSCROLL): this mode does not exist, and everything is black.

## lookup: one write on each raster line
`line` is the line where the value is written. It decides what the next line does.

| next line | value for YSCROLL | written on `line` |
|---|---|---|
| a row goes away | the lowest 3 bits of `line + 1` | the next line begins as a bad line, and the write there ends it |
| wait, as in FLD | the lowest 3 bits of `line + 3` | no bad line |
| the picture starts on this line | the lowest 3 bits of `line` | a normal bad line |

The write has a small window:

| `STA $D011` starts in cycle | result |
|---|---|
| 0–7 | works |
| 8 | 64 wrong pixels on one line |
| 9 or later | the bad line stops the CPU, and no row goes away |

The cycles are those of the VICE monitor. The write itself comes 3 cycles after the start.

## pictures
| moved up | moved down |
|---|---|
| ![Mountains against a sky in bands of color, cut off near the top of the screen, black below](../images/line-crunch-1.png) | ![The same mountains lower on the screen, with black above](../images/line-crunch-2.png) |

## examples
The whole program: [../examples/effects/line-crunch.asm](../examples/effects/line-crunch.asm). It moves a bitmap from 170 lines above its normal place to 90 lines below it.

The most important lines:

```kickass excerpt
line:                           // exactly 63 cycles, from line 47
    lda table,y
write:
    sta $d011                   // crunch, wait, or start the picture
    ldx #9
!:  dex
    bne !-
    iny
    cpy count
    bne line
// ...
prepare:
    ldx phase
// ...
    lda counts,x
    sta count
    lda rows,x                  // rows to take away
    sta crunched
    ldy #0
!:  cpy crunched
    beq wait
    tya                         // line 48+y is a bad line when it begins...
    and #7
    ora #BLACK
    sta table,y                 // ...until the next value is written
    iny
    bne !-
wait:
    iny                         // no bad line: YSCROLL is that of a line further down
    cpy count
    beq begin
    tya
    clc
    adc #1
    and #7
    ora #BLACK
    sta table-1,y
// ...
wait:
    iny                         // no bad line: YSCROLL is that of a line further down
    cpy count
    beq begin
    tya
    clc
    adc #1
    and #7
    ora #BLACK
    sta table-1,y
    jmp wait
begin:
```

## constraints
- The first row can go away on line 48. The display must be on, and YSCROLL 0 before that line begins.
- The loop must take exactly 63 cycles and start at the same cycle in every frame. Use a [stable raster](../irq/stable-timing.md).
- No sprites on these lines: they take cycles from the loop.
- When `n` rows are away, the picture starts at line 48 + `n` or later. The more it moves up, the lower its upper edge is: with 24 rows away, the last row stands on line 73 in the example.
- After 1,000 cells the VIC-II goes on to the last 24 bytes of the screen memory, and then starts at the beginning again. Switch to black at the end of the picture, as the example does, or draw new rows there, as in [agsp.md](agsp.md).
- A row that would start on line 248 or later is not shown.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. An NTSC line has 65 cycles, so the loop must be changed.
- `scripts/test-vice.ps1` assembles and runs the example, and checks that all 10,527 writes start in cycle 5. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- At five places the picture was compared with a separate model, which takes each pixel from the bitmap in memory: 0 wrong pixels at four of them. At the fifth, the row that would start on line 249 is missing, as described above. The test does not repeat this.
- The window for the write was found by moving all writes one cycle at a time, and comparing each picture with the model.
- A copy with a longer loop fails the test, as it should.

## links
- the other direction, sideways: [dma-delay.md](dma-delay.md)
- both together: [agsp.md](agsp.md)
- with a tall FLI picture: [../display-modes/fli-400.md](../display-modes/fli-400.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code and the picture are this repository's own.
- technique: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.4, "Linecrunch"
