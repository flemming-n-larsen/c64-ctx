---
type: index
domain: colors
source: c64ref
---

# Colors
The C64 has 16 fixed colors. Here you find their numbers, how bright each one is, and why they look different from one screen or emulator to the next. Brightness matters more than you might think: fades and mixed colors look right when they follow it.

![Sixteen vertical bars in color order, black at the left](../images/palette.png)

## pages
### The colors
| topic | page | what you get |
|---|---|---|
| Numbers and names of the 16 colors | [palette.md](palette.md) | For registers, color RAM and control codes |
| Brightness: the 9 levels (5 on the first VIC-II) | [luma-clusters.md](luma-clusters.md) | For gradients, contrast, fades and color mixing. Tested fade table |
| Which palette, and why colors differ | [palettes.md](palettes.md) | Colodore, Commodore 64 Ultimate, VICE, pepto; palette file |

### Where colors are set
| topic | page | what you get |
|---|---|---|
| Color registers of the VIC-II | [io/vic-ii.md](../io/vic-ii.md) | Border, background and sprites |
| Color RAM | [io/color-ram.md](../io/color-ram.md) | `$D800-$DBFF`; the screen uses `$D800-$DBE7` |

## related
- [I/O](../io/README.md): VIC-II and color RAM.
- [Charset](../charset/control-codes.md): Color control codes.
- [Tasks](../tasks/print-to-screen.md): Applying colors while printing.
