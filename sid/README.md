---
type: index
domain: sid
source: codebase64.net
---

# Sound
The SID has three voices with four waveforms, and one filter. Two versions were made, the 6581 and the 8580, and they do not sound the same, so several of these pages show both.

For complete tunes and players, go to [music](../music/README.md).

![SID 6581: twelve waveforms; three of the mixtures are flat lines](../images/sid-waves-6581.png)

## pages
### First sound
| topic | page | what you get |
|---|---|---|
| Play a note | [play-note.md](play-note.md) | Any voice, sounds from a table |
| Note frequencies, PAL and NTSC | [frequency-table.md](frequency-table.md) | Tables, formula, choose by system |
| SID registers and bits | [registers.md](registers.md) | All 29, and what can be read back |

### Shape the sound
| topic | page | what you get |
|---|---|---|
| Waveforms, ring modulation, sync, mixed waveforms | [waveforms.md](waveforms.md) | Pictures from both SID models |
| Noise | [noise.md](noise.md) | The row of values calculated, and what stops it |
| Attack, decay, sustain, release | [envelope.md](envelope.md) | All times in cycles and ms |
| Filter | [filter-sweep.md](filter-sweep.md) | Cutoff in Hz on both models, sweep |

### More
| topic | page | what you get |
|---|---|---|
| Samples with about 6 bits | [samples-volume-table.md](samples-volume-table.md) | All 256 values of `$D418` and a table; make one for your own SID |
| Samples with 4 bits | [digi-samples.md](digi-samples.md) | 8000 per second through the volume, on both models |
| Samples with 8 bits | [samples-8bit.md](samples-8bit.md) | 7819 per second on one voice, with a tune on the other two |
| 6581 or 8580? | [model-detect.md](model-detect.md) | 34 bytes |
| Players and tunes | [music](../music/README.md) | Play a finished tune or write a player |

## related
- [I/O](../io/README.md): the SID stands at `$D400-$D7FF`, inside the I/O area.
- [Banking](../tasks/bank-switch-rom-ram.md): when the CPU can reach `$D000-$DFFF`.
- [IRQ](../irq/README.md): raster and timer interrupts for players.
- [Tasks](../tasks/README.md): first steps, such as playing one note.
- [Effects](../effects/README.md): borders, sprites, plasma and more to show with the sound.
- [BASIC](../basic/graphics-sound.md): sound from BASIC with `POKE`.
