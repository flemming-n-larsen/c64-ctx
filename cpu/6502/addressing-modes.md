---
type: reference
domain: cpu/6502
granularity: recipe
verified: vice
summary: "All addressing modes with cycles, page crossing, and the places where an address wraps around."
keywords: [addressing modes, page crossing, wraparound, indirect indexed, JMP indirect bug, double write]
---

# Addressing modes
An addressing mode is the way an instruction says where its data is. Here you can look up how to write each one, how many bytes and cycles it takes, and where an address wraps around instead of going on.

## facts
- An address in page zero takes one byte less than a full address. Without an index it also takes one cycle less.
- A read with an index costs one cycle more when the index takes it into the next page. A write always pays that cycle, and so do `INC`, `ASL` and their like.
- In page zero an indexed address never leaves page zero: `LDA $FB,X` with X = `$20` reads `$1B`.
- `INC`, `DEC`, `ASL`, `LSR`, `ROL` and `ROR` on memory write twice: first the old value, then the new one. This is why `INC $D019` clears the interrupts of the VIC-II.

## lookup
| mode | example | bytes | `LDA` cycles | `STA` cycles | reads |
|---|---|---:|---:|---:|---|
| immediate | `LDA #$12` | 2 | 2 | — | the number itself |
| zero page | `LDA $12` | 2 | 3 | 3 | `$0012` |
| zero page,X | `LDA $12,X` | 2 | 4 | 4 | `$12` + X, inside page zero |
| zero page,Y | `LDX $12,Y` | 2 | 4 | 4 | the same with Y; only `LDX` and `STX` |
| absolute | `LDA $1234` | 3 | 4 | 4 | `$1234` |
| absolute,X or Y | `LDA $1234,X` | 3 | 4, or 5 in the next page | 5 | `$1234` + X |
| (zero page),Y | `LDA ($12),Y` | 2 | 5, or 6 in the next page | 6 | address in `$12`/`$13`, plus Y |
| (zero page,X) | `LDA ($12,X)` | 2 | 6 | 6 | address in `$12` + X and the next byte |

| mode | example | bytes | cycles |
|---|---|---:|---:|
| implied | `INX`, `CLC` | 1 | 2 |
| accumulator | `ASL` | 1 | 2 |
| relative | `BNE` | 2 | 2, 3 when it jumps, 4 when it jumps into another page |
| indirect | `JMP ($1234)` | 3 | 5 |

| trap | what happens |
|---|---|
| `JMP ($12FF)` | the high byte comes from `$1200`, not from `$1300` |
| `LDA ($FF),Y` | the high byte comes from `$00`, the port of the 6510 |
| `LDA $FB,X` with a large X | stays in page zero |
| `LDA.ABS $00FB,X` in Kick Assembler | the long form: goes on into page 1 |

## examples
This is a test of the tables, not a routine to copy.

The whole program: [../../examples/cpu/6502/addressing-modes.asm](../../examples/cpu/6502/addressing-modes.asm)

## constraints
- When every cycle counts, keep a table that you read with an index inside one page: `.align $100`.
- A pointer for `JMP ( )` MUST NOT begin at the last byte of a page.
- `LDA $12,Y` does not exist in page zero. The assembler uses the long form instead, with 3 bytes.
- A branch reaches 128 bytes back and 127 bytes forward, counted from the next instruction.
- The double write can be seen in other registers too: `INC $D020` writes the border color twice.

## verification
- Covers: page crossing, wraparound and the double write, in VICE. Real hardware has not been run.
- The test checks the cycles of indexed reads and writes with and without a new page, and every trap in the last table.
- The other bytes and cycles are those of [instruction-set.md](instruction-set.md), where all 151 opcodes are compared with the source.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with 4 cycles for `STA` absolute,X fails the test, as it should.

## links
- every instruction: [instruction-set.md](instruction-set.md)
- flags: [registers-flags.md](registers-flags.md)
- page zero on the C64: [../../memory/zero-page.md](../../memory/zero-page.md)
- mistakes: [../pitfalls.md](../pitfalls.md)

## sources
- measurement: [../../scripts/test-vice.ps1](../../scripts/test-vice.ps1) and [../../scripts/lib/measure.asm](../../scripts/lib/measure.asm), run against the example of this page.
- c64ref: [6502/cpu_6502.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/6502/cpu_6502.txt): bytes and cycles
- The code is this repository's own.
