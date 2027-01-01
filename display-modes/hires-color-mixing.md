---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Four ways to mix hires bitmap colors: checkerboard, inverted, line pairs, four colors."
keywords: [DCM, ALM, checkerboard dither, RGBA demo, 136 colors, PAL delay line, frame blending]
---

# Mixing colors in a hires bitmap
Put two colors close together, or switch between them in every frame, and they look like a new one. This page compares four ways to do that in an ordinary hires bitmap: how each is set up, how many colors it uses, and how much it flickers.

## facts
All four methods use an ordinary hires bitmap. They need at most two screens and one `$D018` write per frame, so almost all CPU time stays free.

| band in the example | bitmap pattern | screen 0 | screen 1 | colors per cell |
|---|---|---|---|---:|
| 0 static checkerboard | `$AA`, `$55` | a, b | the same | 2 |
| 1 inverted checkerboard | `$AA`, `$55` | a, b | b, a | 2 |
| 2 alternating lines | `$FF`, `$00` | a, b | the same | 2 |
| 3 four colors | `$AA`, `$55` | a, b | c, d | 4 |

- Band 1 inverts the checkerboard without touching the bitmap. Screen 1 holds the same two colors with the nibbles swapped.
- [../concepts/color-mixing.md](../concepts/color-mixing.md) calls band 1 DCM (Dynamic Chequerboard Method) and band 2 ALM (Alternate Line Method).
- Two colors give 136 mixes: 120 pairs plus the 16 plain colors.
- A mix fills a whole 8 × 8 cell, so the resolution is 40 × 25 when every cell has its own mix.
- The demo *RGBA* by DaCapo (2011) uses a static checkerboard with a separate color pair per cell. Its name does not mean an alpha channel; we saw no transparency in it.

## pictures
| frame 1 | frame 2 | mean of both |
|---|---|---|
| ![Four bands of patterned cells](../images/hires-mix-1.png) | ![The same bands in the next frame](../images/hires-mix-2.png) | ![The bands mixed](../images/hires-mix-eye.png) |

One cell from each band, twelve times larger. Bands 0–2 mix white and cyan; band 3 mixes four colors.

| band | frame 1 | frame 2 | mean of both |
|---|---|---|---|
| 0 static checkerboard | ![Band 0, frame 1](../images/hires-mix-band0-1.png) | ![Band 0, frame 2](../images/hires-mix-band0-2.png) | ![Band 0, mean](../images/hires-mix-band0-eye.png) |
| 1 inverted checkerboard | ![Band 1, frame 1](../images/hires-mix-band1-1.png) | ![Band 1, frame 2](../images/hires-mix-band1-2.png) | ![Band 1, mean](../images/hires-mix-band1-eye.png) |
| 2 alternating lines | ![Band 2, frame 1](../images/hires-mix-band2-1.png) | ![Band 2, frame 2](../images/hires-mix-band2-2.png) | ![Band 2, mean](../images/hires-mix-band2-eye.png) |
| 3 four colors | ![Band 3, frame 1](../images/hires-mix-band3-1.png) | ![Band 3, frame 2](../images/hires-mix-band3-2.png) | ![Band 3, mean](../images/hires-mix-band3-eye.png) |

Only band 1 is even in the mean. In the other bands the pixels keep different colors, so the eye or the PAL signal must do the rest of the mixing.

## facts — flicker
This is how much the brightness changes from one frame to the next, measured from the two frames of the example (0–255, colors of [../colors/palette.md](../colors/palette.md)):

| band | mean change per pixel | mean change per cell | largest change per cell |
|---|---:|---:|---:|
| 0 static checkerboard | 0 | 0 | 0 |
| 1 inverted checkerboard | 71.8 | 0 | 0 |
| 2 alternating lines | 0 | 0 | 0 |
| 3 four colors | 17.6 | 9.6 | 29.3 |

- Band 1 changes every pixel, but the brightness of a whole cell stays constant.
- Band 3 keeps the change small. It uses colors that are neighbors in brightness, and crosses them: frame 0 shows the darker of one pair with the lighter of the other, and frame 1 the opposite.
- Brightness order, dark to light: 0, 6, 9, 2, 11, 4, 8, 14, 12, 5, 10, 3, 15, 13, 7, 1. In this palette 2/11, 4/8, 5/10 and 3/15 are practically equal.

## examples
The whole program: [../examples/display-modes/hires-color-mixing.asm](../examples/display-modes/hires-color-mixing.asm)

The most important lines:

```kickass excerpt
irq:    asl $d019
        lda $d018
        eor #$10                        // screen $4000 <-> $4400
        sta $d018
frameend:
        jmp $ea81
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. The picture is taken before any video signal exists, so the test does not cover blending by a PAL signal or a screen.
- `scripts/test-vice.ps1` assembles and runs the example. `image:` locks both frames, and `line=` states where the interrupt runs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the images were locked, both frames were compared with a separate model of the four bands: 0 wrong pixels of 64,000 in each frame.
- The flicker table comes from the same two frames. The test does not repeat it.
- A copy with one bitmap pattern changed fails the test, as it should.
- *RGBA* was run in VICE and sampled at three points. It was in bitmap mode (`$D011` = `$3B`) and showed two-color checkerboards that change from cell to cell.

## links
- three colors over three frames: [rgbx.md](rgbx.md)
- color mixing: [../concepts/color-mixing.md](../concepts/color-mixing.md)
- interlaced FLI: [ifli.md](ifli.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- PAL line blending: [Old VIC-II Colors and Color Blending](https://ilesj.wordpress.com/2016/03/30/old-vic-ii-colors-and-color-blending/), Ilkka Sjöstedt, 2016
- *RGBA* by DaCapo, Evoke 2011: [scene.org](https://files.scene.org/view/parties/2011/evoke11/wild/rgba.prg), [Pouët](https://www.pouet.net/prod.php?which=57524)
