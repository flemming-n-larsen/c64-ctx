---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Multiply 8- and 16-bit numbers: 38-42 cycles with tables, 128-160 without."
keywords: [multiplication, square table, shift and add, signed multiply]
---

## facts
- The 6502 has no multiplication. Short code shifts and adds. Fast code looks up squares.
- The table method uses `x * y = (x + y)² / 4 - (x - y)² / 4`. The index register makes the addition `x + y`.
- To multiply many numbers by the same number, call `mul8table` once and then `mul8same`: 20 to 24 cycles each. A rotation of points needs just that.
- A signed product is the unsigned one, with X taken from the high byte if A is negative, and A if X is negative.
- For a fixed number, use shifts and additions: 10 = 8 + 2.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `mul8` | 8 × 8 = 16 bits, no tables | `num1`, `num2` | A = high, `num1` = low | 18 | 128–160 |
| `mul8table` | 8 × 8 = 16 bits | A, X | A = high, Y = low | 29 | 38–42 |
| `mul8same` | the last A of `mul8table` × X | X | A = high, Y = low | — | 20–24 |
| `mul8signed` | signed 8 × 8 = 16 bits | A, X | A = high, Y = low | 21 | 64–77 |
| `mul10` | A × 10 | A = 0 to 25 | A | 8 | 12 |
| `mul16` | 16 × 16 = 32 bits | `x16`, `y16` | `res`, four bytes | 56 | 298–322 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The 29 bytes of `mul8table` include `mul8same`.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=90000000

.const num1 = $fb
.const num2 = $fc
.const num3 = $fd
.const x16 = $f3                // 16 bits, low byte first
.const y16 = $f5
.const res = $f7                // 32 bits, low byte first

* = $0810
// num1 * num2: high byte in A, low byte in num1. No tables.
mul8: {
    lda #0
    ldx #8
    lsr num1
next:
    bcc !+
    clc
    adc num2
!:  ror
    ror num1
    dex
    bne next
    rts
}
mul8_end:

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

// Signed A * signed X: high byte in A, low byte in Y. X is kept.
mul8signed: {
    sta num1
    jsr mul8table
    cpx #$80
    bcc !+
    sbc num1                    // X was negative: carry is set here
!:  bit num1
    bpl !+
    stx num2
    sec
    sbc num2
!:  rts
}
mul8signed_end:

// A * 10 for A = 0-25
mul10: {
    asl
    sta num3
    asl
    asl
    adc num3
    rts
}
mul10_end:

// x16 * y16: 32 bits in res
mul16: {
    lda x16
    ldx y16
    jsr mul8table
    sty res
    sta res+1
    lda x16+1
    ldx y16+1
    jsr mul8table
    sty res+2
    sta res+3
    lda x16+1
    ldx y16
    jsr middle
    lda x16
    ldx y16+1
middle:
    jsr mul8table
    sta high
    tya
    clc
    adc res+1
    sta res+1
    lda res+2
    adc high: #0
    sta res+2
    bcc !+
    inc res+3
!:  rts
}
mul16_end:

// 2048 bytes of tables. Each table must start at the beginning of a page.
.align $100
squares_low:   .fill 512, <floor(i*i/4)
squares_high:  .fill 512, >floor(i*i/4)
squares2_low:  .fill 512, <floor((i-255)*(i-255)/4)
squares2_high: .fill 512, >floor((i-255)*(i-255)/4)

// ---- test: all 65536 pairs in each routine ----
.const f1 = $02
.const f2 = $03
.const sum = $04
.const slow = $06
.errorif mul8_end - mul8 != 18, "size"
.errorif mul8table_end - mul8table != 29, "size"
.errorif mul8signed_end - mul8signed != 21, "size"
.errorif mul16_end - mul16 != 56, "size"
.errorif mul10_end - mul10 != 8, "size"

start:
    TestInit()
    lda #0
    sta f1
    sta f2
    sta sum
    sta sum+1
all8:
    lda f1
    sta num1
    lda f2
    sta num2
    Timed(mul8)
    cmp sum+1
    Equal()
    lda num1
    cmp sum
    Equal()
    jsr add
    bne all8
    Cycles(128, 160)

alltable:
    lda f1
    ldx f2
    Timed(mul8table)
    cmp sum+1
    Equal()
    cpy sum
    Equal()
    jsr add
    bne alltable
    Cycles(38, 42)
    jmp signed

signed:
    inc signedtest
signednext:
    lda f1
    ldx f2
    Timed(mul8signed)
    cmp sum+1
    Equal()
    cpy sum
    Equal()
    jsr add
    lda f1
    cmp #$80                    // from 127 to -128: 256 * f2 less
    bne !+
    lda sum+1
    sec
    sbc f2
    sta sum+1
!:  lda f1
    ora f2
    bne signednext
    Cycles(64, 77)

    ldx #0
    ldy #0
ten:
    txa
    Timed(mul10)
    sty sum
    cmp sum
    Equal()
    tya
    clc
    adc #10
    tay
    inx
    cpx #26
    bne ten
    Cycles(12, 12)
    ldx #0                      // mul8same after one mul8table
    lda #201
    jsr mul8table
!:  Timed(mul8same)
    inx
    bne !-
    Cycles(20, 24)
    lda #0
    sta f1
    sta f2
big:                            // 16384 random pairs against shifts and adds
    ldx #3
!:  jsr test_random
    sta x16,x                   // x16 and y16
    dex
    bpl !-
    lda x16
    sta slow
    lda x16+1
    sta slow+1
    lda #0
    sta slow+2
    sta slow+3
    ldx #16
    lsr slow+1
    ror slow
shift:
    bcc !+
    clc
    lda slow+2
    adc y16
    sta slow+2
    lda slow+3
    adc y16+1
    sta slow+3
!:  ror slow+3
    ror slow+2
    ror slow+1
    ror slow
    dex
    bne shift
    Timed(mul16)
    ldx #3
!:  lda slow,x
    cmp res,x
    Equal()
    dex
    bpl !-
    inc f1
    bne big
    inc f2
    lda f2
    cmp #64
    bne big
    Cycles(298, 322)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

// next pair, and the right answer by adding
add:
    lda sum
    clc
    adc f2
    sta sum
    bcc !+
    inc sum+1
!:  bit f2                      // negative f2 in the signed test
    bpl !+
    lda signedtest
    beq !+
    dec sum+1
!:  inc f1
    bne !+
    lda #0
    sta sum
    sta sum+1
    inc f2
!:  lda f1
    ora f2
    rts
signedtest: .byte 0

#import "measure.asm"
```

## constraints
- The tables take 2048 bytes, and each of the four MUST start on a page.
- `mul8table` changes its own code, so it MUST be in RAM, and an interrupt MUST NOT use the same copy.
- Decimal mode MUST be off.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The 8-bit routines: all 65536 pairs. `mul10`: 0 to 25. `mul16`: 16384 random pairs against shifts and adds.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with one table moved by one.

## links
- make the tables when the program starts: [make-tables.md](make-tables.md)
- whole powers: [power.md](power.md)
- squares instead of multiplication: [../effects/fractals.md](../effects/fractals.md)
- divide: [divide.md](divide.md)
- numbers with a fraction: [fixed-point.md](fixed-point.md)
- rough products in fewer cycles: [logarithm.md](logarithm.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Seriously fast multiplication](https://codebase64.net/doku.php?id=base:seriously_fast_multiplication) — CC BY-NC-SA 4.0. The code is this repository's own.
