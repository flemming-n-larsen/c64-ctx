---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "Let code write into its own instructions: number, address, opcode, jump, register; tested."
keywords: [self-modifying code, SMC, patch operand, patch opcode, modify address, unrolled code, RTS trick]
---

# Code that changes itself
A program in RAM can write into its own instructions. The page shows what you can change, how many cycles it saves, and how to write it in Kick Assembler.

## facts
- An instruction in RAM is made of ordinary bytes that you can write to. The byte after the opcode is the number, or the low byte of the address.
- The 6510 has no cache, so the new byte counts the next time the instruction runs.
- This saves time when you write a value once and read it many times. Writing it takes 4 cycles, or 3 when the changed code is in zero page.

## lookup
| change | instead of | cycles | with it |
|---|---|---:|---:|
| the number: `ADC #n` | `ADC` zp | 3 | 2 |
| the address: `LDA $xxxx,Y` | `LDA ($FB),Y` | 5 | 4 |
| the address: `STA $xxxx,X` | `STA ($FB),Y` | 6 | 5 |
| the instruction: `INX` or `DEX` | test a flag, then branch | 8 | 2 |
| the jump: `JSR $xxxx` + `RTS` | `JSR` to `JMP ($FB)` + `RTS` | 17 | 12 |
| save a register: `STX` into `LDX #n` | `STX` zp, `LDX` zp | 6 | 6, but no zero page |

| job | plain | self-modifying |
|---|---:|---:|
| add a number 40 times | 323 | 287 |
| copy 40 bytes from an address known only now | 601 | 561 |

## lookup — Kick Assembler
| write | means |
|---|---|
| `lda value: #0` | `value` is the byte after the opcode |
| `lda source: $ffff,y` | `source` is the low byte, `source+1` the high byte |
| `step:` on its own line before `inx` | `step` is the opcode itself |

## lookup — more uses
| use | page |
|---|---|
| stop unrolled code early: write `RTS` over one of its instructions | the example program |
| a program that writes a whole routine | [speedcode.md](speedcode.md) |
| fill and copy large areas | [speed.md](speed.md) |

## examples
The program runs all six uses and checks their results. For four of them it also counts the cycles. It reaches `passed` only when all are right.

The whole program: [../examples/optimization/self-modifying-code.asm](../examples/optimization/self-modifying-code.asm)

The most important lines:

```kickass excerpt
again:
    // 1. a number: add 6 forty times
    lda #6
    sta zp
    sta number                  // writes the operand of ADC below
    ldx #40
    Begin()
    lda #0
    clc
sum1:
    adc zp
    dex
    bne sum1
    SamePage(sum1)
    End(323)
    ldx #40
    Begin()
    lda #0
    clc
sum2:
    adc number: #0              // Kick Assembler: "number" is the byte after ADC
    dex
    bne sum2
    SamePage(sum2)
    sta result
    End(287)
    lda result
    cmp #40*6
    jne failed
```

## constraints
- The code MUST be in RAM. A write to ROM changes the RAM below it, not the instruction.
- The routine MUST set all changed bytes when it starts. Otherwise the second run begins with whatever the first one left.
- An address is two bytes, so for a moment only one of them is new. An interrupt between the two writes MUST NOT run that instruction.
- Write a number of the right size in the source, such as `$ffff` for an address. The assembler then does not choose the zero-page form.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the `RTS` in the unrolled code fails the test, as it should.

## links
- other small tricks: [advanced.md](advanced.md)
- common mistakes: [../cpu/pitfalls.md](../cpu/pitfalls.md)
- jump tables: [../tasks/dispatch.md](../tasks/dispatch.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Advanced optimizing](https://codebase64.net/doku.php?id=base:advanced_optimizing), by Bitbreaker — CC BY-NC-SA 4.0
