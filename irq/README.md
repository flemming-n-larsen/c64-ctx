---
type: index
domain: irq
source: codebase64.net
---

# Interrupts
An interrupt stops the main program, runs a short routine, and goes back. On the C64 it is how you play music in the background, split the screen and start an effect on an exact raster line.

New to this? Read the [overview](overview.md), then [the raster interrupt](raster-interrupt.md). When an effect flickers at the edges, you need a [stable raster](stable-timing.md).

![The BASIC start screen; the part between two lines is red, the rest is blue, border included](../images/raster-interrupt.png)

## pages
### Basics
| topic | page | what you get |
|---|---|---|
| IRQ, BRK and NMI: vectors and sources | [overview.md](overview.md) | Vectors with the KERNAL on and off, how to acknowledge |
| Install a raster interrupt | [raster-interrupt.md](raster-interrupt.md) | With and without the KERNAL, ways to acknowledge, usual mistakes |
| Picture above and text below | [screen-split.md](screen-split.md) | When to write each register to get a clean edge |
| The interrupt that the KERNAL runs | [kernal/time-irq.md](../kernal/time-irq.md) | Clock, STOP key, and how to live with it |

### Exact timing
| topic | page | what you get |
|---|---|---|
| Stable raster: same cycle in every frame | [stable-timing.md](stable-timing.md) | Double IRQ for PAL and NTSC |
| Switch the RESTORE key off (NMI lock) | [nmi.md](nmi.md) | One CIA 2 NMI that is never acknowledged |

### Several jobs at once
| topic | page | what you get |
|---|---|---|
| Long work in an interrupt | [nested.md](nested.md) | Other interrupts can break into it, and a guard keeps it from starting twice |
| Several programs at once (threads) | [cooperative-threads.md](cooperative-threads.md) | One stack part for each, switched by IRQ, by NMI or by `JSR yield` |
| Play music from an interrupt | [music/irq-music-player.md](../music/irq-music-player.md) | Once per frame |

## related
- [I/O](../io/README.md): the VIC-II and CIA registers a handler uses.
- [Memory](../memory/README.md): vectors, symbols and banking.
- [KERNAL](../kernal/README.md): what the ROM does in its own interrupt, and how to live with it.
- [Effects](../effects/README.md): raster effects that need stable timing.
- [Music](../music/README.md): play a tune once per frame.
