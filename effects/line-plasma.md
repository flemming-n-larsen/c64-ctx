---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Plasma with blocks of 4 x 1 pixels in 16 colors, 50 pictures per second, with FPP."
keywords: [plasma, FLI plasma, FPP, color plasma, sine sum, D018, DD00]
---

## facts
- A plasma is a wave to the side plus a wave up and down. The two waves are shared between two parts of the program, so nearly nothing is calculated for each block.
- **Up and down:** 16 color matrices hold the same wave to the side, each one step brighter than the one before. On every raster line, a table chooses the matrix.
- **To the side:** once per frame, the first 40 bytes of the 16 matrices are written again with a new wave. That is 640 bytes for 6720 blocks.
- One byte holds two colors, for two blocks of 4 pixels. The bitmap is the same `%01011010` everywhere, and only its first line is used.
- Every line is a bad line that starts before cycle 12, so the VIC-II begins the same row again. See [fpp.md](fpp.md).
- One byte serves two registers: bits 4–7 choose the matrix in `$D018`, and bits 0–1 choose the bank in `$DD00`. `$DD02` is set to 3, so the other bits reach nothing outside the chip.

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
.const FIRST = 51
.const COUNT = 168                      // lines on the screen
.const DELAY = 27                       // the first STA to $D011 must be done before cycle 14 of line 51
.const LEVELS = 16                      // 8 color matrices in each of VIC bank 1 and 3
.const phase_x = $f7
.const phase_y = $f8
// ...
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
- The first store to `$D011` MUST end before cycle 13 of line 51, and the interrupt MUST come straight from `$FFFE`. One store later, the first one or two blocks of line 51 are wrong.
- Bank 0 and 2 cannot be used: the VIC-II sees the character ROM there instead of matrix 4 to 7.
- Writing under the I/O area needs `$01` = `$34`, and no interrupt may come then.
- `$DD02` = 3 cuts the disk drive off. Set it back to `$3F` before the next part is loaded.
- There are 16 steps up and down. More steps need more matrices, and the time for them is not there: 9 lines are left.
- The CPU does nothing else while the picture is drawn.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the waves and colors: 0 wrong pixels of 53,760 in 24 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with 8 lines less.

## links
- how the lines are chosen: [fpp.md](fpp.md)
- plasma in text mode, with the CPU time free: [plasma.md](plasma.md)
- palette for smooth steps: [../colors/luma-clusters.md](../colors/luma-clusters.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
