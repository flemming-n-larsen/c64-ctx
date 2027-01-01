---
type: index
domain: cpu/6502
source: c64ref
---

# The 6502 instruction set
The CPU has few parts: the registers A, X and Y, a stack, and a set of flags. These pages show what each instruction does, which flags it changes and how many cycles it takes, and they cover the undocumented instructions that demos and games often use.

## pages
| topic | page | what you get |
|---|---|---|
| What each instruction does | [instruction-set.md](instruction-set.md) | Sorted by kind, with the flags it changes |
| Addressing modes | [addressing-modes.md](addressing-modes.md) | How to write them, and when they cost one cycle more |
| Registers and flags | [registers-flags.md](registers-flags.md) | With tested tables for `ADC` and `SBC` |
| Undocumented instructions | [illegal-opcodes.md](illegal-opcodes.md) | Bytes, how stable they are, and what they are good for |

## related
- [CPU](../README.md): all pages about the processor.
- [Memory](../../memory/README.md): what stands at each address.
- [Tasks](../../tasks/README.md): short recipes that use the instructions.
