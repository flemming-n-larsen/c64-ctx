---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "Creative uses of undocumented opcodes, flags and the stack pointer, against the plain way; tested."
keywords: [undocumented opcodes, illegal opcodes, SBX, SAX, DCP, stack pointer, decimal mode, V flag]
---

# Undocumented opcodes and other unusual tricks
Some undocumented opcodes do the work of two ordinary instructions. The tables compare them with the plain way in bytes and cycles. They also show unusual uses of ordinary instructions, flags and the stack pointer.

## lookup — one instruction for two
The bytes and cycles are for the whole row. In every row, both ways give the same result for all 256 values.

| goal | plain | bytes | cycles | short | bytes | cycles |
|---|---|---:|---:|---|---:|---:|
| X = X + 8 | `TXA` `CLC` `ADC #8` `TAX` | 5 | 8 | `TXA` `SBX #$F8` | 3 | 4 |
| X = low two bits of A, keep A | `TAY` `AND #3` `TAX` `TYA` | 5 | 8 | `LDX #3` `SBX #0` | 4 | 4 |
| store the high half of A, keep A | `TAX` `AND #$F0` `STA` zp `TXA` | 6 | 9 | `LDX #$F0` `SAX` zp | 4 | 5 |
| mask and halve | `AND #$F0` `LSR` | 3 | 4 | `ALR #$F0` | 2 | 2 |
| A = 0 and carry = 0 | `LDA #0` `CLC` | 3 | 4 | `ANC #0` | 2 | 2 |
| A = X = 0 | `LDA #0` `TAX` | 3 | 4 | `LAX #0` | 2 | 2 |
| signed number divided by 4 | `CMP #$80` `ROR`, twice | 6 | 8 | `CMP #$80` `ARR #$FF` `ROR` | 5 | 6 |
| double in memory, and load it | `ASL` zp `LDA` zp | 4 | 8 | `LDA #0` `SLO` zp | 4 | 7 |
| rotate left, and mask with it | `ROL` zp `AND` zp | 4 | 8 | `RLA` zp | 2 | 5 |
| halve, and exclusive-or with it | `LSR` zp `EOR` zp | 4 | 8 | `SRE` zp | 2 | 5 |
| rotate right, and add it | `ROR` zp `ADC` zp | 4 | 8 | `RRA` zp | 2 | 5 |
| add 1, and subtract it | `INC` zp `SEC` `SBC` zp | 5 | 10 | `SEC` `ISC` zp | 3 | 7 |
| 16-bit number minus 1 | `LDA` `BNE` `DEC` `DEC` | 8 | 11 | `LDA #$FF` `DCP` `BNE` `DEC` | 8 | 10 |

## lookup — ordinary instructions, unusual use
| goal | plain | cycles | short | cycles |
|---|---|---:|---|---:|
| rotate 8 bits without the carry between | `ASL` `BCC` `ORA #1` | 5–6 | `CMP #$80` `ROL` | 4 |
| A = A + X | `STX` zp `CLC` `ADC` zp | 8 | `CLC` `ADC` table,X where byte n is n | 6 |
| keep X for later | `STX` zp, `LDX` zp | 6 | `TXS`, `TSX` | 4 |
| fill memory from `$01FF` down | `STA` abs | 4 per byte | `PHA` | 3 per byte |

## lookup — fewer bytes
| goal | plain | bytes | cycles | short | bytes | cycles |
|---|---|---:|---:|---|---:|---:|
| clear the raster flag, keep A | `LDA #1` `STA $D019` | 5 | 6 | `ASL $D019` | 3 | 6 |
| 0–15 to the characters 0–9 and A–F | `AND` `CMP` `BCC` `ADC` `ADC` | 10 | 9–10 | `AND` `SED` `CMP #10` `ADC #$30` `CLD` | 8 | 10 |
| jump when a flag is known | `JMP` | 3 | 3 | for example `BNE` | 2 | 3 |
| skip two bytes, keep all flags | `JMP` | 3 | 3 | `.byte $0C` | 1 | 4 |

## lookup — flags as memory
| flag | use |
|---|---|
| V | Holds a yes or no that stays: `BIT` sets it from bit 6, `CLV` clears it. `LDA`, `CMP`, `INX`, `ASL` and `EOR` do not touch it, but `ADC`, `SBC` and `ARR` do. |
| carry | Keeps its value through `LDA`, `STA`, `INX`, `DEX`, `AND`, `ORA`, `EOR`. You can decide early and branch late. |
| D | Turns `ADC` into a converter from 0–15 to characters. |

## examples
The program runs each pair with all 256 values. It compares A, X, Y, the carry and two bytes, and counts the cycles. The assembler checks the number of bytes. The program reaches `passed` only when all are right.

The whole program: [../examples/optimization/secret-opcodes.asm](../examples/optimization/secret-opcodes.asm)

The most important lines:

```kickass excerpt
.const v  = $f9                 // the value that is tried
.const zp = $fb                 // two bytes the routines may change
.const NOT_A = 1                // results that may differ
.const NOT_X = 2
.const NOT_C = 4
// ...
// ---- the pairs: A = Y = value, X = value + 1, carry clear, zp = value, zp+1 = value eor $5a
store1:                         // store the high half of A, keep A
    tax
    and #$f0
    sta zp
    txa
    rts
store2:
    ldx #$f0
    sax zp
    rts
step1:                          // X = X + 8
    txa
    clc
    adc #8
    tax
    rts
step2:
    txa
    sbx #$f8                    // minus -8
    rts
minus1:                         // 16-bit number minus 1
    lda zp
    bne !+
    dec zp+1
!:  dec zp
    rts
minus2:
    lda #$ff
    dcp zp                      // equal when the low byte went from 0 to $ff
    bne !+
    dec zp+1
!:  rts
half1:                          // mask and halve
    and #$f0
    lsr
    rts
half2:
    alr #$f0
    rts
```

## constraints
- These opcodes work on every NMOS 6510 and 8500, but not on a 65C02 or 65816: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).
- `LAX #` MUST only be used with 0. With other numbers, different machines can give different results.
- While the stack pointer holds something else, `JSR`, `RTS` and interrupts MUST NOT happen.
- **Decimal mode stays on in interrupts.** With `SED` active, 9 + 1 in the interrupt routine gave `$10`. Use `SEI` around that code, or put `CLD` first in the interrupt.
- Some pairs name only A or X as the result. They MAY leave another carry or register than the plain way. The names after each `Pair` in the program say which.
- `$0C` reads from the address made of the two skipped bytes.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy where `SBX` adds 7 instead of 8 fails the test, as it should.
- The interrupt in decimal mode was tested separately.

## links
- what each opcode does, and which are stable: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md)
- more tricks: [advanced.md](advanced.md)
- code that changes itself: [self-modifying-code.md](self-modifying-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Advanced optimizing](https://codebase64.net/doku.php?id=base:advanced_optimizing), by Bitbreaker — CC BY-NC-SA 4.0
- background: NESdev Wiki, [Programming with unofficial opcodes](https://www.nesdev.org/wiki/Programming_with_unofficial_opcodes) and [6502 assembly optimisations](https://www.nesdev.org/wiki/6502_assembly_optimisations)
