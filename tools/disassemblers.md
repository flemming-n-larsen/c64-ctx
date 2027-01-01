---
type: reference
domain: tools
granularity: disassemblers
verified: links
summary: "Tools that turn a C64 program back into source you can read and assemble."
keywords: [disassembler, reverse engineering, IDA Pro, Regenerator, binary analysis]
---

## facts
- A disassembler cannot know what is code and what is data. You mark it, and the program follows the jumps.
- Packed programs must be unpacked first: run them in VICE, stop after unpacking, and save the memory with the monitor, see [../toolchains/vice.md](../toolchains/vice.md).

## lookup
| tool | license | use |
|---|---|---|
| [Regenerator 2000](https://github.com/ricardoquesada/regenerator2000) | Apache-2.0 | Interactive, in a terminal. Made for Commodore 8-bit machines: cross-references, labels, undo, VICE debugger, and a server for AI agents (MCP). Under development. [Website](https://retro.moe/regenerator2000/) |
| [JC64dis](https://github.com/ice00/jc64) | GPL-2.0 | Java. Part of the JC64 project. Under development. |
| [Regenerator](https://csdb.dk/release/?id=247992) | free | The older program that Regenerator 2000 follows. Windows. |
| [IDA Pro](https://hex-rays.com/ida-pro) | commercial | General disassembler with modules for many processors, 6502 and 65C02 included. Knows nothing about the C64. |
| VICE monitor | GPL | `d` disassembles memory while the program runs. |

## constraints
- Programs with undocumented opcodes need a disassembler that knows them; see [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run.

## links
- the instruction set: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)
- finding errors in running code: [debuggers.md](debuggers.md)

## sources
- project page: https://github.com/ricardoquesada/regenerator2000
- project page: https://github.com/ice00/jc64
- IDA: [supported processors](https://docs.hex-rays.com/core/disassembler/specification/supported-processors)
- release data: https://csdb.dk/
