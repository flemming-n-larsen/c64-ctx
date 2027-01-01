---
type: index
domain: cpu
source: c64ref
---

# The CPU
The C64 has a 6510. It runs the same instructions as the 6502 and adds a port at `$00` and `$01`, which switches ROM and I/O on and off.

The instruction set itself is in the folder [6502](6502/README.md), since it is the same for the whole family.

## pages
### The instructions
| topic | page | what you get |
|---|---|---|
| Everything about the instruction set | [6502](6502/README.md) | Starting page of the folder |
| What each instruction does | [6502/instruction-set.md](6502/instruction-set.md) | Short table of all documented instructions |
| Addressing modes, page crossing, wraparound | [6502/addressing-modes.md](6502/addressing-modes.md) | With cycles |
| Registers, flags, decimal mode, stack | [6502/registers-flags.md](6502/registers-flags.md) | Tested table of `ADC` and `SBC` |
| Undocumented instructions | [6502/illegal-opcodes.md](6502/illegal-opcodes.md) | They work on the 6510, but not on every CPU |

### Writing code that works
| topic | page | what you get |
|---|---|---|
| Mistakes that the assembler does not find | [pitfalls.md](pitfalls.md) | Wrong and right code side by side, tested |
| Find out which CPU is running | [detect-cpu.md](detect-cpu.md) | A 6510, a 65C02 or a 65816, in 13 bytes |

### The port of the 6510
| topic | page | what you get |
|---|---|---|
| The port at `$00` and `$01` | [io/processor-port.md](../io/processor-port.md) | Clock speeds are in [../vic/variants.md](../vic/variants.md) |

## related
- [Memory](../memory/README.md): what stands at each address, and the vectors.
- [KERNAL](../kernal/README.md): which registers the system calls use and change.
