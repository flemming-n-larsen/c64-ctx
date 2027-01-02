---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "AGSP: scroll a bitmap in all directions over a large map, up to 3 pixels per frame each way."
keywords: [AGSP, any given screen position, bitmap scrolling, multidirectional scroll, VSP game, large map]
---

# AGSP: scroll a bitmap in all directions
Scroll a full bitmap in color over a map that is larger than the screen, in every direction at 50 pictures per second. The VIC-II does the moving, and the program only draws the cells that come into sight.

**AGSP uses [VSP](dma-delay.md), so it crashes some C64s. Read the warning there first.**

## facts
- AGSP puts three tricks together at the top of the screen. [Line crunch](line-crunch.md) takes whole rows away, [FLD](fld.md) waits 0–7 lines, and [VSP](dma-delay.md) moves the picture 0–39 cells to the side. `$D016` does the last 0–7 pixels.
- So the picture can start at any of the 1,024 cells that the VIC-II counts. After the last cell it starts again at the first. A bitmap of 8 KB has exactly 1,024 cells, so the picture goes on without an end.
- When the picture moves one cell, 1 column of 23 cells or 1 row of 40 cells is new. Everything else is already in memory.
- With 38 columns and 169 lines in sight, one column and two rows of the bitmap are always hidden. The program draws the new cells there, one frame before they are shown, so nothing flickers and no second bitmap is needed.
- The new place of a cell is `first cell + row * 40 + column`, and only its lowest 10 bits count.
- It works the same way with characters. One new cell is then 2 bytes and not 10.

- **Sprites:** the sprite pointers are the last 8 bytes of the color matrix, and the same bytes are the colors of cells 1016–1023. Use two matrices. One has all colors. The other has the same colors, but the pointers in the last 8 bytes.
- The VIC-II reads colors only on the bad line of a row, and pointers at the end of every line. So the matrix with all colors is needed for one bad line only, in the row with cells 1016–1023. Everywhere else the other one is used.
- The change back must come right after the bad line, before the pointers are read. With sprites 3–7 there is time for it. The pointers of sprites 0–2 are read too early.

## lookup: one frame on PAL
| lines | what happens |
|---|---|
| 44–46 | the interrupt gets a fixed cycle |
| 47–79 | one write to `$D011` on each line: rows go away, then wait |
| 73–80 | on one of these lines, VSP |
| 81 | at the end of the line, from black to the picture |
| 82–250 | the picture, 304 × 169 pixels |
| 82 to the next 44 | move, draw and calculate the next frame |

| cycles of the change, with sprites 3–7 on that line | |
|---|---|
| 61 of the line before, to 10 | the sprites stop the CPU inside `STA $D018,X` |
| 12 | the write: all colors |
| 12–54 | the bad line |
| after 54 | `STY $D018`: the matrix with the pointers |

| work after line 81 | cycles |
|---|---:|
| no new cells | 1,047 |
| a column and a row in the same frame, the slowest case | 15,027 |
| time there is | about 17,300 |

Both times include the cycles that bad lines take.

## pictures
| | |
|---|---|
| ![A village with trees, roads and houses, seen from above, in the lower part of the screen](../images/agsp-1.png) | ![Another part of the map with a river](../images/agsp-2.png) |

## examples
The whole program: [../examples/effects/agsp.asm](../examples/effects/agsp.asm). It moves in a large curve over a map of 64 × 64 cells, with up to 3 pixels per frame each way.

The most important lines:

```kickass excerpt
each:                           // exactly 63 cycles, from line 47
    lda table,y
crunch:
    sta $d011                   // take one row away, or wait
    ldx #9
!:  dex
    bne !-
    iny
    cpy count
    bne each
    lda yscroll                 // makes this line a bad line in the middle
    jmp (into)                  // each byte further in is one cycle less
slide:
    .fill 37, $c9
    .byte $c5, $ea
delay:
    sta $d011                   // the VIC starts to read here
    lda next
    sta $d011                   // the next line is a normal bad line
// ...
drawColumn:
    lda #23
    sta left
!:  ldy y
    lda mapLo,y
    sta from
    lda mapHi,y
    sta from+1
    iny
    tya
    and #63
    sta y
// ...
addCell:
    clc
    adc cell
    sta cell
    txa
    adc cell+1
    and #3                      // the VIC counts 1024 cells and starts again
    sta cell+1
    rts
```

With an airship made of five sprites over the same map: [../examples/effects/agsp-sprites.asm](../examples/effects/agsp-sprites.asm)

| the change lies in one row | the cells 1016–1023 lie in two rows |
|---|---|
| ![An airship over a road, houses and the coast](../images/agsp-sprites-1.png) | ![The airship over woods and houses](../images/agsp-sprites-2.png) |

The change itself. A timer that counts one raster line tells how late the interrupt is:

```kickass excerpt
.macro Change(extra) {
    lda #TIMER                  // how late is it in this line?
    sec
    sbc $dd04
    sta into2
    lda #ALL
    ldy #POINTERS
    ldx #0
    bpl into2: slide2           // each byte further in is one cycle less
slide2:
    .fill 30, $c9
    .byte $c5, $ea
    nop
on: sta $d018,x                 // the sprites stop the CPU in the middle of this instruction
    wait(extra)
    sty $d018                   // and the bad line stops it in this one
}
```

## constraints
- With sprites as in the second program: use sprites 3–7 only, all five at the same height, and below line 99. The first three rows take their colors before the sprites begin.
- When the sprites are not on the line before the bad line, they don't stop the CPU. Then 13 cycles more are needed between the two writes.
- Each new cell is written to both matrices, except the 8 cells with the pointers. In the slowest frame the second program is ready in line 26, and it must be ready in line 44.
- The top 31 lines of the screen are black: they are needed for up to 25 rows that go away. Put a panel there only if it uses no sprites on lines 46–81 and no text.
- All drawing must be done before line 44. In the example about 2,300 cycles are left in the slowest frame for music and the game, and the interrupt does not count in that.
- The camera must not move more than 8 pixels per frame each way, because only one column and one row are hidden and ready. The example was tested with up to 3.
- The pointers of the sprites are the last 8 bytes of the color matrix. They are also the colors of cells 1016–1023, and these move over the screen. With only one matrix, 8 cells get wrong colors when there are sprites.
- The bitmap has two colors in each cell of 8 × 8 pixels. Multicolor needs color RAM too, so there is one byte more to write for each cell.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. An NTSC line has 65 cycles, so the loop and the delays must be changed.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the cycle of every write. When the drawing is late, the program stops and the test fails. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws the map itself and moves its own camera: 0 wrong pixels of 51,376, in two frames. In two more, which VICE stopped in the middle of the picture, only the lines where it stopped were different. The test does not repeat this.
- The program with sprites was compared with a model that draws the map and the airship: 0 wrong pixels of 2,618,526 in 58 frames. In 33 of them the change came while the sprites were on that line, and in 7 there were two rows.
- The times were taken from 651 frames.
- A copy that draws each cell twice is late, and fails the test, as it should. So does a copy with sprites that makes the change 2 cycles earlier.

## links
- scrolling with characters, which is safe on all machines: [../game/scrolling.md](../game/scrolling.md)
- a level from tiles: [../game/tilemaps.md](../game/tilemaps.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code and the map are this repository's own.
- the three tricks together: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.6, "DMA delay / VSP"
