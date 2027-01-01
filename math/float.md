---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Use BASIC's floating-point routines from assembly: addresses, format and cycles."
keywords: [floating point, FAC, ARG, BASIC ROM math, power]
---

## facts
- The BASIC ROM can add, multiply, divide and raise to a power, and has sine, logarithm and square root. Machine code can call it.
- A number takes five bytes: one for the exponent, four for the mantissa. It is not the IEEE 754 format.
- It is slow: a product takes about 1100 cycles, and a sine or a power more than a whole PAL frame of 19656. Use it to make tables, not while an effect runs.
- `FSUB` and `FDIV` take the number in memory first: `FDIV` gives memory / FAC.
- For a power, put the base in FAC, call `MOVAF`, load the exponent, load A from `$61`, and call `FPWRT`.

## lookup
Two registers: `FAC` at `$61`, and `ARG` at `$69`. "Number at A/Y" is the address of five bytes, low byte in A, high byte in Y.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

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

* = $0810
start:
    TestInit()
// 3 * 2.5 with whole numbers in and text out
    ldy #3
    Timed(SNGFLT)
    Cycles(302, 302)
    lda #<two5
    ldy #>two5
    Timed(FMULT)
    Cycles(1116, 1116)
    Text(" 7.5")
    Load(sixty)                 // 60000 as a 16-bit number
    Timed(GETADR)
    Cycles(178, 178)
    lda $14
    cmp #<60000
    Equal()
    lda $15
    cmp #>60000
    Equal()
    lda #>-300
    ldy #<-300
    Timed(GIVAYF)
    Cycles(376, 376)
    Text("-300")

    Load(three)
    With(FADD, two, 196)
    Text(" 5")
    Load(three)
    With(FSUB, two, 262)
    Text("-1")
    Load(three)
    With(FDIV, two, 2464)
    Text(" .666666667")
    Load(two)                   // 2 ^ 10
    jsr MOVAF
    Load(ten)
    lda $61                     // FPWRT needs the exponent of FAC in A
    Timed(FPWRT)
    Cycles(28406, 28406)
    Text(" 1024")
    Function(NEGOP, two5, "-2.5", 13)
    Function(ABS, minus, " 2.5", 5)
    Function(INT, minus, "-3", 1032)
    Function(SQR, two, " 1.41421356", 43752)
    Function(LOG, ten, " 2.30258509", 20290)
    Function(EXP, one, " 2.71828183", 22882)
    Function(COS, one, " .540302306", 24626)
    Function(SIN, one, " .841470985", 24376)
    Function(TAN, one, " 1.55740772", 47667)
    Function(ATN, one, " .785398163", 36806)

    Load(minus)                 // the bytes of FAC, and of a number in memory
    ldx #5
!:  lda $61,x
    cmp facminus,x
    Equal()
    dex
    bpl !-
    ldx #<copy
    ldy #>copy
    Timed(MOVMF)
    Cycles(94, 94)
    ldx #4
!:  lda copy,x
    cmp minus,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

one:   Float(1)
two:   Float(2)
two5:  Float(2.5)
three: Float(3)
ten:   Float(10)
sixty: Float(60000)
minus: Float(-2.5)
facminus: .byte $82, $a0, $00, $00, $00, $a0     // the last byte: only bit 7, the sign, counts
copy:  .fill 5, 0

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

// ---- test ----
.macro With(routine, address, c) {
    lda #<address
    ldy #>address
    Timed(routine)
    Cycles(c, c)
}
.macro Function(routine, address, text, c) {
    Load(address)
    Timed(routine)
    Cycles(c, c)
    Text(text)
}
.macro Text(text) {
    jsr FOUT
    ldx #0
next:
    lda want,x
    cmp $0100,x
    Equal()
    inx
    cpx #text.size() + 1
    bne next
    beq end
want:
    .encoding "petscii_upper"
    .text text
    .byte 0
end:
}

#import "measure.asm"
```

## constraints
- BASIC and KERNAL ROM MUST be visible: `$01` = `$37`, as after power on. `COS`, `SIN`, `TAN` and `ATN` are in the KERNAL ROM and use BASIC ROM too.
- The routines use zero page in the BASIC area. The program MUST NOT keep its own data there.
- An error, such as division by zero, jumps to BASIC's error message and does not return.
- `GIVAYF` takes -32768 to 32767. `GETADR` takes 0 to 65535.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Every row with an example: the result is made to text by `FOUT` and compared with the nine digits that BASIC prints, or compared as bytes. `MOVFM`, `MOVAF` and `FOUT` are used by the others.
- Names and addresses were compared with the commented ROM listing below.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with `EXP` one byte too high.

## links
- whole powers, much faster: [power.md](power.md)
- fast fractions: [fixed-point.md](fixed-point.md)
- fast sine: [trig.md](trig.md)
- fast logarithms: [logarithm.md](logarithm.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- names: c64ref, [BASIC ROM with the original Microsoft comments](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_ms.txt)
