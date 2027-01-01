---
type: index
domain: irq
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| IRQ, BRK and NMI: vectors and sources | [overview.md](overview.md) | Vectors with the KERNAL on and off, how to acknowledge. Tested code. |
| Switch the RESTORE key off (NMI lock) | [nmi.md](nmi.md) | One CIA 2 NMI that is never acknowledged. Tested code. |
| Install a raster interrupt | [raster-interrupt.md](raster-interrupt.md) | With and without the KERNAL, ways to acknowledge, usual mistakes. Tested code. |
| Stable raster: same cycle in every frame | [stable-timing.md](stable-timing.md) | Double IRQ for PAL and NTSC. Tested code. |
| Several programs at once (threads) | [cooperative-threads.md](cooperative-threads.md) | One stack part for each, switched by interrupt or by `JSR yield`. Tested code. |
| KERNAL timer IRQ behavior | [../kernal/time-irq.md](../kernal/time-irq.md) | Jiffy clock, stop-key handling, ROM coexistence. |
| IRQ-driven music playback | [../music/irq-music-player.md](../music/irq-music-player.md) | Music-player-specific consumer route. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Long work in an interrupt that other interrupts can break into, with a guard. | [nested.md](nested.md) | nested interrupts, re-entrant, CLI in interrupt, guard, long work, priority |
| Picture above and text below on one screen: when to write each register for a clean edge. | [screen-split.md](screen-split.md) | screen split, bitmap and text, split screen, D011, D018, adventure game |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| I/O | [../io/INDEX.md](../io/INDEX.md) | VIC-II and CIA register facts used by IRQ handlers. |
| memory | [../memory/INDEX.md](../memory/INDEX.md) | RAM/ROM vectors, symbols, and banking context. |
| KERNAL | [../kernal/INDEX.md](../kernal/INDEX.md) | ROM-managed IRQ services and API-side coexistence. |
| effects | [../effects/INDEX.md](../effects/INDEX.md) | Raster effects that consume stable interrupt timing. |
| music | [../music/INDEX.md](../music/INDEX.md) | Frame-driven player integration routes. |
