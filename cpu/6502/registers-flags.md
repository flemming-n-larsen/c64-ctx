---
type: reference
domain: cpu/6502
granularity: recipe
verified: vice
summary: "Registers and flags: what ADC, SBC, CMP, BIT and decimal mode do to them, and the stack."
keywords: [registers, status flags, carry, overflow, decimal mode, signed compare, stack pointer]
---

# Registers and flags
The 6502 has the registers A, X and Y, a stack pointer and a set of flags. This page shows what each flag means after an addition, subtraction or comparison, and which branch to use.

## facts
- A, X, Y and the stack pointer S have 8 bits, and the program counter has 16. S points to the next free byte in the stack, `$0100` + S.
- After an addition, carry means that the sum was 256 or more. After a subtraction or a comparison it is the other way around: a set carry means that nothing was borrowed.
- V only has a meaning for signed numbers. It says that the result did not fit in −128 to 127.
- An interrupt does not clear the decimal flag. If the main program uses decimal mode, a handler that adds or subtracts needs `CLD` first.

## lookup
| bit | flag | set when |
|---:|---|---|
| 7 | N | bit 7 of the result is 1 |
| 6 | V | the result with sign does not fit; after `BIT`: bit 6 of the memory |
| 5 | — | always 1 in the byte that `PHP` saves |
| 4 | B | 1 in the byte that `PHP` or `BRK` saves, 0 in the one of an interrupt |
| 3 | D | decimal mode is on |
| 2 | I | IRQ must wait; NMI does not |
| 1 | Z | the result is 0 |
| 0 | C | carry, or not borrowed |

| after `CMP #n` | branch |
|---|---|
| A = n | `BEQ` |
| A ≠ n | `BNE` |
| A < n, without sign | `BCC` |
| A ≥ n, without sign | `BCS` |

| calculation | carry before | A | N V Z C after |
|---|:---:|---:|---|
| `$50` + `$10` | 0 | `$60` | – – – – |
| `$50` + `$50` | 0 | `$A0` | N V – – |
| `$FF` + `$01` | 0 | `$00` | – – Z C |
| `$80` + `$80` | 0 | `$00` | – V Z C |
| `$10` + `$10` | 1 | `$21` | – – – – |
| `$50` − `$10` | 1 | `$40` | – – – C |
| `$50` − `$10` | 0 | `$3F` | – – – C |
| `$10` − `$20` | 1 | `$F0` | N – – – |
| `$80` − `$01` | 1 | `$7F` | – V – C |
| decimal 58 + 46 | 0 | `$04` | carry set: 104 |
| decimal 99 + 1 | 0 | `$00` | Z is **not** set |

## examples
This is a test of the tables, not a routine to copy.

The whole program: [../../examples/cpu/6502/registers-flags.asm](../../examples/cpu/6502/registers-flags.asm)

The most important lines:

```kickass excerpt
// Run an addition or subtraction and compare A and the flags N V Z C
.macro Adc(carry, a, b, result, flags) {
    .if (carry == 0) clc
    .if (carry == 1) sec
    lda #a
    adc #b
    Flags(result, flags)
}
.macro Sbc(carry, a, b, result, flags) {
    .if (carry == 0) clc
    .if (carry == 1) sec
    lda #a
    sbc #b
    Flags(result, flags)
}
.macro Flags(result, flags) {
    php
    cmp #result
    bne no
    pla
    and #%11000011              // N V Z C
    cmp #flags
    beq yes
no: jmp test_failed
yes:
}
```

## constraints
- You MUST put `CLC` before `ADC`, and `SEC` before `SBC`, unless the carry is part of the sum.
- `CMP` with `BCC` and `BCS` is for unsigned numbers. For signed numbers see [../pitfalls.md](../pitfalls.md).
- In decimal mode you can only use A and the carry. Z, N and V follow other rules on this CPU.
- `STA`, `STX`, `STY`, `TXS`, `PHA` and the branches change no flag.
- The stack has 256 bytes and wraps around without a warning: after `$0100` comes `$01FF`.

## verification
- Covers: the tables on this page, in VICE. Real hardware has not been run.
- The test checks every row of the calculations, `CMP`, `BIT`, `PHP`, decimal mode, the decimal flag inside an interrupt, and the stack at its end.
- The value of B in the byte that an interrupt saves is tested in [../../irq/overview.md](../../irq/overview.md).
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects no overflow from `$50` + `$50` fails the test, as it should.

## links
- every instruction: [instruction-set.md](instruction-set.md)
- addressing: [addressing-modes.md](addressing-modes.md)
- mistakes: [../pitfalls.md](../pitfalls.md)
- interrupts: [../../irq/overview.md](../../irq/overview.md)

## sources
- measurement: [../../scripts/test-vice.ps1](../../scripts/test-vice.ps1) and [../../scripts/lib/measure.asm](../../scripts/lib/measure.asm), run against the example of this page.
- c64ref: [6502/cpu_6502.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/6502/cpu_6502.txt): names of the flags
- The code is this repository's own.
