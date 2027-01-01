---
type: index
domain: memory
source: c64ref
---

# Memory
The C64 has 64 KB of RAM, but ROM and I/O cover parts of it. These pages tell you what is at each address, which bytes you can use, and how to reach the RAM below the ROM.

## pages
| topic | page | what you get |
|---|---|---|
| Unknown address, free memory, mirrors, start values | [map.md](map.md) | Start here |
| Zero page: what is free | [zero-page.md](zero-page.md) | Look here before you use an address that BASIC or the KERNAL also uses |
| Names of addresses | [symbols.md](symbols.md) | Zero page, vectors and the work area of the system |
| What each value of `$01` shows at `$A000`, `$D000`, `$E000` | [tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | Tested table and routines |
| The two RAM bytes below the port at `$00` and `$01` | [hidden-ram.md](hidden-ram.md) | Tested routines to write and read them |

## related
- [Concepts](../concepts/good-to-know.md): Short tips with links.
- [I/O](../io/README.md): Hardware registers in memory space.
- [BASIC](../basic/README.md): Interpreter workspace and vectors.
