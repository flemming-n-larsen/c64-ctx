---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Whole powers: x^n with 16 bits and a check for too large, and the low 16 bits by squaring."
keywords: [power, exponent, x^n, squaring, exponentiation]
---

## facts
- A power is a row of multiplications. With 16 bits in the result there are never many: 2^15 is the largest power of 2 that fits, and 10^4 the largest of 10.
- So `power` simply multiplies n times. The base is the same each time, and then the table multiplication needs only 20–24 cycles for 8 × 8 bits.
- **Squaring** needs fewer steps: x^13 = x^8 × x^4 × x^1. Each step squares, and multiplies where the exponent has a 1 bit. It pays for large exponents, which fit only when the upper bits are thrown away.
- For 2^n, shift or look up. For x² use the squares in [multiply.md](multiply.md). For powers with a fraction, use `FPWRT` in BASIC ROM: [float.md](float.md), about 28,000 cycles.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `power` | A to the power of X, 16 bits | A = base, X = exponent | `res`. Carry set = larger than 65535 | 50 | 78–1760 |
| `power_low` | the same modulo 65536, by squaring | A = base, X = exponent 0–255 | `res` | 86 | 33–3350 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

Both use `mul8table` and `mul8same` from [multiply.md](multiply.md), and its 2048 bytes of tables. `power` takes 78 cycles and about 105 for each step.

| base | largest exponent that fits in 16 bits |
|---:|---:|
| 2 | 15 |
| 3 | 10 |
| 4 | 7 |
| 5, 6 | 6 |
| 7, 8, 9 | 5 |
| 10–15 | 4 |
| 16–40 | 3 |
| 41–255 | 2 |

## examples
The whole program: [../examples/math/power.asm](../examples/math/power.asm)

The most important lines:

```kickass excerpt
.const res = $f7                // 16 bits, low byte first
.const sq = $f9                 // 16 bits
.const count = $fb
.const temp = $fc
// ...
// A to the power of X, by squaring: only the low 16 bits, in res. Any X from 0 to 255.
power_low: {
    sta sq
    stx count
    ldx #1
    stx res
    dex
    stx sq+1
    stx res+1
next:
    lsr count                   // this bit of the exponent
    bcc !+
    ldx #res
    jsr times                   // res = res * sq
!:  lda count
    beq done
    ldx #sq
    jsr times                   // sq = sq * sq
    jmp next
done:
    rts
}
// 16 bits at X in page zero times sq, low 16 bits back to X
times: {
    stx to
    lda $01,x
    sta high
    lda $00,x
    ldx sq
    jsr mul8table
    sty low
    sta temp
    ldx sq+1
    jsr mul8same
    tya
    clc
    adc temp
    sta temp
    lda high: #0
    ldx sq
    jsr mul8table
    tya
    clc
    adc temp
    ldx to: #0
    sta $01,x
    lda low: #0
    sta $00,x
    rts
}
power_low_end:
```

## constraints
- x^0 is 1, also for base 0.
- `power` is slow for base 0 and 1 with a large exponent, because the result never gets too large.
- When carry is set, `res` holds nothing useful.
- `res`, `sq`, `count` and `temp` MUST be in page zero.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `power` and `power_low`: every base 0–255 with every exponent 0–16. `power_low` also with base 3, 10 and 251 and every exponent 0–255. The results are compared with powers that the assembler calculated.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that squares the wrong number.

## links
- multiplication: [multiply.md](multiply.md)
- powers with a fraction, and roots: [float.md](float.md), [sqrt.md](sqrt.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
- idea: codebase64.net, [Exponentiation](https://codebase64.net/doku.php?id=base:exponentiation) — CC BY-NC-SA 4.0
