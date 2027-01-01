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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=15000000

.const res = $f7                // 16 bits, low byte first
.const sq = $f9                 // 16 bits
.const count = $fb
.const temp = $fc

* = $0810
// A to the power of X: 16 bits in res. Carry set = the result is larger than 65535.
power: {
    stx count
    ldx #1
    stx res
    dex
    stx res+1
    jsr mul8table               // from now on mul8same multiplies by the base
next:
    dec count
    lda count
    cmp #$ff
    beq fits
    ldx res+1
    jsr mul8same
    cmp #1                      // carry set = more than 16 bits
    bcs large
    sty temp
    ldx res
    jsr mul8same
    sty res
    clc
    adc temp
    bcs large
    sta res+1
    jmp next
fits:
    clc
large:
    rts
}
power_end:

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

// ---- multiplication with tables, from multiply.md ----
// A * X: high byte in A, low byte in Y. X is kept.
mul8table: {
    sta mul8same.f1+1           // x*y = f(x+y) - g(x-y), both n*n/4
    sta mul8same.f2+1
    eor #$ff
    sta mul8same.g1+1
    sta mul8same.g2+1
}
// The same with a new X, and A as in the call of mul8table before.
mul8same: {
    sec
f1: lda squares_low,x
g1: sbc squares2_low,x
    tay
f2: lda squares_high,x
g2: sbc squares2_high,x
    rts
}
mul8table_end:

// 2048 bytes of tables. Each table must start at the beginning of a page.
.align $100
squares_low:   .fill 512, <floor(i*i/4)
squares_high:  .fill 512, >floor(i*i/4)
squares2_low:  .fill 512, <floor((i-255)*(i-255)/4)
squares2_high: .fill 512, >floor((i-255)*(i-255)/4)

// ---- test: every base 0 to 255 with exponent 0 to 16, and base 3, 10 and 251 with 0 to 255 ----
.errorif power_end - power != 50, "size"
.errorif power_low_end - power_low != 86, "size"
.const base = $02
.const want = $04
start:
    TestInit()
    lda #0
    sta base
.for (var n = 0; n <= 16; n++) {
loop:
    lda base
    ldx #n
    Timed(power)
    ldx base
    lda over + n*256,x
    bcs !+
    bne bad                     // should have been too large
    lda res
    cmp low + n*256,x
    bne bad
    lda res+1
    cmp high + n*256,x
    bne bad
    beq good
!:  bne good
bad:
    Fail()
good:
    inc base
    bne loop
}
    Cycles(78, 1760)
.for (var n = 0; n <= 16; n++) {
loop:
    lda base
    ldx #n
    jsr power_low
    ldx base
    lda res
    cmp low + n*256,x
    bne bad
    lda res+1
    cmp high + n*256,x
    beq good
bad:
    Fail()
good:
    inc base
    bne loop
}
.for (var b = 0; b < 3; b++) {
loop:
    lda #List().add(3, 10, 251).get(b)
    ldx base
    Timed(power_low)
    ldx base
    lda res
    cmp long_low + b*256,x
    bne bad
    lda res+1
    cmp long_high + b*256,x
    beq good
bad:
    Fail()
good:
    inc base
    bne loop
}
    Cycles(33, 3350)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
#import "measure.asm"

.function Low(b, n) {           // b to the power of n, modulo 65536
    .var r = 1
    .for (var i = 0; i < n; i++) .eval r = mod(r*b, 65536)
    .return r
}
.function Large(b, n) {
    .var r = 1
    .for (var i = 0; i < n; i++) .if (r < 65536) .eval r = r*b
    .return r > 65535 ? 1 : 0
}
.align $100
low:  .for (var n = 0; n <= 16; n++) .fill 256, <Low(i, n)
high: .for (var n = 0; n <= 16; n++) .fill 256, >Low(i, n)
over: .for (var n = 0; n <= 16; n++) .fill 256, Large(i, n)
.var longs = List()
.for (var b = 0; b < 3; b++) {
    .var r = 1
    .for (var i = 0; i < 256; i++) {
        .eval longs.add(r)
        .eval r = mod(r*List().add(3, 10, 251).get(b), 65536)
    }
}
long_low:  .fill 768, <longs.get(i)
long_high: .fill 768, >longs.get(i)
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.- idea: codebase64.net, [Exponentiation](https://codebase64.net/doku.php?id=base:base:exponentiation) — CC BY-NC-SA 4.0
