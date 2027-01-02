---
type: index
domain: vic
source: c64ref
---

# The video chip
The VIC-II draws everything you see: text, bitmaps, sprites and the border. It does so line by line, and a program that knows which line it has reached can change the picture on the way. Nearly every effect on the C64 is built on that.

This folder covers banks, timing and the different versions of the chip. The registers themselves are in [the register list](../io/vic-ii.md).

![Four bands: text, checkerboard, text, checkerboard](../images/vic-banks.png)

## pages
### Setting it up
| topic | page | what you get |
|---|---|---|
| Registers and their bits | [io/vic-ii.md](../io/vic-ii.md) | All 47 registers, what unused bits give back |
| Banks, `$DD00`, `$D018`, character ROM | [memory-and-banking.md](memory-and-banking.md) | Formula for both registers, picture of all four banks |
| Screen modes: ECM, BMM, MCM | [graphics/screen-modes.md](../graphics/screen-modes.md) | All eight combinations in one picture |
| The 16 colors | [colors/palette.md](../colors/palette.md) | The numbers you write to the color registers |
| Sprite setup and sprite-specific behavior | [sprites](../sprites/README.md) | Setup, priority, collisions, cost |

### Timing
| topic | page | what you get |
|---|---|---|
| Cycles per line, cost of sprites and bad lines | [timing.md](timing.md) | All 256 sprite combinations |
| When a line is a bad line | [concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md) | The three conditions |
| Avoid all bad lines and keep sprites | [effects/no-bad-lines.md](../effects/no-bad-lines.md) | Display off only in line 48 |
| Raster interrupt | [irq/raster-interrupt.md](../irq/raster-interrupt.md) | With and without the KERNAL |
| Gray dots on the 8565 | [gray-dots.md](gray-dots.md) | When they come, and how to hide them |
| What PAL and NTSC are, and the chips | [variants.md](variants.md) | Lines, cycles, one system or both, detection |

### The picture
| topic | page | what you get |
|---|---|---|
| Borders, raster lines, sprite coordinates | [concepts/screen-geometry.md](../concepts/screen-geometry.md) | Corners and edges |
| Modes made with timing (FLI and others) | [display-modes](../display-modes/README.md) | One page for each technique |

## related
- [I/O](../io/README.md): the other chips, register by register.
- [Graphics](../graphics/README.md): start here when the question is about a picture mode.
- [Concepts](../concepts/README.md): memory, geometry, color mixing and interrupts.
- [Tasks](../tasks/README.md): short recipes that use the VIC-II.
