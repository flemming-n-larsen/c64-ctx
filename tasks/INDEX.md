---
type: index
domain: tasks
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| Sprite discovery hub | [../sprites/INDEX.md](../sprites/INDEX.md) | VIC-II sprite routes for registers, display setup, and advanced techniques. |
| Display a sprite | [../sprites/display.md](../sprites/display.md) | Sprite pointer, data block, X/Y position, enable, color. |
| SID chip sound (play notes, freq table, filter, digis) | [../sid/INDEX.md](../sid/INDEX.md) | Hardware-facing SID domain: registers, waveforms, tables, effects, chip detection. |
| Music playback / tune integration | [../music/INDEX.md](../music/INDEX.md) | IRQ players, banking/load-address constraints, music patterns, hard restart. |
| Install a custom character set | [custom-charset.md](custom-charset.md) | Copy the character ROM, draw own characters, set `$D018`. Tested code. |
| Game-loop skeleton | [game-loop.md](game-loop.md) | Once per frame, and what to do when a frame is lost. Tested code. |
| Choose program entrypoint shape | [program-entrypoints.md](program-entrypoints.md) | The `SYS` line and what the machine is like at the start. Tested code. |
| Load or save a file | [load-save-file.md](load-save-file.md) | KERNAL calls, errors and speed. Tested code. |
| Print text or characters | [print-to-screen.md](print-to-screen.md) | `CHROUT`, `PLOT` and direct writing. Tested code. |
| Read keyboard input | [read-keyboard.md](read-keyboard.md) | `GETIN`, the buffer, the key that is down. Tested code. |
| Create raster interrupt | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) | Canonical IRQ recipe with VIC-II raster registers, vectors, and coexistence rules. |
| Switch ROM/RAM/I/O banks | [bank-switch-rom-ram.md](bank-switch-rom-ram.md) | All eight values of `$01`; interrupts with the KERNAL off. Tested code. |
| Move a block of memory | [memory-move.md](memory-move.md) | Which end to start from when areas overlap; cycles. Tested code. |
| Clear / zero a memory region | [memory-clear.md](memory-clear.md) | Any length, or a whole screen; cycles. Tested code. |
| Decimal digit counter with screen display | [../game/scoring.md](../game/scoring.md) | BCD, or directly on the screen. Tested code. |
| Cooperative multitasking / multiple threads | [../irq/cooperative-threads.md](../irq/cooperative-threads.md) | Canonical IRQ-driven threading/scheduler route. |
| Dispatch to handler based on a byte value | [dispatch.md](dispatch.md) | Three jump tables, 11 to 24 cycles. Tested code. |
| Decode variable-length bitfields from a byte stream | [bitstream.md](bitstream.md) | Fields of 1 to 8 bits. Tested code. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | Advanced technique recipes built on top of task primitives (border tricks, rasterbars, plasma, etc.). |
| sprites | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite-specific route that connects the basic task to advanced effects and examples. |
| Music | [../music/INDEX.md](../music/INDEX.md) | Player-level audio workflows built on top of IRQ and banking tasks. |
| BASIC | [../basic/INDEX.md](../basic/INDEX.md) | Loader/SYS patterns, runnable program shapes. |
| KERNAL | [../kernal/INDEX.md](../kernal/INDEX.md) | API calls for file, input, output, time. |
| Memory | [../memory/INDEX.md](../memory/INDEX.md) | Address ranges and vectors. |
| I/O | [../io/INDEX.md](../io/INDEX.md) | Hardware registers. |
| Concepts | [../concepts/INDEX.md](../concepts/INDEX.md) | Constraints used by recipes. |
| IRQ | [../irq/INDEX.md](../irq/INDEX.md) | Canonical interrupt-generic setup, timing, and flow routes. |
