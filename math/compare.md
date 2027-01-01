---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Compare 8- and 16-bit numbers, signed or unsigned, and which branch to use."
keywords: [signed comparison, 16-bit compare, range check, branch]
---

## facts
- `CMP` works for unsigned numbers: `BCC` jumps when A is less, `BCS` when A is equal or more, `BEQ` when equal.
- `CMP` does not change the overflow flag, so signed numbers need `SEC` and `SBC`. When overflow is set, bit 7 of the result is the wrong way round: `BVC` over an `EOR #$80`.
- For 16 bits, `CMP` the low bytes and `SBC` the high bytes. Only carry is right afterwards, not zero.
- One subtraction and one `CMP` check both ends of a range.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `inrange` | `LOW <= A <= HIGH` | A | `BCC` = inside | 6 | 6 |
| `less8signed` | signed `A < m8` | A, `m8` | `BMI` = less, `BPL` = not | 8 | 8–9 |
| `less16` | `a16 < b16` | `a16`, `b16` | `BCC` = less, `BCS` = not | 9 | 12 |
| `less16signed` | signed `a16 < b16` | `a16`, `b16` | `BMI` = less, `BPL` = not | 13 | 15–16 |
| `equal16` | `a16 = b16` | `a16`, `b16` | `BEQ` = equal, `BNE` = not | 11 | 9–14 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

## examples
The whole program: [../examples/math/compare.asm](../examples/math/compare.asm)

The most important lines:

```kickass excerpt
.const a16 = $fb                // two bytes, low byte first
.const b16 = $fd
.const m8  = $f9
.const LOW  = 30
.const HIGH = 100
// ...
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
equal16_end:
```

## constraints
- All the routines change A.
- To ask for "greater", let the two numbers change places. "Greater" is not the opposite of "less", because they can be equal.
- Decimal mode MUST be off when `SBC` is used.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 8 bits: all 256 or 65536 combinations. 16 bits: all 1296 pairs of 36 numbers around the places where a byte or the sign changes.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the overflow correction.

## links
- subtraction: [add-sub.md](add-sub.md)
- instructions and flags: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
