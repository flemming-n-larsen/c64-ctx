---
type: index
domain: tasks
source: c64ref
---

# Common tasks
Short recipes for things nearly every program does: start, print text, read keys, load a file, copy memory. Take the routine you need, and follow the links when you want to know why it works.

![White, red, reversed and yellow text on a blue screen](../images/print-to-screen.png)

## pages
### Program
| topic | page | what you get |
|---|---|---|
| Start a program with RUN | [program-entrypoints.md](program-entrypoints.md) | The `SYS` line, and what the machine is like at the start |
| A loop that runs once per frame | [game-loop.md](game-loop.md) | And what to do when a frame is lost |
| Switch ROM/RAM/I/O banks | [bank-switch-rom-ram.md](bank-switch-rom-ram.md) | All eight values of `$01`; interrupts with the KERNAL off |
| Raster interrupt | [irq/raster-interrupt.md](../irq/raster-interrupt.md) | Run code on a chosen line |
| Run several programs at once | [irq/cooperative-threads.md](../irq/cooperative-threads.md) | Switched by an interrupt or by the programs |

### Text, keys and files
| topic | page | what you get |
|---|---|---|
| Print text or characters | [print-to-screen.md](print-to-screen.md) | `CHROUT`, `PLOT` and direct writing |
| Read keyboard input | [read-keyboard.md](read-keyboard.md) | `GETIN`, the buffer, the key that is down |
| Load or save a file | [load-save-file.md](load-save-file.md) | KERNAL calls, errors and speed |
| Install a custom character set | [custom-charset.md](custom-charset.md) | Copy the character ROM, draw own characters, set `$D018` |
| Decimal digit counter with screen display | [game/scoring.md](../game/scoring.md) | BCD, or directly on the screen |

### Memory and data
| topic | page | what you get |
|---|---|---|
| Move a block of memory | [memory-move.md](memory-move.md) | Which end to start from when areas overlap; cycles |
| Clear / zero a memory region | [memory-clear.md](memory-clear.md) | Any length, or a whole screen; cycles |
| Dispatch to handler based on a byte value | [dispatch.md](dispatch.md) | Three jump tables, 11 to 24 cycles |
| Decode variable-length bitfields from a byte stream | [bitstream.md](bitstream.md) | Fields of 1 to 8 bits |

### Sprites and sound
| topic | page | what you get |
|---|---|---|
| Show a sprite | [sprites/display.md](../sprites/display.md) | Data, pointer, position and color |
| More about sprites | [sprites](../sprites/README.md) | Starting page for everything about sprites |
| Play notes and samples | [sid](../sid/README.md) | Starting page for the sound chip |
| Play a tune | [music](../music/README.md) | Starting page for music |

## related
- [Effects](../effects/README.md): open borders, raster bars, plasma and other tricks for when the basics work.
- [BASIC](../basic/README.md): loaders, `SYS` lines and programs to run.
- [KERNAL](../kernal/README.md): system calls for files, input, output and time.
- [Memory](../memory/README.md): address ranges and vectors.
- [I/O](../io/README.md): hardware registers.
- [Concepts](../concepts/README.md): the limits behind the recipes.
- [IRQ](../irq/README.md): interrupt setup and timing.
