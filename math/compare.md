---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Compare 8- and 16-bit numbers, signed or unsigned, and which branch to use."
keywords: [signed comparison, 16-bit compare, range check, branch]
---

# Compare numbers
How to find out which of two numbers is larger, for 8 and 16 bits, with and without a sign. For each routine the table says which branch instruction to use afterwards.

## facts
- For unsigned numbers, use `CMP`. `BCC` then jumps when A is less, `BCS` when A is equal or more, and `BEQ` when they are equal.
- For signed numbers you also need the overflow flag, and `CMP` does not change it. Use `SEC` and `SBC` instead. When overflow is set, bit 7 of the result is the wrong way round. Correct it with `EOR #$80`, and use `BVC` to jump over that when overflow is clear.
- For 16 bits, use `CMP` on the low bytes and then `SBC` on the high bytes. Afterwards only carry is right, not the zero flag.
- To check both ends of a range, one subtraction and one `CMP` are enough.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `inrange` | `LOW <= A <= HIGH` | A | `BCC` = inside | 6 | 6 |
| `less8signed` | signed `A < m8` | A, `m8` | `BMI` = less, `BPL` = not | 8 | 8–9 |
| `less16` | `a16 < b16` | `a16`, `b16` | `BCC` = less, `BCS` = not | 9 | 12 |
| `less16signed` | signed `a16 < b16` | `a16`, `b16` | `BMI` = less, `BPL` = not | 13 | 15–16 |
| `equal16` | `a16 = b16` | `a16`, `b16` | `BEQ` = equal, `BNE` = not | 11 | 9–14 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

## examples
The whole program: [../examples/math/compare.asm](../examples/math/compare.asm)

The most important lines:

```kickass excerpt
// A in LOW-HIGH: carry clear. Else carry set. A is changed.
inrange: {
    sec
    sbc #LOW
    cmp #HIGH-LOW+1
    rts
}
inrange_end:

// signed A < signed m8: BMI jumps after the call. Else BPL jumps.
less8signed: {
    sec
    sbc m8
    bvc !+
    eor #$80
!:  rts
}
less8signed_end:

// a16 < b16: carry clear (BCC). a16 >= b16: carry set (BCS).
less16: {
    lda a16
    cmp b16
    lda a16+1
    sbc b16+1
    rts
}
less16_end:

// signed a16 < signed b16: BMI jumps after the call. Else BPL jumps.
less16signed: {
    lda a16
    cmp b16
    lda a16+1
    sbc b16+1
    bvc !+
    eor #$80
!:  rts
}
less16signed_end:

// a16 = b16: BEQ jumps after the call
equal16: {
    lda a16
    cmp b16
    bne !+
    lda a16+1
    cmp b16+1
!:  rts
}
```

## constraints
- All the routines change A.
- To ask for "greater", swap the two numbers. "Greater" is not the opposite of "less", because they can be equal.
- Decimal mode MUST be off when you use `SBC`.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The 8-bit routines were run with all 256 or 65536 combinations. The 16-bit routines were run with all 1296 pairs of 36 numbers around the places where a byte or the sign changes.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the overflow correction fails the test, as it should.

## links
- subtraction: [add-sub.md](add-sub.md)
- instructions and flags: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
