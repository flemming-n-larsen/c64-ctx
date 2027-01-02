---
type: index
domain: concepts
source: c64ref
---

# How the C64 works
Background you need before the effects make sense: where the picture starts and ends, why the CPU sometimes stops, and how to get more than 16 colors. If you are new to the C64, read about [bad lines](vic-bad-lines.md) and [the screen](screen-geometry.md) first.

[Good to know](good-to-know.md) collects short tips that save cycles or hours of searching.

![White screen; four sprites fill its corners, four more show thin lines at the edges](../images/screen-geometry.png)

## pages
### The screen
| topic | page | what you get |
|---|---|---|
| Size of the picture, raster lines and borders | [screen-geometry.md](screen-geometry.md) | Look here before you place sprites in the border |
| Bad lines: when the VIC-II stops the CPU | [vic-bad-lines.md](vic-bad-lines.md) | Needed for everything with exact timing |
| Avoid all bad lines and keep sprites | [effects/no-bad-lines.md](../effects/no-bad-lines.md) | Display off only in line 48 |
| Where the screen and the character set are in memory | [vic/memory-and-banking.md](../vic/memory-and-banking.md) | Banks, `$D018` and the character ROM |
| More than 16 colors | [color-mixing.md](color-mixing.md) | Changes on raster lines, FLI, interlace, sprites below the picture and dithering |

### The machine
| topic | page | what you get |
|---|---|---|
| Banking ROM, RAM, I/O, character ROM | [tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | All eight values of `$01`, tested |
| Interrupts: IRQ and NMI | [irq/overview.md](../irq/overview.md) | The vectors and the sources |
| Make a cartridge | [cartridge-modes.md](cartridge-modes.md) | 8 or 16 KB, start code, and what the CPU sees in each mode |
| Make a larger cartridge | [large-cartridges.md](large-cartridges.md) | Banks on Magic Desk and EasyFlash, and the CRT file |
| PETSCII, screen codes and keyboard codes | [charset](../charset/README.md) | Three different ways to number a letter |

### Tips
| topic | page | what you get |
|---|---|---|
| Good to know: short facts that save cycles and time | [good-to-know.md](good-to-know.md) | Each links to the tested page |

## related
- [Memory](../memory/README.md): address ranges and symbols.
- [I/O](../io/README.md): VIC-II, SID, CIA and the processor port.
- [IRQ](../irq/README.md): raster interrupts, stable timing and NMI.
- [Tasks](../tasks/README.md): recipes that combine these ideas.
