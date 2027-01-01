---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Add and subtract 16-bit numbers, and mix signed bytes with 16-bit numbers."
keywords: [16-bit add, 16-bit subtract, carry chain, sign extension]
---

# Add and subtract 16-bit numbers
How to add and subtract numbers that take two bytes, and how to add a single byte to them, with or without a sign. The table shows the size and time of each routine.

## facts
- To add, start with the low bytes and carry clear. Then add the high bytes with the carry that came out.
- To subtract, start with the low bytes and carry set. Carry clear afterwards means "borrow".
- Before you add a signed byte, it must be made 16 bits wide: the high byte is `$00` or `$FF`. `add8signed` does the same with one `DEC` instead.
- `A = value - A` needs no temporary byte: `EOR #$FF`, `SEC`, `ADC value`.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `add16` | `a16 + b16` | `a16`, `b16` | `a16` | 14 | 20 |
| `sub16` | `a16 - b16` | `a16`, `b16` | `a16` | 14 | 20 |
| `add8` | `a16 + A`, A = 0 to 255 | A, `a16` | `a16` | 10 | 11–15 |
| `add8signed` | `a16 + A`, A = -128 to 127 | A, `a16` | `a16` | 16 | 14–24 |
| `subfrom` | `b16 - A`, 8 bits | A, `b16` | A | 6 | 7 |
| `extend` | signed byte to 16 bits | A | A = low, X = high | 8 | 7–8 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

## examples
The whole program: [../examples/math/add-sub.asm](../examples/math/add-sub.asm)

The most important lines:

```kickass excerpt
.const a16 = $fb                // two bytes, low byte first
.const b16 = $fd
// ...
// a16 = a16 + b16
add16: {
    clc
    lda a16
    adc b16
    sta a16
    lda a16+1
    adc b16+1
    sta a16+1
    rts
}
add16_end:

// a16 = a16 - b16
sub16: {
    sec
    lda a16
    sbc b16
    sta a16
    lda a16+1
    sbc b16+1
    sta a16+1
    rts
}
sub16_end:
// ...
// a16 = a16 + A, where A is -128 to 127
add8signed: {
    cmp #$80
    bcc !+
    dec a16+1
    clc
!:  adc a16
    sta a16
    bcc !+
    inc a16+1
!:  rts
}
add8signed_end:
```

## constraints
- Decimal mode MUST be off (`CLD`), unless you want to calculate with decimal numbers.
- A result over 65535 starts again from 0. After `add16`, carry tells you that it happened.
- The cycles are for numbers in zero page, `$FB` to `$FE`.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `add16` was run with 65536 additions in a row, and `sub16` with 65536 random pairs. The byte routines were run with all 256 or 65536 combinations.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that counted the high byte up for negative numbers fails the test, as it should.

## links
- multiply: [multiply.md](multiply.md)
- compare: [compare.md](compare.md)
- positions with a fraction: [fixed-point.md](fixed-point.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
