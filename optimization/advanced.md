---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "Small tricks next to the plain way: same result, fewer cycles; all measured."
keywords: [cycle saving, countdown loop, tail call, LAX, SBX, DCP, 16-bit compare, zero page loop]
---

# Small tricks that save a few cycles
Each trick stands next to the plain way of doing the same job, with the cycles measured for both. Use it when you have a short piece of code that must run a little faster.

## lookup
| plain | cycles | trick | cycles |
|---|---:|---|---:|
| 40 rounds up: `INX` `CPX #40` `BNE` | 481 | down: `DEX` `BPL` | 401 |
| `LDA` abs, `TAX` | 6 | `LAX` abs | 4 |
| X − 5: `TXA` `SEC` `SBC #5` `TAX` | 8 | `TXA` `SBX #5` | 4 |
| `DEC` zp, `LDA #`, `CMP` zp | 10 | `LDA #`, `DCP` zp | 7 |
| last call in a routine: `JSR` `RTS` | 24 | `JMP` | 15 |
| branch to another page, 40 rounds | 252 | same page | 213 |

## lookup — good to know
| fact | why |
|---|---|
| **A loop in zero page is not faster.** Here both take 573 cycles. | The CPU reads an opcode in 1 cycle everywhere. Only the *data* in zero page is faster. |
| Code that changes itself is faster in zero page. | `INC` is 5 cycles there instead of 6: [self-modifying-code.md](self-modifying-code.md). |
| `CMP` destroys the carry. | In a 16-bit subtraction, do not compare between the two `SBC`. |
| After `CMP` and `BCS`, the carry is 0. | `ADC` needs no `CLC`. |
| `CMP` on the low bytes, then `SBC` on the high bytes, compares two 16-bit numbers. | Carry is 1 when the first is larger or equal. Nothing is stored. |
| `LSR` on `$80` counts eight rounds without X or Y. | The bit falls into the carry in round 8, and `ROR` puts it back. |

## examples
The program runs every trick, checks its result and counts its cycles. It reaches `passed` only when all are right.

The whole program: [../examples/optimization/advanced.asm](../examples/optimization/advanced.asm)

## constraints
- `LAX`, `SBX` and `DCP` are not documented by MOS. They work on every C64, but not on a 65C02 or 65816: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).
- Loops with `BPL` MUST start at 127 or lower.
- `SBX` subtracts from A **and** X. With `TXA` before it, they are equal.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects a faster loop in zero page fails the test, as it should.

## links
- larger savings, which you should try first: [speed.md](speed.md)
- tables for multiplication: [../math/multiply.md](../math/multiply.md)
- jump tables: [../tasks/dispatch.md](../tasks/dispatch.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Advanced optimizing](https://codebase64.net/doku.php?id=base:advanced_optimizing), by Bitbreaker — CC BY-NC-SA 4.0
