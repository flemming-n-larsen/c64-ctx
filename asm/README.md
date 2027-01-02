---
type: index
domain: asm
source: assembler-docs
---

# Assemblers
The code in this repository is written for Kick Assembler. Here you find what each of its directives makes, and a translation table for reading source code written for ACME, 64tass or ca65.

To build and run a program, go to [toolchains](../toolchains/README.md).

## pages
| topic | page | what you get |
|---|---|---|
| What each directive of Kick Assembler makes | [kickassembler.md](kickassembler.md) | Tested byte by byte. Pitfalls, segments, options |
| Read ACME, 64tass, ca65, MADS or PAL source | [rosetta.md](rosetta.md) | The same thing in each of them and in Kick Assembler |
| Start a program with RUN | [tasks/program-entrypoints.md](../tasks/program-entrypoints.md) | The BASIC line and the load address |

## related
- [CPU](../cpu/6502/README.md): mnemonics, addressing modes and opcode bytes.
- [Memory](../memory/README.md): load addresses, and where code and data can stand.
- [Tasks](../tasks/README.md): short assembly recipes for everyday jobs.
- [Toolchains](../toolchains/vice.md): build, run in VICE, find errors.
- [BASIC](../basic/machine-code-bridge.md): start machine code with `SYS`.
