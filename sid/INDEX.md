---
type: index
domain: sid
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| SID registers and bits | [registers.md](registers.md) | All 29, and what can be read back |
| Waveforms, ring modulation, sync, mixed waveforms | [waveforms.md](waveforms.md) | Pictures from both SID models |
| Attack, decay, sustain, release | [envelope.md](envelope.md) | All times in cycles and ms |
| Play a note | [play-note.md](play-note.md) | Any voice, sounds from a table |
| Note frequencies, PAL and NTSC | [frequency-table.md](frequency-table.md) | Tables, formula, choose by system |
| 6581 or 8580? | [model-detect.md](model-detect.md) | 34 bytes |
| Samples | [digi-samples.md](digi-samples.md) | 4 bits, 8000 per second, on both models |
| Filter | [filter-sweep.md](filter-sweep.md) | Cutoff in Hz on both models, sweep |
| Players and tunes | [../music/INDEX.md](../music/INDEX.md) | |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| I/O | [../io/INDEX.md](../io/INDEX.md) | SID lives at `$D400-$D7FF`; banking at `$D000` applies |
| Memory | [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | `$D000-$DFFF` window and banking context |
| Music | [../music/INDEX.md](../music/INDEX.md) | Player/update-loop topics built on top of SID |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Prerequisite recipes: raster interrupt setup |
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | Other demo/game effects (border, sprites, plasma, etc.) |
| IRQ | [../irq/INDEX.md](../irq/INDEX.md) | IRQ/NMI timing and raster/timer setup for music players |
| BASIC | [../basic/graphics-sound.md](../basic/graphics-sound.md) | POKE-based SID access from BASIC |
