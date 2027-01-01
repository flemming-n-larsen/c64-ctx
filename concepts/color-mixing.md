---
type: reference
domain: concepts
granularity: atomic
verified: pages
summary: "Ways to show more than the 16 colors, or more of them close together; each with tested code."
keywords: [color mixing, color expansion, more than 16 colors, interlacing, dithering, sprite underlay]
---

# Show more than 16 colors
The ways to make a picture look like it has more than the 16 colors of the C64, or to put more of them close together. Each row links to a page with tested code.

## facts
- The VIC-II has 16 fixed colors. You can only see more when the eye mixes them, either because they are close together or because they change quickly.
- There is also a limit on where the colors can be: a cell of 8 × 8 pixels can only have two or four. FLI and sprites put more colors in a small place, but do not give new ones.
- If you mix the 16 colors two by two, you get 136 mixes: 120 pairs and the 16 plain colors.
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
- A screenshot shows only one frame. To see a mix of two frames, blend two screenshots.

## verification
- Covers: this page measures nothing itself. Every row links to a tested page, and `scripts/audit.ps1` checks that it does.

## links
- brightness: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- names of the modes: [../graphics/unofficial-modes.md](../graphics/unofficial-modes.md)
- official modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- bad lines: [vic-bad-lines.md](vic-bad-lines.md)

## sources
- the tested pages in the tables above
- names ALM and DCM: kodiak64.co.uk, [Luma-driven graphics on C64](https://kodiak64.co.uk/blog/luma-driven-graphics-on-c64)
