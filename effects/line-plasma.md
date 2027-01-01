---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Plasma with blocks of 4 x 1 pixels in 16 colors, 50 pictures per second, with FPP."
keywords: [plasma, FLI plasma, FPP, color plasma, sine sum, D018, DD00]
---

# Plasma in 16 colors
A plasma made of small blocks, 4 × 1 pixels each, with 50 pictures per second. The page shows how two waves are split between two parts of the program, so that almost nothing has to be calculated for each block.

## facts
- A plasma is one wave to the side plus one wave up and down. Each wave is handled by its own part of the program, so almost nothing is calculated for each block.
- **Up and down:** 16 color matrices (tables of colors) all contain the same sideways wave, each one step brighter than the one before. On every raster line, a table chooses the matrix.
- **To the side:** once per frame, the program writes a new wave into the first 40 bytes of the 16 matrices. That is 640 bytes for 13,440 blocks.
- One byte holds two colors, for two blocks of 4 pixels. The bitmap is the same `%01011010` everywhere, and only its first line is used.
- Every line is a bad line that starts before cycle 12, so the VIC-II begins the same row again. [fpp.md](fpp.md) explains this.
- One byte serves two registers. Bits 4–7 choose the matrix in `$D018`, and bits 0–1 choose the bank in `$DD00`. `$DD02` is set to 3, so the other bits have no effect outside the chip.

## lookup
| event | raster line (PAL) |
|---|---:|
| first line of the plasma | 51 |
| last line | 218 |
| calculation finished | 39–40 in the next frame |

| loop, per line | cycles |
|---|---:|
| matrix and bank | 12 |
| `$D011` | 6 |
| free | 2 |

## pictures
| one moment | 41 frames later |
|---|---|
| ![Waves in yellow, orange, brown and blue, made of small blocks](../images/line-plasma-1.png) | ![The waves in another shape](../images/line-plasma-2.png) |

## examples
The whole program: [../examples/effects/line-plasma.asm](../examples/effects/line-plasma.asm)

The most important lines:

```kickass excerpt
irq:
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    wait(DELAY)
    .for (var i = 0; i < COUNT; i++) {  // 20 cycles: all a bad line leaves over
        lda which + i
        sta $d018
        sta $dd00
        lda #$38 | mod(FIRST + i, 8)    // a bad line: the colors are read again
        sta $d011
        nop
    }
// ...
calculate: {
    inc phase_x
    lda phase_y
    sec
    sbc #2
    sta phase_y
    sta down1
    clc
    adc #COUNT/2
    sta down2
    lda #>wave_y
    adc #0
    sta down2+1
    ldx #COUNT/2 - 1                    // which matrix each line shows
lines:
    lda down1: wave_y,x
    sta which,x
    lda down2: wave_y,x
    sta which + COUNT/2,x
    dex
    bpl lines
    lda phase_x                         // colors: the wave to the right + the number of the matrix
    sta right
    ldx #39
columns:
    ldy right: wave_x,x
    .for (var v = 0; v < LEVELS; v++) {
        lda color + v,y
        sta matrix(v),x
    }
    dex
    bpl columns
    rts
}
```

## constraints
- The first store to `$D011` MUST end before cycle 13 of line 51. The interrupt MUST come straight from `$FFFE`. If the write to `$D011` comes one store later, the first one or two blocks of line 51 are wrong.
- You cannot use bank 0 or 2. There the VIC-II sees the character ROM instead of matrix 4 to 7.
- To write to the RAM under the I/O area, `$01` must be `$34`, and no interrupt may come during that time.
- `$DD02` = 3 cuts off the disk drive. Set it back to `$3F` before you load the next part.
- There are 16 steps up and down. More steps need more matrices, and there is no time for them: only 9 lines are left.
- The CPU can do nothing else while the picture is drawn.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the waves and colors: 0 wrong pixels of 53,760 in 24 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with 8 lines less fails the test, as it should.

## links
- how the lines are chosen: [fpp.md](fpp.md)
- plasma in text mode, with the CPU time free: [plasma.md](plasma.md)
- colors that give smooth steps: [../colors/luma-clusters.md](../colors/luma-clusters.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
