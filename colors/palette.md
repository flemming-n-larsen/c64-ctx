---
type: reference
domain: colors
granularity: lookup
verified: source
summary: "The 16 C64 colors with names, luma level, and RGB values: Colodore and the older pepto palette."
keywords: [color numbers, palette, RGB values, Colodore, pepto, color RAM nibble]
---

## lookup
| index | symbol | luma | RGB, Colodore (2016) | RGB, pepto (2001) |
|---:|---|:---:|---:|---:|
| `$0` | `COL_BLACK` | 0 | `#000000` ![color field](../images/rgb-000000.png) | `#000000` ![color field](../images/rgb-000000.png) |
| `$1` | `COL_WHITE` | 32 | `#FFFFFF` ![color field](../images/rgb-ffffff.png) | `#FFFFFF` ![color field](../images/rgb-ffffff.png) |
| `$2` | `COL_RED` | 10 | `#813338` ![color field](../images/rgb-813338.png) | `#68372B` ![color field](../images/rgb-68372b.png) |
| `$3` | `COL_CYAN` | 20 | `#75CEC8` ![color field](../images/rgb-75cec8.png) | `#70A4B2` ![color field](../images/rgb-70a4b2.png) |
| `$4` | `COL_PURPLE` | 12 | `#8E3C97` ![color field](../images/rgb-8e3c97.png) | `#6F3D86` ![color field](../images/rgb-6f3d86.png) |
| `$5` | `COL_GREEN` | 16 | `#56AC4D` ![color field](../images/rgb-56ac4d.png) | `#588D43` ![color field](../images/rgb-588d43.png) |
| `$6` | `COL_BLUE` | 8 | `#2E2C9B` ![color field](../images/rgb-2e2c9b.png) | `#352879` ![color field](../images/rgb-352879.png) |
| `$7` | `COL_YELLOW` | 24 | `#EDF171` ![color field](../images/rgb-edf171.png) | `#B8C76F` ![color field](../images/rgb-b8c76f.png) |
| `$8` | `COL_ORANGE` | 12 | `#8E5029` ![color field](../images/rgb-8e5029.png) | `#6F4F25` ![color field](../images/rgb-6f4f25.png) |
| `$9` | `COL_BROWN` | 8 | `#553800` ![color field](../images/rgb-553800.png) | `#433900` ![color field](../images/rgb-433900.png) |
| `$A` | `COL_LIGHT_RED` | 16 | `#C46C71` ![color field](../images/rgb-c46c71.png) | `#9A6759` ![color field](../images/rgb-9a6759.png) |
| `$B` | `COL_DARK_GRAY` | 10 | `#4A4A4A` ![color field](../images/rgb-4a4a4a.png) | `#444444` ![color field](../images/rgb-444444.png) |
| `$C` | `COL_MEDIUM_GRAY` | 15 | `#7B7B7B` ![color field](../images/rgb-7b7b7b.png) | `#6C6C6C` ![color field](../images/rgb-6c6c6c.png) |
| `$D` | `COL_LIGHT_GREEN` | 24 | `#A9FF9F` ![color field](../images/rgb-a9ff9f.png) | `#9AD284` ![color field](../images/rgb-9ad284.png) |
| `$E` | `COL_LIGHT_BLUE` | 15 | `#706DEB` ![color field](../images/rgb-706deb.png) | `#6C5EB5` ![color field](../images/rgb-6c5eb5.png) |
| `$F` | `COL_LIGHT_GRAY` | 20 | `#B2B2B2` ![color field](../images/rgb-b2b2b2.png) | `#959595` ![color field](../images/rgb-959595.png) |

## facts
- The VIC-II makes a video signal, not RGB. An RGB palette is a calculation of how the signal looks on a screen.
- **Colodore** is the palette to use. Philip Timmermann (Pepto) published it in 2016, after measuring the signal again with better tools. All pictures here use it.
- **pepto** is the same author's palette from 2001. Its colors are duller and darker. Many older pictures and tools use it, so a picture with `#68372B` ![color field](../images/rgb-68372b.png) as red has the old palette.
- Colodore has controls for brightness, contrast and color. The values in the table are the author's default set: 50, 100, 50.

## lookup — VICE 3.11
| setting | what is shown |
|---|---|
| default | Neither palette. VICE calculates its own, with saturation and contrast at 1250. |
| `-VICIIextpal -VICIIpalette pepto-pal` | The 2001 palette, changed by the same color settings. |
| `-VICIIextpal -VICIIpalette colodore` | Colodore with stronger colors than the table, changed by the same color settings. |
| the same, and saturation, contrast, brightness, tint and gamma at 1000 | Exactly the colors in the palette file. |

All the options for exact colors, with a palette file of 16 lines such as `81 33 38`:

```text
x64sc -VICIIextpal -VICIIpalette <file.vpl> -VICIIsaturation 1000 -VICIIcontrast 1000 -VICIIbrightness 1000 -VICIItint 1000 -VICIIgamma 1000
```

## constraints
- Color RAM values MUST be treated as 4-bit color indices `$0-$F`.
- New pictures and converters SHOULD use the Colodore column. Read old pictures with the palette they were made with.
- Luma is on a scale from 0 to 32, for the most common VIC-II revision. First-revision chips have only 5 brightness levels — see [luma-clusters.md](luma-clusters.md).
- Color control-code examples SHOULD cite [../charset/control-codes.md](../charset/control-codes.md).

## examples
The 16 colors in the Colodore palette:

![Sixteen vertical bars in color order, black at the left](../images/palette.png)

```kickass
// Sixteen bars, colors 0-15.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
start:
    sei
    lda #$0b
    sta $d020
    sta $d021
    ldx #39
row:
    txa                         // two columns per color
    lsr
    ldy #$a0                    // solid block
    cpx #32
    bcc !+
    ldy #$20
!:  .for (var r = 0; r < 25; r++) sta $d800 + r*40,x
    tya
    .for (var r = 0; r < 25; r++) sta $0400 + r*40,x
    dex
    bmi frame
    jmp row
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=467d7c379e37beb5
                                //! picture: images/palette.png
                                //! zoom: images/color-0.png from=images/palette.png area=32,40,16,16 scale=1
                                //! zoom: images/color-1.png from=images/palette.png area=48,40,16,16 scale=1
                                //! zoom: images/color-2.png from=images/palette.png area=64,40,16,16 scale=1
                                //! zoom: images/color-3.png from=images/palette.png area=80,40,16,16 scale=1
                                //! zoom: images/color-4.png from=images/palette.png area=96,40,16,16 scale=1
                                //! zoom: images/color-5.png from=images/palette.png area=112,40,16,16 scale=1
                                //! zoom: images/color-6.png from=images/palette.png area=128,40,16,16 scale=1
                                //! zoom: images/color-7.png from=images/palette.png area=144,40,16,16 scale=1
                                //! zoom: images/color-8.png from=images/palette.png area=160,40,16,16 scale=1
                                //! zoom: images/color-9.png from=images/palette.png area=176,40,16,16 scale=1
                                //! zoom: images/color-a.png from=images/palette.png area=192,40,16,16 scale=1
                                //! zoom: images/color-b.png from=images/palette.png area=208,40,16,16 scale=1
                                //! zoom: images/color-c.png from=images/palette.png area=224,40,16,16 scale=1
                                //! zoom: images/color-d.png from=images/palette.png area=240,40,16,16 scale=1
                                //! zoom: images/color-e.png from=images/palette.png area=256,40,16,16 scale=1
                                //! zoom: images/color-f.png from=images/palette.png area=272,40,16,16 scale=1
    nop
!:  lda $d012
    cmp #252
    beq !-
    jmp frame
```

## verification
- Covers: the table against its source, and the picture in VICE.
- The picture shows one solid bar for each of the 16 colors. The small color fields used on other pages are cut from it.
- The Colodore values were also calculated from the formula in the author's article: all 16 are equal. The test does not repeat this.
- The rows about VICE were read from its settings and from screenshots.
- `scripts/test-sources.ps1` compares the 2001 values with `pepto-pal.vpl` in VICE 3.11. They are also the values listed on the author's 2001 page.
- `scripts/test-sources.ps1` compares with mist64/c64ref at commit `d9e288a9`: index, name and RGB value of all 16 colors.

## links

- luma clusters: [luma-clusters.md](luma-clusters.md)
- color RAM: [../io/color-ram.md](../io/color-ram.md)
- VIC-II: [../io/vic-ii.md](../io/vic-ii.md)

## sources

- colors index: [INDEX.md](INDEX.md)
- charset controls: [../charset/control-codes.md](../charset/control-codes.md)
- c64ref: [charset/palette_c64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/palette_c64.txt)
- The same script compares `luma` with the table for the most common VIC-II in `colors/script.js`.
- Colodore: Philip Timmermann, [article with the formula](https://www.pepto.de/projects/colorvic/), 2017, and [colodore.com](https://www.colodore.com/)
- pepto: Philip Timmermann, [Commodore VIC-II Color Analysis](https://www.pepto.de/projects/colorvic/2001/), 2001
