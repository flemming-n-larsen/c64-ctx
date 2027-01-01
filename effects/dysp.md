---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Different Y Sprite Position: eight sprites at different heights in open side borders."
keywords: [DYSP, sprite stretching, D017, side border sprites, different y sprite position]
---

## facts
- DYSP means Different Y Sprite Position: a row of sprites with their own heights, normally while the side borders are open.
- The problem is timing. A line with fewer sprites takes fewer cycles from the CPU, and the code that opens the side borders must run at the same cycle on every line.
- The trick is to place all eight sprites at the same Y, so every line has eight sprites. `$D017` then holds each sprite on its empty first row until the line where its picture must start.
- Clearing a sprite's `$D017` bit and setting it again on the same line makes the VIC-II show the same sprite row once more. If the bit stays clear, the sprite goes to its next row.
- The first and last sprite rows must be empty, because they are repeated. 19 rows are left for the picture.

## lookup — one table byte per raster line
Bit `n` belongs to sprite `n`. Example with sprite 0 starting 2 lines before sprite 1:

| line | `$D017` value | sprite 0 | sprite 1 |
|---:|---|---|---|
| 0 | `%11111111` | row 0 again (empty) | row 0 again (empty) |
| 1 | `%11111110` | goes to the next row | row 0 again |
| 2 | `%11111110` | goes to the next row | row 0 again |
| 3 | `%11111100` | goes to the next row | goes to the next row |

## pictures
| one moment | later |
|---|---|
| ![Eight diamond shapes in a wave, the first one partly in the left border](../images/dysp-1.png) | ![The same shapes further along the wave](../images/dysp-2.png) |

## examples
The whole program: [../examples/effects/dysp.asm](../examples/effects/dysp.asm)

The most important lines:

```kickass excerpt
.const LINE   = 44              // stable raster: irq1 here, irq2 on the next line
.const SPRY   = 50              // every sprite starts here; $D017 moves the picture down
.const HEIGHT = 64              // lines in the open area
.const DELAY  = 53
.const PAD    = 0
.const stretch = $c000          // one byte per line: bit = 1 holds sprite n's current row
.const heights = $c0f0
// ...
stable:
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    ldy #0
    ldx #0
line:                           // 46 cycles; eight sprites take the other 17
    sty $d017                   // 4: expansion off: every sprite may go to its next row
    lda stretch,x               // 4
    sta $d017                   // 4: on again before the line ends: these sprites stay
    lda yscroll,x               // 4
    bit $00                     // 3
    nop                         // 2
    nop                         // 2
    dec $d016                   // 6: open the side border
    sta $d011                   // 4: no bad line here
    inc $d016                   // 6
    inx                         // 2
    cpx #HEIGHT                 // 2
    bne line                    // 3
    .fill 3, NOP
// ...
move:                           // build the table for the next frame
    ldx #HEIGHT-1
    lda #$ff                    // hold every sprite on every line
!:  sta stretch,x
    dex
    bpl !-
    ldx #7
sprite:
    txa                         // each sprite is a little later in the wave
    asl
    asl
    asl
    asl
    clc
    adc phase
    tay
    lda sine,y
    sta heights,x
    tay
    lda #20                     // let go for 20 lines: rows 1-20 of the shape are shown
    sta $fc
!:  lda stretch,y
    and mask,x
    sta stretch,y
    iny
    dec $fc
    bne !-
    dex
    bpl sprite
    rts

phase:  .byte 0
mask:   .fill 8, 255 - (1 << i)
colors: .byte 1, 7, 13, 3, 5, 10, 4, 14
```

## constraints
- The loop must take exactly one raster line: 46 cycles, and eight sprites take the other 17.
- The loop must start at the right cycle. `DELAY` 53 with `PAD` 0 or 1 gives the same timing in every frame. With `PAD` 2 the first frame was wrong, and 2 cycles later (`DELAY` 54, `PAD` 1) all frames were destroyed.
- `$D011` is changed on every line, so that no bad line comes. The text screen below moves down by the height of the area; see [fld.md](fld.md).
- The left border opens one line later than the first loop pass. Keep the smallest height at 2 when a sprite reaches into the border.
- The table for the next frame must be ready before the raster reaches the area.
- A version without `$D017` can use all 21 rows, but its loop must wait a different time on each line, depending on how many sprites are there.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster position. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places the eight shapes at the heights in the table: 0 wrong pixels in the sprite columns in 12 frames. The start of each loop pass was also traced for 305 frames: the same in all of them. Sprite 0 was seen in the open left border. The test does not repeat this, because the picture changes every frame.
- The test was seen to fail on a copy that starts one line later.

## links
- open borders: [open-borders.md](open-borders.md)
- more than eight sprites: [sprite-multiplexer.md](sprite-multiplexer.md)
- the same idea for text: [dycp.md](dycp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Compyx, [DYSP using $d017](https://codebase64.net/doku.php?id=base:dysp_d017) and [DYSP using a cycle table](https://codebase64.net/doku.php?id=base:dysp_cycle_table) — CC BY-NC-SA 4.0
- why `$D017` repeats a row: Pasi Ojala, [C= Hacking 5](http://www.ffd2.com/fridge/chacking/c=hacking5.txt), "Stretching Sprites"
