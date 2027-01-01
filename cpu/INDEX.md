---
type: index
domain: cpu
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| The CPU of the C64 is a 6510: a 6502 with a port at `$00` and `$01` | [../io/processor-port.md](../io/processor-port.md) | The instructions are those of the 6502. Clock speeds: [../vic/variants.md](../vic/variants.md). |
| 6502-family instruction set, registers, opcodes | [6502/INDEX.md](6502/INDEX.md) | Instruction set is family-scoped; applies to all 6502 derivatives including the 6510. |
| Registers, flags, decimal mode, stack | [6502/registers-flags.md](6502/registers-flags.md) | Tested table of `ADC` and `SBC`. |
| Addressing modes, page crossing, wraparound | [6502/addressing-modes.md](6502/addressing-modes.md) | With cycles. |
| Instruction behavior | [6502/instruction-set.md](6502/instruction-set.md) | Compact documented opcode semantics. |
| Undocumented opcodes | [6502/illegal-opcodes.md](6502/illegal-opcodes.md) | Agents SHOULD treat illegal opcodes as compatibility-sensitive. |
| Mistakes that the assembler does not find | [pitfalls.md](pitfalls.md) | Wrong and right code side by side, tested. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Which CPU runs the program: a 6510, a 65C02 or a 65816, in 13 bytes. | [detect-cpu.md](detect-cpu.md) | detect CPU, 65C02, 65816, SuperCPU, 6510, 8500, 8502 |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Memory | [../memory/INDEX.md](../memory/INDEX.md) | Addressing targets and vectors. |
| I/O | [../io/processor-port.md](../io/processor-port.md) | 6510 on-chip I/O port. |
| KERNAL | [../kernal/INDEX.md](../kernal/INDEX.md) | Register contracts for system calls. |
