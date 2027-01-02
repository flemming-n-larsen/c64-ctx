---
type: index
domain: display-modes
source: c64ref
---

# Picture modes made with timing
The VIC-II can show two colors in a block of 8 × 8 pixels, or four if the pixels are twice as wide. The modes in this folder get around that. Most of them change registers while the picture is being drawn, so they get new colors every few lines.

The price is time. In many of these modes the CPU has no time for anything else while the picture is shown. The ordinary modes are in [graphics](../graphics/README.md), and [color mixing](../concepts/color-mixing.md) explains the basic ideas.

![A striped sun in a dotted evening sky, over a purple grid. Colored bars at the left](../images/nufli.png)

## pages
### New colors on every line
| topic | page | what you get |
|---|---|---|
| FLI: a new `$D018` on every line | [fli.md](fli.md) | How every line becomes a bad line; 8 screen matrices; the FLI bug |
| FLI in all 40 columns | [fli-full-width.md](fli-full-width.md) | One sprite covers the FLI bug and shows the picture there |
| Big FLI: 400 lines that scroll | [fli-400.md](fli-400.md) | Two FLI pictures in two VIC banks, seen as one |
| AFLI: hires FLI | [afli.md](afli.md) | Two new colors in every 8 × 1 pixels |
| FLI with a new background on every line; color of the FLI bug | [fli-background.md](fli-background.md) | `$D021`, `$D018` and `$D011` in 23 cycles |
| HCB: half char bitmap | [hcb.md](hcb.md) | Four new colors in every 4 × 4 pixels; color RAM rewritten every four lines |

### Two pictures in turn
| topic | page | what you get |
|---|---|---|
| MCI: multicolor interlace (Drazlace, True Paint) | [interlace.md](interlace.md) | Two multicolor pictures in turn, half a pixel apart, two writes per frame |
| IFLI: interlaced FLI (Gunpaint, Funpaint, Pixel Perfect) | [ifli.md](ifli.md) | Two FLI pictures in turn, one hires pixel apart |
| ECI / IAFLI: two hires FLI pictures in turn | [eci.md](eci.md) | Four mixed colors in 8 × 1 pixels |
| Two multicolor character sets in turn | [text-interlace.md](text-interlace.md) | 7 shades from 4 colors, with 5 KB instead of 17 |

### Sprites add colors
| topic | page | what you get |
|---|---|---|
| UFLI / UIFLI: FLI over six wide sprites | [ufli.md](ufli.md) | Three colors in 8 × 2 pixels, 288 wide |
| NUFLI / NUIFLI: sprite colors change too, full width | [nufli.md](nufli.md) | 320 × 200 without flicker; the FLI bug is covered |
| MUFLI / MUIFLI: hires or multicolor sprites under FLI | [mufli.md](mufli.md) | Mode and color of each sprite change every two lines |
| SH / SHI: hires with two sprite layers | [sh.md](sh.md) | Four colors at full resolution on 96 pixels, no FLI |
| SHFLI / SHIFLI / SHF-XL: FLI under two sprite layers | [shfli.md](shfli.md) | Eight sprites and a late bad line on every line |
| XFLI / XIFLI: FLI over eight multicolor sprites | [xfli.md](xfli.md) | 192 pixels wide; a new sprite color every second line |
| RGBX: colored sprites behind black text | [rgbx.md](rgbx.md) | Mode of the demo *Colors* (X'2026); 64 mixed colors, 3-frame cycle |

### Without exact timing
| topic | page | what you get |
|---|---|---|
| ECM: extended color mode | [ecm.md](ecm.md) | Text with four backgrounds, or four in every row; 64 characters |
| Hires color mixing: checkerboard, DCM, ALM, four colors | [hires-color-mixing.md](hires-color-mixing.md) | 136 two-color mixes or 4 colors per cell; one `$D018` write per frame |
| Character matrix: a plot area of 128 × 128 pixels | [char-matrix.md](char-matrix.md) | 256 characters as a small bitmap; one plot in 29 cycles |

### Files
| topic | page | what you get |
|---|---|---|
| Picture files: Koala, Art Studio and others | [file-formats.md](file-formats.md) | Sizes and offsets, and a viewer |

## related
- [Graphics](../graphics/README.md): the eight mode combinations the VIC-II has on its own.
- [Screen modes](../graphics/screen-modes.md): all eight combinations, tested.
- [Unofficial modes](../graphics/unofficial-modes.md): a table of names and abbreviations that links back to the pages here.
- [Color mixing](../concepts/color-mixing.md): how to get more colors, with links to tested code.
- [Raster interrupt](../irq/raster-interrupt.md): the setup most of these modes need.
- [Stable timing](../irq/stable-timing.md): needed when a mode writes registers on an exact cycle.
- [Open borders](../effects/open-borders.md): show sprites outside the normal picture.
- [Effects](../effects/README.md): raster bars, fire, plasma and other moving effects.
