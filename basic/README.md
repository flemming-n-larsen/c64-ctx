---
type: index
domain: basic
source: c64ref
---

# BASIC
The BASIC V2 that you meet when you switch on the C64: every statement and function with an example, the traps, and how to call machine code from it. The examples have been typed into an emulated C64, and the results on these pages are what it put on the screen.

It is also useful when you write assembly, because the BASIC ROM holds routines you can call.

## pages
### The language
| topic | page | what you get |
|---|---|---|
| What a statement or operator does | [keywords.md](keywords.md) | Syntax, example and screen for each; order of operators |
| What a function gives | [functions.md](functions.md) | Examples, limits, rounding, random numbers |
| Variables, names, arrays, memory layout | [variables.md](variables.md) | Also why text makes a program stand still |
| `PRINT`, `INPUT`, `GET`, files, directory | [io.md](io.md) | With the traps of each |
| What an error means | [errors.md](errors.md) | All messages, each with a line that gives it |

### Programs
| topic | page | what you get |
|---|---|---|
| Complete small programs | [examples.md](examples.md) | Keys, menu, hex dump, sorting, a game |
| Colors, sprites and sound with `POKE` | [graphics-sound.md](graphics-sound.md) | Addresses in decimal |
| Machine code from BASIC | [machine-code-bridge.md](machine-code-bridge.md) | `SYS`, `USR`, `DATA`; where code is safe |

### Inside BASIC
| topic | page | what you get |
|---|---|---|
| Lines in memory, and speed | [program-structure.md](program-structure.md) | Milliseconds per statement |
| Token bytes and short forms | [tokens.md](tokens.md) | `$80-$CB` and `$FF` |
| BASIC's pointers and vectors | [vectors.md](vectors.md) | For wedges and new commands |
| ROM routines | [routines.md](routines.md) | Statements, functions, and parameters for `SYS` |

## related
- [KERNAL](../kernal/file-io.md): File status and answers of the drive.
- [Charset](../charset/petscii.md): Codes for `CHR$`, colors and the cursor.
- [Math](../math/float.md): BASIC's numbers from assembly.
- [Tasks](../tasks/program-entrypoints.md): The line `10 SYS 2061`.
- [Memory map](../memory/map.md): Places for machine code.
