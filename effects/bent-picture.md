---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A logo that bends in two directions: each column has its own height, each line its own x."
keywords: [bending logo, bent picture, two waves, rubber, tech-tech, D016, distort]
---

## facts
- Two effects are used together, and they do not disturb each other.
- **Up and down:** the program draws the picture again in each frame, in characters. Every column of 8 pixels starts at its own line. This is the idea of [dycp.md](dycp.md).
- **To the sides:** the VIC-II moves every line, 0 to 15 pixels. `$D016` gives 0–7, and a second character set with the picture one column further to the right gives 8 more. This is the idea of [swing.md](swing.md).
- Each byte is stored twice, once for each character set. That costs 5 cycles more per byte, and doubles the movement.
- The wave to the sides needs no work between frames. It lies in a table of 256 steps that ends where it starts, and the program only begins at another place in it.
- Two empty lines above and below each column remove the old picture. Nothing is cleared.

## lookup
| event | raster line (PAL) |
|---|---:|
| stable raster | 82 |
| window of 16 rows | 83–210 |
| drawing | 211 to 47 in the next frame |

| to change | cost |
|---|---:|
| one byte of the picture, two character sets | 14 cycles |
| 8 pixels wider, 53 lines | 742 cycles, 12 raster lines |
| 8 pixels more to the sides: a third character set | 5 cycles for each byte |

## pictures
| one moment | 36 frames later |
|---|---|
| ![The text C64 in many colors, bent like a wave](../images/bent-1.png) | ![The same text with another bend](../images/bent-2.png) |

## examples
The whole program: [../examples/effects/bent-picture.asm](../examples/effects/bent-picture.asm)

The most important lines:

```kickass excerpt
.const LINE    = 80             // stable raster: irq1 here, irq2 on the next line
.const ROW     = 4              // the window: rows 4 to 19
.const COLUMN  = 13             // and columns 13 to 25
.const COUNT   = 128            // lines in the window
.const DELAY   = 9
.const PAD     = 2
.const SCREEN  = $0400
.const set0    = $3000          // characters with the picture
.const set1    = $3800          // the same, 8 pixels to the right
.const WIDTH   = 12             // the picture, in characters: three letters, 4 times wider
.const SCALE   = 7              // and 7 times higher
.const MARGIN  = 2              // empty lines above and below: they remove the old picture
.const HEIGHT  = 7*SCALE + 2*MARGIN
.const WAVE    = 16             // the highest wave: 16 lines up and down
.const from    = $f7
.const number  = $f9
.const pair    = $fa
// ...
stable:
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    ldx side                    // where the wave to the side starts. X goes from 255 to 0 by itself
    .for (var i = 0; i < COUNT; i++) {
        lda set,x               // 4 cycles
        sta $d018               // 4
        lda scroll,x            // 4
        sta $d016               // 4
        inx                     // 2
        .if ((i & 7) == 0) {
            nop                 // bad line: the VIC takes the rest
        } else {
            .fill 21, NOP       // 18 + 45 = 63 cycles
            bit $00
        }
    }
// ...
// Every column of the picture to its own height, in both character sets: 14 cycles for each byte
* = $4000
draw:
    .for (var c = 0; c < WIDTH; c++) {
        lda down
        clc
        adc #c*9
        tax
        ldy height,x
        .for (var i = 0; i < HEIGHT; i++) {
            lda picture + c*HEIGHT + i
            sta set0 + c*128 + i,y
            sta set1 + c*128 + 128 + i,y
        }
    }
    rts
```

## constraints
- From one frame to the next, a column MUST NOT move more than the empty lines: 2 here. Make `MARGIN` larger for a faster wave.
- The drawing MUST end before line 80, where the next picture starts. 32 raster lines are free here.
- During the window the CPU only writes `$D018` and `$D016`. Use the spare `NOP`s for colors on lines without a bad line.
- Columns are 8 pixels wide, so a steep wave up and down has steps. Draw every 4 pixels with their own height for a smoother one: that costs `AND` and `ORA` for each byte.
- The colors belong to the screen and not to the picture, because color memory does not move.
- **In a bitmap** the next 8 lines of a column lie 320 bytes further on, so one index register cannot move a whole column. Characters that stand in columns, as here, are the simple way: 128 lines follow each other in memory.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that bends the letters of the character ROM: 0 wrong pixels of 15,360 in 12 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts 20 cycles later.

## links
- only to the sides: [swing.md](swing.md)
- letters that move up and down: [dycp.md](dycp.md)
- each line from any place in a picture: [fpp.md](fpp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
