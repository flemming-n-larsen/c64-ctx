---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A logo that bends in two directions: each column has its own height, each line its own x."
keywords: [bending logo, bent picture, two waves, rubber, tech-tech, D016, distort, FLI logo]
---

# A logo that bends in two directions
The logo waves up and down and from side to side at the same time. The page shows how to combine the two movements and what it costs to make the picture or the movement larger. A second program bends a FLI logo, and there the colors move along.

## facts
- The program uses two effects at the same time. They do not disturb each other.
- **Up and down:** in every frame the program draws the picture again, in characters. Each column of 8 pixels starts at its own line. [dycp.md](dycp.md) uses the same idea.
- **To the sides:** the VIC-II moves each line by 0 to 15 pixels. `$D016` gives 0–7. A second character set, with the picture one column further to the right, gives 8 more. [swing.md](swing.md) uses the same idea.
- Each byte is stored twice, once in each character set. That costs 5 more cycles per byte and doubles the movement.
- The sideways wave needs no work between frames. It is a table of 256 steps that ends where it starts, and the program only starts reading at another place in it.
- Each column has two empty lines above it and two below it. They overwrite the old picture, so nothing has to be cleared.

- **Colors that move along:** in a FLI picture every line has its own colors in screen RAM. A column then moves up and down when its bitmap bytes and its color bytes are both written again. That takes 16 cycles for each byte of the logo.
- The FLI loop has 3 spare cycles per line even when it also writes `$D016`. So the FLI logo can wave to the sides too, 0 to 7 pixels, and nothing has to be drawn for that.

## lookup
| event | raster line (PAL) |
|---|---:|
| stable raster | 82 |
| window of 16 rows | 83–210 |
| drawing | 211 to 47 in the next frame |

| FLI logo, 14 × 7 characters | raster line (PAL) |
|---|---:|
| stable raster | 119 |
| logo | 123–178 |
| drawing | 179 to 78 in the next frame |

| to change | cost |
|---|---:|
| one byte of the picture, two character sets | 14 cycles |
| 8 pixels wider, 53 lines | 742 cycles, 12 raster lines |
| 8 more pixels to the sides: a third character set | 5 cycles for each byte |

## pictures
| one moment | 36 frames later |
|---|---|
| ![The text C64 in many colors, bent like a wave](../images/bent-1.png) | ![The same text with another bend](../images/bent-2.png) |

The FLI logo:

| one moment | 3 times larger |
|---|---|
| ![The letters FLI in many colors, bent](../images/bent-fli.png) | ![The same letters, larger: the color stripes follow the bend](../images/bent-fli-zoom.png) |

## examples
The whole program: [../examples/effects/bent-picture.asm](../examples/effects/bent-picture.asm)

The most important lines:

```kickass excerpt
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

The FLI logo: [../examples/effects/bent-fli.asm](../examples/effects/bent-fli.asm). Each line on the screen has its own place in the bitmap and in one of eight matrices, so the program contains one copy of these lines for each byte.

```kickass excerpt
        .for (var i = 0; i < LINES; i++) {
            .var row = ROW + floor(i / 8)
            lda picture + c*64 + i,x
            sta BITMAP + row*320 + (COLUMN + c)*8 + mod(i, 8)
            lda colors + c*64 + i,x
            sta SCREENS + mod(i, 8)*$400 + row*40 + COLUMN + c
        }
```

## constraints
- In the FLI logo, bit pair `11` has one fixed color, because color memory can't change on each line.
- Keep the FLI logo out of the first three columns. The bitmap is empty there, so the FLI bug is not seen.
- The code that draws the FLI logo takes 12 bytes for each byte: 9.4 KB for 14 columns of 56 lines. A logo with many more columns needs two frames for each step, or a second VIC bank.
- From one frame to the next, a column MUST NOT move further than the number of empty lines, which is 2 here. For a faster wave, make `MARGIN` larger.
- The drawing MUST end before line 80, where the next picture starts. In the example 32 raster lines are free there.
- While the window is shown, the CPU only writes `$D018` and `$D016`. On lines without a bad line you can replace the spare `NOP`s with color changes.
- Columns are 8 pixels wide, so you see steps when the wave up and down is steep. For a smoother wave, give every 4 pixels their own height. That costs an `AND` and an `ORA` for each byte.
- Color memory does not move, so the colors stay in place on the screen while the picture moves.
- **In a bitmap** this is harder. The next 8 lines of a column are 320 bytes further on, so one index register cannot move a whole column. It is simpler to use characters arranged in columns, as here, because 128 lines then follow each other in memory.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that bends the letters of the character ROM: 0 wrong pixels of 15,360 in 12 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that starts 20 cycles later fails the test, as it should.
- The FLI logo was compared with a model, colors included: 0 wrong pixels of 179,200 in 10 moments, for each of 5 start cycles in a row. The test does not repeat this.
- A copy of the FLI logo that reads the colors one line too late fails the test, as it should.

## links
- how FLI works: [../display-modes/fli.md](../display-modes/fli.md)
- only to the sides: [swing.md](swing.md)
- letters that move up and down: [dycp.md](dycp.md)
- each line from any place in a picture: [fpp.md](fpp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
