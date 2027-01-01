---
type: index
domain: music
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Play a finished tune | [irq-music-player.md](irq-music-player.md) | Raster interrupt, `LoadSid`, time on the screen |
| Tune behind the ROM or the I/O chips | [tune-integration.md](tune-integration.md) | `$01`, copy of the SID registers |
| The right speed on PAL and NTSC | [pal-ntsc-playback.md](pal-ntsc-playback.md) | Timer values |
| Write a player: arpeggio, vibrato, slides | [player.md](player.md) | Complete, with a tune |
| Notes that start late or not at all | [hard-restart.md](hard-restart.md) | Two frames, GATE first |
| `.sid` files | [sid-file-format.md](sid-file-format.md) | PSID and RSID, versions 1 to 5 |
| SID registers, waveforms, filter | [../sid/INDEX.md](../sid/INDEX.md) | |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| SID | [../sid/INDEX.md](../sid/INDEX.md) | Chip registers, waveforms, filter, and direct note playback |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Raster IRQ setup and other prerequisite runtime patterns |
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | Demo/game contexts that schedule music alongside visuals |
| Memory | [../memory/INDEX.md](../memory/INDEX.md) | `$A000-$FFFF` and `$D000-$DFFF` placement constraints |
| IRQ | [../irq/INDEX.md](../irq/INDEX.md) | Canonical interrupt timing, setup, and frame-driven update routes |
