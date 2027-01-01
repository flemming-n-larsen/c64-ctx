---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Add and subtract 16-bit numbers, and mix signed bytes with 16-bit numbers."
keywords: [16-bit add, 16-bit subtract, carry chain, sign extension]
---

## facts
- Add the low bytes first, with carry clear. Then add the high bytes with the carry that came out.
- Subtract the low bytes first, with carry set. Carry clear afterwards means "borrow".
- A signed byte must be made 16 bits wide before it is added: the high byte is `$00` or `$FF`. `add8signed` does it with one `DEC` instead.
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

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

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

// a16 = a16 + A, where A is 0-255
add8: {
    clc
    adc a16
    sta a16
    bcc !+
    inc a16+1
!:  rts
}
add8_end:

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

// A = b16 - A (low bytes)
subfrom: {
    eor #$ff
    sec
    adc b16
    rts
}
subfrom_end:

// signed A to 16 bits: low byte in A, high byte in X
extend: {
    ldx #0
    cmp #$80
    bcc !+
    dex
!:  rts
}
extend_end:
```

## constraints
- Decimal mode MUST be off (`CLD`), unless decimal numbers are wanted.
- A result over 65535 starts again from 0. After `add16`, carry tells that it happened.
- The cycles are for numbers in zero page, `$FB` to `$FE`.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `add16`: 65536 additions in a row. `sub16`: 65536 random pairs. The byte routines: all 256 or 65536 combinations.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that counted the high byte up for negative numbers.

## links
- multiply: [multiply.md](multiply.md)
- compare: [compare.md](compare.md)
- positions with a fraction: [fixed-point.md](fixed-point.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
