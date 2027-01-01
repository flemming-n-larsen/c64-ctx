---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Divide 8- and 16-bit numbers with remainder, by any number or by 3, 5, 7 and 10."
keywords: [division, remainder, modulo, divide by constant, arithmetic shift]
---

## facts
- The 6502 has no division. The general way shifts one bit at a time and subtracts when it can.
- When the divisor can be over half the range, the bit that is shifted out counts too. `BCS take` handles it.
- Division by a fixed number is five times faster or more with shifts and additions.
- `LSR` halves an unsigned number. `CMP #$80`, `ROR` halves a signed one.
- For perspective, a table of `1/z` or logarithms and a multiplication is faster than a division; see the links.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `div8` | 8 / 8 bits | `num`, `den` | `num`, remainder in A | 22 | 168–200 |
| `div16` | 16 / 16 bits | `num`, `den` | `num`, remainder in `rem` | 46 | 681–1033 |
| `div3` | A / 3 | A | A | 19 | 30 |
| `div5` | A / 5 | A | A | 19 | 30 |
| `div7` | A / 7 | A | A | 16 | 27 |
| `div10` | A / 10 | A | A | 18 | 30 |
| `half` | signed A / 2 | A | A | 4 | 4 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

## examples
The whole program: [../examples/math/divide.asm](../examples/math/divide.asm)

The most important lines:

```kickass excerpt
.const num = $fb                // number to divide, becomes the quotient; low byte first
.const den = $fd                // divisor
.const rem = $f9                // remainder (16 bits)
.const tmp = $f8
// ...
// num / den, both 16 bits: quotient in num, remainder in rem
div16: {
    lda #0
    sta rem
    sta rem+1
    ldx #16
next:
    asl num
    rol num+1
    rol rem
    rol rem+1
    bcs take                    // only needed when den is over 32768
    lda rem
    cmp den
    lda rem+1
    sbc den+1
    bcc skip
take:
    lda rem
    sbc den
    sta rem
    lda rem+1
    sbc den+1
    sta rem+1
    inc num
skip:
    dex
    bne next
    rts
}
div16_end:
// ...
// A / 10
div10: {
    lsr
    sta tmp
    lsr
    adc tmp
    ror
    lsr
    lsr
    adc tmp
    ror
    adc tmp
    ror
    lsr
    lsr
    rts
}
div10_end:
```

## constraints
- `den` MUST NOT be 0: the routines do not check it.
- Results are rounded down. For `half` that means -3 becomes -2, and -1 stays -1.
- `div8` and `div16` are for unsigned numbers. For signed numbers, make both positive first and give the result its sign afterwards.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `div8`: all numbers with all divisors from 1 to 255. The fixed divisors: all 256 numbers. `div16`: 16384 random pairs, checked with quotient × divisor + remainder.
- The addition constants and shifts for 5, 7 and 10 were found by a search that tried every number from 0 to 255.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with another constant in `div5`.

## links
- multiply: [multiply.md](multiply.md)
- ratios from logarithms: [logarithm.md](logarithm.md)
- numbers as decimal text: [../algorithms/number-conversion.md](../algorithms/number-conversion.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
