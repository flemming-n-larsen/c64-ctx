---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Use BASIC's floating-point routines from assembly: addresses, format and cycles."
keywords: [floating point, FAC, ARG, BASIC ROM math, power]
---

# Use BASIC's floating-point math
The BASIC ROM holds routines for numbers with a fraction, powers, sine, logarithm and more. This page lists their addresses and how to call them from assembly.

## facts
- The BASIC ROM can add, multiply, divide and raise to a power, and has sine, logarithm and square root. Machine code can call it.
- A floating-point number takes five bytes: one for the exponent and four for the mantissa, which holds the digits. It is not the IEEE 754 format.
- The routines are slow. A product takes about 1100 cycles, and a sine or a power takes more than a whole PAL frame of 19656. Use them to make tables, not while an effect runs.
- `FSUB` and `FDIV` take the number in memory first: `FDIV` gives memory / FAC.
- To raise a number to a power:
  1. Put the base in FAC and call `MOVAF`.
  2. Load the exponent into FAC.
  3. Load A from `$61` and call `FPWRT`.

## lookup
The routines work on two registers in zero page: `FAC` at `$61`, and `ARG` at `$69`. "Number at A/Y" means the address of five bytes, with the low byte in A and the high byte in Y.

| name | address | result | example | cycles |
|---|---:|---|---|---:|
| `MOVFM` | `$BBA2` | FAC = number at A/Y | — | — |
| `MOVMF` | `$BBD4` | FAC to memory at X/Y, low byte in X | -2.5 | 94 |
| `SNGFLT` | `$B3A2` | FAC = Y, 0 to 255 | 3 | 302 |
| `GIVAYF` | `$B391` | FAC = signed 16 bits, A = high, Y = low | -300 | 376 |
| `GETADR` | `$B7F7` | FAC as 0 to 65535 in `$14`, `$15` | 60000 | 178 |
| `FADD` | `$B867` | number at A/Y + FAC | 2 + 3 | 196 |
| `FSUB` | `$B850` | number at A/Y - FAC | 2 - 3 | 262 |
| `FMULT` | `$BA28` | number at A/Y × FAC | 2.5 × 3 | 1116 |
| `FDIV` | `$BB0F` | number at A/Y / FAC | 2 / 3 | 2464 |
| `MOVAF` | `$BC0C` | ARG = FAC | — | — |
| `FPWRT` | `$BF7B` | ARG to the power of FAC, A = `$61` | 2 ^ 10 | 28406 |
| `NEGOP` | `$BFB4` | -FAC | 2.5 | 13 |
| `ABS` | `$BC58` | FAC without sign | -2.5 | 5 |
| `INT` | `$BCCC` | FAC rounded down | -2.5 | 1032 |
| `SQR` | `$BF71` | square root | 2 | 43752 |
| `LOG` | `$B9EA` | natural logarithm | 10 | 20290 |
| `EXP` | `$BFED` | e to the power of FAC | 1 | 22882 |
| `COS` | `$E264` | cosine, radians | 1 | 24626 |
| `SIN` | `$E26B` | sine, radians | 1 | 24376 |
| `TAN` | `$E2B4` | tangent, radians | 1 | 47667 |
| `ATN` | `$E30E` | angle from tangent, radians | 1 | 36806 |
| `FOUT` | `$BDDD` | FAC as text at `$0100`, ends with 0 | — | — |

The cycles are for that example only; other numbers take more or less.

The number -2.5 is -0.625 × 2²:

| | exponent + 128 | mantissa | sign |
|---|---|---|---|
| in memory | `$82` | `$A0 $00 $00 $00` | bit 7 of the first mantissa byte: 1 = negative |
| in FAC, `$61` to `$66` | `$82` | `$A0 $00 $00 $00` | bit 7 of `$66`; the first mantissa byte always has bit 7 set |

## examples
The whole program: [../examples/math/float.asm](../examples/math/float.asm)

The most important lines:

```kickass excerpt
.const MOVFM  = $bba2           // number at A/Y (low/high byte) to FAC
.const MOVMF  = $bbd4           // FAC to X/Y (low/high byte)
.const FADD   = $b867           // number at A/Y + FAC
.const FSUB   = $b850           // number at A/Y - FAC
.const FMULT  = $ba28           // number at A/Y * FAC
.const FDIV   = $bb0f           // number at A/Y / FAC
.const FPWRT  = $bf7b           // ARG ^ FAC
.const MOVAF  = $bc0c           // FAC, rounded, to ARG
.const NEGOP  = $bfb4           // -FAC
.const ABS    = $bc58
.const INT    = $bccc           // rounded down
.const SQR    = $bf71
.const LOG    = $b9ea           // natural logarithm
.const EXP    = $bfed           // e ^ FAC
.const COS    = $e264           // angles in radians
.const SIN    = $e26b
.const TAN    = $e2b4
.const ATN    = $e30e
.const GIVAYF = $b391           // signed 16-bit number, A = high byte, Y = low byte, to FAC
.const SNGFLT = $b3a2           // Y = 0-255 to FAC
.const GETADR = $b7f7           // FAC, 0-65535, to $14/$15 (also Y = low, A = high)
.const FOUT   = $bddd           // FAC to text at $0100, ends with a zero byte
// ...
// The five bytes of a number in memory
.macro Float(number) {
    .var exponent = number == 0 ? 0 : floor(log(abs(number)) / log(2) + 0.0000000001) + 1
    .var mantissa = number == 0 ? 0 : round(abs(number) / pow(2, exponent) * pow(2, 32))
    .byte number == 0 ? 0 : exponent + 128
    .byte floor(mantissa / pow(2, 24)) - (number > 0 ? 128 : 0)
    .byte mod(floor(mantissa / pow(2, 16)), 256)
    .byte mod(floor(mantissa / 256), 256)
    .byte mod(mantissa, 256)
}
.macro Load(address) {
    lda #<address
    ldy #>address
    jsr MOVFM
}
```

## constraints
- BASIC and KERNAL ROM MUST be visible: `$01` = `$37`, as after power on. `COS`, `SIN`, `TAN` and `ATN` are in the KERNAL ROM, but they use the BASIC ROM too.
- The routines use the BASIC area of zero page. The program MUST NOT keep its own data there.
- An error, such as division by zero, jumps to BASIC's error message and does not return.
- `GIVAYF` takes -32768 to 32767. `GETADR` takes 0 to 65535.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Every row with an example was tested. The result is turned into text by `FOUT` and compared with the nine digits that BASIC prints, or compared as bytes. `MOVFM`, `MOVAF` and `FOUT` are used by the others.
- Names and addresses were compared with the commented ROM listing below.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with `EXP` one byte too high fails the test, as it should.

## links
- whole powers, much faster: [power.md](power.md)
- fast fractions: [fixed-point.md](fixed-point.md)
- fast sine: [trig.md](trig.md)
- fast logarithms: [logarithm.md](logarithm.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- names: c64ref, [BASIC ROM with the original Microsoft comments](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_ms.txt)
