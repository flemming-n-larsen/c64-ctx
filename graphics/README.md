---
type: index
domain: graphics
source: c64ref
---

# Graphics
The display modes that are built into the VIC-II, and how to set pixels in them. Three bits choose the mode: together they give eight combinations, five useful and three that only show black.

Want more colors than these modes give? Continue with [picture modes made with timing](../display-modes/README.md).

![Bands of patterned cells in different colors, then a black area, then one row of the first pattern](../images/screen-modes.png)

## pages
### The built-in modes
| topic | page | what you get |
|---|---|---|
| All eight modes | [screen-modes.md](screen-modes.md) | Which bits to set, where the colors come from, and where the data is |
| Extended color mode | [display-modes/ecm.md](../display-modes/ecm.md) | Text with four backgrounds and only 64 characters |
| Set one pixel in a bitmap | [plot.md](plot.md) | 40 cycles in hires, 74 in multicolor |

### More colors
| topic | page | what you get |
|---|---|---|
| More than 16 colors | [concepts/color-mixing.md](../concepts/color-mixing.md) | FLI, interlace, sprites and dithering |
| Names of the unofficial modes | [unofficial-modes.md](unofficial-modes.md) | 22 names such as FLI, IFLI and NUFLI, with links |
| Sprites below the picture | [sprites](../sprites/README.md) | Used by UFLI, NUFLI, MUFLI and others |

## related
- [VIC-II registers](../io/vic-ii.md): the mode bits in `$D011`, `$D016` and `$D018`.
- [VIC](../vic/README.md): timing, banking and everything else about the chip.
- [Memory and banking](../vic/memory-and-banking.md): where screen RAM can stand.
- [Screen geometry](../concepts/screen-geometry.md): sizes and raster lines.
- [Custom characters](../tasks/custom-charset.md): move the character set and set the pointer in `$D018`.
- [Display modes](../display-modes/README.md): one page for each unofficial mode.
- [Effects](../effects/README.md): moving effects for demos and games.
