---
type: reference
domain: cpu/6502
granularity: atomic
verified: source
summary: "The 105 undocumented NMOS opcodes: bytes, flags, and the documented code they equal."
keywords: [illegal opcodes, undocumented, LAX, SAX, NOP variants, unstable]
---

# Undocumented instructions
The CPU of the C64 has 105 opcodes that its documentation does not mention, also called illegal opcodes. Here you can look up what each one does, which documented code it equals, and which ones you should not rely on.

## facts
- The NMOS 6510 in the C64 has 105 undocumented opcodes.
- Most of them combine two documented instructions; see `## equivalents`.
- `JAM` stops the CPU until a reset.
- In the flag column, `*` = affected, `0`/`1` = forced, `-` = unaffected.
- Kick Assembler 5.25 accepts every mnemonic below except `JAM`. It also accepts `ALR`, `DCM`, `INS`, `ISB`, `AXS`, `AHX`, `TAS`, `ANE` and `LXA`, but not `HLT`, `KIL`, `ASO` or `LSE`.
- V in the column `operation` is a value that the instruction brings itself: for `SHA` the high byte of the address + 1, and for `XAA` a constant. See `## unstable-opcodes`.
- `ANC2` gives `$2B` and `SBC2` gives `$EB`.
- For `NOP` with an operand, Kick Assembler picks `$80`, `$04`, `$14`, `$0C` or `$1C`. Write the other variants with `.byte`.

## lookup
| mnemonic | opcodes | operation | flags `NV-BDIZC` | alt names |
|---|---|---|---|---|
| `ANC` | `$0B #$nn`, `$2B #$nn` | A ∧ M → A, N → C | `*-----**` |  |
| `ARR` | `$6B #$nn` | (A ∧ M) / 2 → A | `**----**` |  |
| `ASR` | `$4B #$nn` | (A ∧ M) / 2 → A | `0-----**` | Ormston, groepaz: ALR |
| `DCP` | `$C3 ($nn,X)`, `$C7 $nn`, `$CF $nnnn`, `$D3 ($nn),Y`, `$D7 $nn,X`, `$DB $nnnn,Y`, `$DF $nnnn,X` | M - 1 → M, A - M | `*-----**` | Ormston: DCM |
| `ISC` | `$E3 ($nn,X)`, `$E7 $nn`, `$EF $nnnn`, `$F3 ($nn),Y`, `$F7 $nn,X`, `$FB $nnnn,Y`, `$FF $nnnn,X` | M + 1 → M, A - M → A | `**----**` | Ormston: INS; VICE: ISB |
| `JAM` | `$02`, `$12`, `$22`, `$32`, `$42`, `$52`, `$62`, `$72`, `$92`, `$B2`, `$D2`, `$F2` | Stop execution | `none` | Ormston: HLT; Graham: KIL |
| `LAS` | `$BB $nnnn,Y` | M ∧ S → A, X, S | `*-----*-` |  |
| `LAX` | `$A3 ($nn,X)`, `$A7 $nn`, `$AB #$nn`, `$AF $nnnn`, `$B3 ($nn),Y`, `$B7 $nn,Y`, `$BF $nnnn,Y` | M → A, X | `*-----*-` |  |
| `NOP` | `$04 $nn`, `$0C $nnnn`, `$14 $nn,X`, `$1A`, `$1C $nnnn,X`, `$34 $nn,X`, `$3A`, `$3C $nnnn,X`, `$44 $nn`, `$54 $nn,X`, `$5A`, `$5C $nnnn,X`, `$64 $nn`, `$74 $nn,X`, `$7A`, `$7C $nnnn,X`, `$80 #$nn`, `$82 #$nn`, `$89 #$nn`, `$C2 #$nn`, `$D4 $nn,X`, `$DA`, `$DC $nnnn,X`, `$E2 #$nn`, `$F4 $nn,X`, `$FA`, `$FC $nnnn,X` |  | `none` |  |
| `RLA` | `$23 ($nn,X)`, `$27 $nn`, `$2F $nnnn`, `$33 ($nn),Y`, `$37 $nn,X`, `$3B $nnnn,Y`, `$3F $nnnn,X` | C ← /M7...M0/ ← C, A ∧ M → A | `*-----**` |  |
| `RRA` | `$63 ($nn,X)`, `$67 $nn`, `$6F $nnnn`, `$73 ($nn),Y`, `$77 $nn,X`, `$7B $nnnn,Y`, `$7F $nnnn,X` | C → /M7...M0/ → C, A + M + C → A | `**----**` |  |
| `SAX` | `$83 ($nn,X)`, `$87 $nn`, `$8F $nnnn`, `$97 $nn,Y` | A ∧ X → M | `none` |  |
| `SBC` | `$EB #$nn` | A - M - ~C → A | `**----**` |  |
| `SBX` | `$CB #$nn` | (A ∧ X) - M → X | `*-----**` | Graham: AXS |
| `SHA` | `$93 ($nn),Y`, `$9F $nnnn,Y` | A ∧ X ∧ V → M | `none` | Graham: AHX |
| `SHS` | `$9B $nnnn,Y` | A ∧ X → S, S ∧ (H + 1) → M | `none` | Graham, groepaz: TAS |
| `SHX` | `$9E $nnnn,Y` | X ∧ (H + 1) → M | `none` |  |
| `SHY` | `$9C $nnnn,X` | Y ∧ (H + 1) → M | `none` |  |
| `SLO` | `$03 ($nn,X)`, `$07 $nn`, `$0F $nnnn`, `$13 ($nn),Y`, `$17 $nn,X`, `$1B $nnnn,Y`, `$1F $nnnn,X` | M * 2 → M, A ∨ M → A | `*-----**` | Ormston: ASO |
| `SRE` | `$43 ($nn,X)`, `$47 $nn`, `$4F $nnnn`, `$53 ($nn),Y`, `$57 $nn,X`, `$5B $nnnn,Y`, `$5F $nnnn,X` | M / 2 → M, A ⊻ M → A | `*-----**` | Ormston: LSE |
| `XAA` | `$8B #$nn` | (A ∨ V) ∧ X ∧ M → A | `*-----*-` | VICE, groepaz: ANE |

## nop-variants
- The illegal `NOP` opcodes take up their bytes and do nothing that you can see.
- You can use them to switch off an instruction in a running program: write a `NOP` of the same size over it.

| opcode | mode | bytes | cycles |
|---:|---|---:|---:|
| `$1A` | implied | 1 | 2 |
| `$3A` | implied | 1 | 2 |
| `$5A` | implied | 1 | 2 |
| `$7A` | implied | 1 | 2 |
| `$DA` | implied | 1 | 2 |
| `$FA` | implied | 1 | 2 |
| `$80` | immediate | 2 | 2 |
| `$82` | immediate | 2 | 2 |
| `$89` | immediate | 2 | 2 |
| `$C2` | immediate | 2 | 2 |
| `$E2` | immediate | 2 | 2 |
| `$04` | zero page | 2 | 3 |
| `$44` | zero page | 2 | 3 |
| `$64` | zero page | 2 | 3 |
| `$14` | zero page,X | 2 | 4 |
| `$34` | zero page,X | 2 | 4 |
| `$54` | zero page,X | 2 | 4 |
| `$74` | zero page,X | 2 | 4 |
| `$D4` | zero page,X | 2 | 4 |
| `$F4` | zero page,X | 2 | 4 |
| `$0C` | absolute | 3 | 4 |
| `$1C` | absolute,X | 3 | 4+ |
| `$3C` | absolute,X | 3 | 4+ |
| `$5C` | absolute,X | 3 | 4+ |
| `$7C` | absolute,X | 3 | 4+ |
| `$DC` | absolute,X | 3 | 4+ |
| `$FC` | absolute,X | 3 | 4+ |

## equivalents
Each undocumented opcode in this table leaves the registers, flags and memory in the same state as the documented code beside it (binary mode).

| opcode | same as |
|---|---|
| `LAX M` (not `$AB`) | `LDA M`, `TAX` |
| `SAX M` | stores A AND X; no flags change |
| `SLO M` | `ASL M`, `ORA M` |
| `RLA M` | `ROL M`, `AND M` |
| `SRE M` | `LSR M`, `EOR M` |
| `RRA M` | `ROR M`, `ADC M` |
| `DCP M` | `DEC M`, `CMP M` |
| `ISC M` | `INC M`, `SBC M` |
| `ANC #n` | `AND #n`, then bit 7 of A goes to C |
| `ASR #n` | `AND #n`, `LSR A` |
| `ARR #n` | `AND #n`, `ROR A`, except that C = bit 6 and V = bit 6 XOR bit 5 of the result |
| `SBX #n` | X = (A AND X) − n; sets N, Z, C like `CMP`, ignores C |
| `SBC #n` (`$EB`) | the documented `SBC #n` |

## unstable-opcodes
| opcode | result in VICE 3.11 |
|---|---|
| `XAA #n` (`$8B`) | A = (A OR `$EE`) AND X AND n |
| `LAX #n` (`$AB`) | A = X = (A OR `$EE`) AND n |
| `SHA`, `SHX`, `SHY` | store the register value AND (high byte of the address + 1); when the index crosses a page, the byte does not end up at the expected address |

- c64ref says that the result of `XAA` depends on the individual processor. The constant `$EE` is the one VICE uses.
- You SHOULD NOT use `XAA`, `LAX #`, `SHA`, `SHX`, `SHY` and `SHS` in code that must run on every C64.

## examples
```kickass
* = $1000
    lax table,y         // A = X = table[y]; 3 bytes, where LDA table,y + TAX takes 4
    sax $fb             // $fb = A AND X; flags unchanged
    dcp counter         // counter = counter - 1, then compare A with it
    bne differs         // taken when A differs from the new value
    inc $d020
differs:
    rts
table:   .fill 256, i
counter: .byte 0
```

## constraints
- Agents that use these opcodes MUST say that they are undocumented.
- `JAM` MUST NOT be in code that should return.

## verification
- `scripts/test-sources.ps1` compares with mist64/c64ref at commit `d9e288a9`: all 105 undocumented opcodes with mnemonic and mode, the operation and flags per mnemonic, and bytes and cycles in `## nop-variants`.
- The same script compares the `alt names` column with that file.
- 91 of the 105 opcodes were executed in VICE 3.11 x64sc with six sets of input each, screen off. Registers, flags, memory and cycles equalled a separate model of `## equivalents`, with and without a crossed page.
- `XAA`, `LAX #`, `SHA`, `SHX` and `SHY` have no model there. `## unstable-opcodes` states what VICE did.
- The 12 `JAM` opcodes, `LAS` and `SHS` were not executed. Decimal mode was not run.
- Kick Assembler's names were tested by assembling each one.

## links
- is it a 6510? [../detect-cpu.md](../detect-cpu.md)
- creative uses, with cycles saved: [../../optimization/secret-opcodes.md](../../optimization/secret-opcodes.md)

- instruction set: [instruction-set.md](instruction-set.md)
- addressing modes: [addressing-modes.md](addressing-modes.md)
- CPU index: [README.md](README.md)

## sources

- opcode bytes and operations: mist64/c64ref src/6502/cpu_6502.txt (VICE mnemonic convention)
- c64ref: [6502/cpu_6502.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/6502/cpu_6502.txt)
