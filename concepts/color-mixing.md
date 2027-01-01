---
type: reference
domain: concepts
granularity: atomic
verified: pages
summary: "Ways to show more than the 16 colors, or more of them close together; each with tested code."
keywords: [color mixing, color expansion, more than 16 colors, interlacing, dithering, sprite underlay]
---

## facts
- The VIC-II has 16 fixed colors. More colors can only be seen when the eye mixes them, in space or in time.
- The other limit is where colors may stand: two or four in a cell of 8 × 8 pixels. FLI and sprites give more colors in a small place, but no new ones.
- 16 colors give 136 mixes of two: 120 pairs and the 16 plain colors.
- Colors of the same brightness mix best: [../colors/luma-clusters.md](../colors/luma-clusters.md).

## lookup — new colors by mixing
| technique | how | flicker | tested code |
|---|---|:---:|---|
| checkerboard | two colors in turn, pixel by pixel | no | [../display-modes/hires-color-mixing.md](../display-modes/hires-color-mixing.md) |
| ALM, alternate lines | one color on even lines, the other on odd lines | no | [../display-modes/hires-color-mixing.md](../display-modes/hires-color-mixing.md) |
| DCM, changing checkerboard | the two colors change places in every frame | yes | [../display-modes/hires-color-mixing.md](../display-modes/hires-color-mixing.md) |
| two pictures in turn | each is shown 25 times a second on PAL | yes | [../display-modes/interlace.md](../display-modes/interlace.md)<br>[../display-modes/ifli.md](../display-modes/ifli.md)<br>[../display-modes/eci.md](../display-modes/eci.md) |
| three pictures in turn | colored sprites behind black characters | yes | [../display-modes/rgbx.md](../display-modes/rgbx.md) |

## lookup — more colors in a small place
| technique | how | tested code |
|---|---|---|
| raster colors | write a color register while the picture is drawn | [../effects/rasterbars.md](../effects/rasterbars.md) |
| FLI | a bad line on every line, with another screen each time | [../display-modes/fli.md](../display-modes/fli.md)<br>[../display-modes/afli.md](../display-modes/afli.md) |
| FLI with a new background | `$D021` on every line too | [../display-modes/fli-background.md](../display-modes/fli-background.md) |
| half rows | new colors every four lines | [../display-modes/hcb.md](../display-modes/hcb.md) |
| sprites under the bitmap | seen where the bitmap has `0` pixels | [../display-modes/ufli.md](../display-modes/ufli.md)<br>[../display-modes/nufli.md](../display-modes/nufli.md)<br>[../display-modes/mufli.md](../display-modes/mufli.md)<br>[../display-modes/xfli.md](../display-modes/xfli.md) |
| sprites over the bitmap | two layers add two colors at full resolution | [../display-modes/sh.md](../display-modes/sh.md)<br>[../display-modes/shfli.md](../display-modes/shfli.md) |

## constraints
- Two pictures in turn MUST change once per frame, outside the visible picture.
- A screenshot shows one frame. To see a mix of two, blend two screenshots.

## verification
- Covers: nothing is measured here. Every row links to a tested page, and `scripts/audit.ps1` checks that it does.

## links
- brightness: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- names of the modes: [../graphics/unofficial-modes.md](../graphics/unofficial-modes.md)
- official modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- bad lines: [vic-bad-lines.md](vic-bad-lines.md)

## sources
- the tested pages in the tables above
- names ALM and DCM: kodiak64.co.uk, [Luma-driven graphics on C64](https://kodiak64.co.uk/blog/luma-driven-graphics-on-c64)
