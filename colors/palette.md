---
type: reference
domain: colors
granularity: lookup
verified: source
summary: "The 16 C64 color indices with names, luma level, and RGB approximation."
keywords: [color numbers, palette, RGB values, color RAM nibble]
---

## lookup
| index | symbol | luma | RGB hex |
|---:|---|:---:|---:|
| `$0` | `COL_BLACK` | 0 | `#000000` ![color field](../images/rgb-000000.png) |
| `$1` | `COL_WHITE` | 32 | `#FFFFFF` ![color field](../images/rgb-ffffff.png) |
| `$2` | `COL_RED` | 10 | `#813338` ![color field](../images/rgb-813338.png) |
| `$3` | `COL_CYAN` | 20 | `#75CEC8` ![color field](../images/rgb-75cec8.png) |
| `$4` | `COL_PURPLE` | 12 | `#8E3C97` ![color field](../images/rgb-8e3c97.png) |
| `$5` | `COL_GREEN` | 16 | `#56AC4D` ![color field](../images/rgb-56ac4d.png) |
| `$6` | `COL_BLUE` | 8 | `#2E2C9B` ![color field](../images/rgb-2e2c9b.png) |
| `$7` | `COL_YELLOW` | 24 | `#EDF171` ![color field](../images/rgb-edf171.png) |
| `$8` | `COL_ORANGE` | 12 | `#8E5029` ![color field](../images/rgb-8e5029.png) |
| `$9` | `COL_BROWN` | 8 | `#553800` ![color field](../images/rgb-553800.png) |
| `$A` | `COL_LIGHT_RED` | 16 | `#C46C71` ![color field](../images/rgb-c46c71.png) |
| `$B` | `COL_DARK_GRAY` | 10 | `#4A4A4A` ![color field](../images/rgb-4a4a4a.png) |
| `$C` | `COL_MEDIUM_GRAY` | 15 | `#7B7B7B` ![color field](../images/rgb-7b7b7b.png) |
| `$D` | `COL_LIGHT_GREEN` | 24 | `#A9FF9F` ![color field](../images/rgb-a9ff9f.png) |
| `$E` | `COL_LIGHT_BLUE` | 15 | `#706DEB` ![color field](../images/rgb-706deb.png) |
| `$F` | `COL_LIGHT_GRAY` | 20 | `#B2B2B2` ![color field](../images/rgb-b2b2b2.png) |

## constraints
- Color RAM values MUST be treated as 4-bit color indices `$0-$F`.
- RGB values SHOULD be treated as palette approximations from the local palette page (`Colodore`), not universal analog output truth.
- Luma is on a scale from 0 to 32, for the most common VIC-II revision. First-revision chips have only 5 brightness levels — see [luma-clusters.md](luma-clusters.md).
- Color control-code examples SHOULD cite [../charset/control-codes.md](../charset/control-codes.md).

## examples
The 16 colors as VICE 3.11 shows them with its default palette. These RGB values are not the ones in the table above:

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
                                //! image: pal=b329d937c577dbc8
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
- RGB values are the Colodore palette, calculated from a color model.
