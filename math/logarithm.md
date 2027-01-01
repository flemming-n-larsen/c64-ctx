---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Rough products and ratios in at most 22 cycles, with two 256-byte logarithm tables."
keywords: [logarithm, log table, fast division, perspective]
---

# Fast rough multiplication and division
Two small tables of logarithms give a product or a ratio in at most 22 cycles. The answer is close but not exact; the limits are given below.

## facts
- When you work with logarithms, multiplication becomes addition, and division becomes subtraction.
- The table `logs` holds 32 × the base-2 logarithm, and the table `powers` goes the other way. The same two tables work for products and ratios.
- The result is not exact. For `A * X / 256` it is up to 9 too low or 5 too high. For `256 * A / X` it is up to 6 too low or 8 too high.
- Use it for perspective, scaling and volume, where speed matters more than the last bits. For comparison, an exact 8-bit product takes 38 to 42 cycles, and an exact 8-bit division takes 168 to 200.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `mullog` | about `A * X / 256` | A, X | A | 20 | 5–22 |
| `divlog` | about `256 * A / X` | A < X | A | 20 | 5–22 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

The fastest case is A = 0.

## examples
The whole program: [../examples/math/logarithm.asm](../examples/math/logarithm.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- For `divlog`, A MUST be less than X. X MUST NOT be 0.
- The two tables take 512 bytes and SHOULD start on a page.
- Both routines change X and Y.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `mullog` was run with all 65536 pairs, and `divlog` with all pairs where A is less than X. Each result is compared with the exact one, rounded down, and must be inside the limits above.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with another scale in `powers` fails the test, as it should.

## links
- exact products: [multiply.md](multiply.md)
- exact division: [divide.md](divide.md)
- direction with logarithms: [trig.md](trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
