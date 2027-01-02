---
type: index
domain: toolchains
source: tool-docs
---

# Build and run
How to turn source code into a program and run it in the emulator VICE, and how to look inside it when it does not work.

VICE can show which raster line and cycle the program has reached. The timing numbers in this repository are measured that way.

## pages
| topic | page | what you get |
|---|---|---|
| Let a program test itself | [self-testing.md](self-testing.md) | Green or red border, exit codes for scripts, and two routines compared for every input |
| See how much time is left | [raster-time.md](raster-time.md) | Border colors, and three ways that work when an effect uses the border |
| Change a program while it runs | [remote.md](remote.md) | New builds start when you save; graphics are swapped without a restart; pictures, video, saved states and joystick from a script |
| Build, run and find errors | [vice.md](vice.md) | Kick Assembler and VICE: options, monitor, stopwatch |

## related
- [Assemblers](../asm/README.md): Kick Assembler, and how to read source for others.
- [BASIC](../basic/README.md): the `SYS` line that starts a `.prg` file.
- [Program types](../tasks/program-entrypoints.md): decide how the program starts before you build it.
- [Memory map](../memory/map.md): load addresses, and safe places for code and data.
