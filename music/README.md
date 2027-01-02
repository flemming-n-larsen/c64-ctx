---
type: index
domain: music
source: codebase64.net
---

# Music
Play a finished tune in your demo or game, or write your own player. Most tunes only need one call per frame, but where they are in memory and whether the machine is PAL or NTSC can still cause trouble.

How the sound itself is made is in [SID](../sid/README.md). Programs for composing are listed in [music editors](../tools/music-editors.md).

## pages
### Play a tune
| topic | page | what you get |
|---|---|---|
| Play a finished tune | [irq-music-player.md](irq-music-player.md) | Raster interrupt, `LoadSid`, time on the screen |
| A tune from GoatTracker 2 | [goattracker.md](goattracker.md) | Export, sound effects, time of each option, the song file |
| Song file of SID Factory II | [sid-factory-2.md](sid-factory-2.md) | The bytes of a `.sf2` file, and a program that reads them |
| Song file of SID-Wizard | [sid-wizard.md](sid-wizard.md) | The bytes of a `.swm` file, and a program that reads them |
| Tune behind the ROM or the I/O chips | [tune-integration.md](tune-integration.md) | `$01`, copy of the SID registers |
| The right speed on PAL and NTSC | [pal-ntsc-playback.md](pal-ntsc-playback.md) | Timer values |
| Sound effects while the tune plays | [sound-effects.md](sound-effects.md) | For any tune: one write starts an effect |
| Music beside a heavy effect | [tight-time.md](tight-time.md) | Notes calculated in advance or recorded: 193 cycles in every frame |
| `.sid` files | [sid-file-format.md](sid-file-format.md) | PSID and RSID, versions 1 to 5 |

### Write a player
| topic | page | what you get |
|---|---|---|
| Write a player: arpeggio, vibrato, slides | [player.md](player.md) | Complete, with a tune |
| Notes that start late or not at all | [hard-restart.md](hard-restart.md) | Two frames, GATE first |
| Registers, waveforms and the filter | [sid](../sid/README.md) | Starting page for the sound chip |

## related
- [IRQ](../irq/README.md): raster interrupts that call the player once per frame.
- [Tasks](../tasks/README.md): first steps, such as playing one note.
- [Effects](../effects/README.md): what can run on the screen while the music plays.
- [Memory](../memory/README.md): what is in the way at `$A000-$FFFF` and `$D000-$DFFF`.
