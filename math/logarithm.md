---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Rough products and ratios in at most 22 cycles, with two 256-byte logarithm tables."
keywords: [logarithm, log table, fast division, perspective]
---

## facts
- With logarithms, multiplication becomes addition, and division becomes subtraction.
- `logs` holds 32 × the base-2 logarithm, and `powers` goes back. The same two tables work for products and ratios.
- The result is not exact: up to 9 under or 5 over for `A * X / 256`, and up to 6 under or 8 over for `256 * A / X`.
- It fits perspective, scaling and volume, where speed matters more than the last bits. An exact 8-bit product takes 38 to 42 cycles; an exact 8-bit division takes 168 to 200.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `mullog` | about `A * X / 256` | A, X | A | 20 | 5–22 |
| `divlog` | about `256 * A / X` | A < X | A | 20 | 5–22 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The fewest cycles are for A = 0.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=30000000

* = $0810
// About A * X / 256, in A. Uses X.
mullog: {
    tay
    beq !+
    lda logs,x
    clc
    adc logs,y                  // no carry: the product is under 256, or X is 0
    bcc none
    tax
    lda powers,x
!:  rts
none:
    lda #0
    rts
}
mullog_end:

// About 256 * A / X, in A, for A < X. Uses X and Y.
divlog: {
    tay
    beq !+
    lda logs,y
    sec
    sbc logs,x
    bcs most                    // same logarithm: nearly 256
    tax
    lda powers,x
!:  rts
most:
    lda #255
    rts
}
divlog_end:

.align $100
logs:   .fill 256, i == 0 ? 0 : min(255, round(32 * log(i) / log(2)))
powers: .fill 256, round(pow(2, i / 32))

// ---- test ----
.const n = $02
.const m = $03
.const sum = $04
.const num = $06
.const rem = $08
.errorif mullog_end - mullog != 20, "size"
.errorif divlog_end - divlog != 20, "size"

start:
    TestInit()
    lda #0
    sta n
    sta m
    sta sum
    sta sum+1
all:                            // all pairs: 9 under to 5 over A * X / 256
    lda n
    ldx m
    Timed(mullog)
    sec
    sbc sum+1
    clc
    adc #9
    cmp #9+5+1
    Less()
    lda sum
    clc
    adc m
    sta sum
    bcc !+
    inc sum+1
!:  inc n
    bne all
    lda #0
    sta sum
    sta sum+1
    inc m
    bne all
    Cycles(5, 22)

    lda #1                      // all pairs n < m: 6 under to 8 over 256 * n / m
    sta m
ratio:
    lda #0
    sta n
    sta num                     // 256 * n / m by adding 256 for every n
    sta rem
    sta rem+1
one:
    lda n
    ldx m
    Timed(divlog)
    sec
    sbc num
    clc
    adc #6
    cmp #6+8+1
    Less()
    inc rem+1
away:
    lda rem
    cmp m
    lda rem+1
    sbc #0
    bcc ready
    lda rem
    sbc m
    sta rem
    bcs !+
    dec rem+1
!:  inc num
    jmp away
ready:
    inc n
    lda n
    cmp m
    bne one
    inc m
    bne ratio
    Cycles(5, 22)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- `divlog` MUST have A less than X. X MUST NOT be 0.
- The two tables take 512 bytes and SHOULD start on a page.
- Both routines change X and Y.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `mullog`: all 65536 pairs. `divlog`: all pairs with A less than X. Each result is compared with the exact one, rounded down, and must be inside the limits above.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with another scale in `powers`.

## links
- exact products: [multiply.md](multiply.md)
- exact division: [divide.md](divide.md)
- direction with logarithms: [trig.md](trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
