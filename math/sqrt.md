---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Square root of a 16-bit number, rounded down, in 268-348 cycles without big tables."
keywords: [square root, integer root, distance]
---

## facts
- `sqrt16` finds the eight bits of the root one at a time, from the highest: it tries a bit, and keeps it if the square is not too big.
- The result is rounded down: the root of 65535 is 255.
- An exact distance is `sqrt(dx² + dy²)`. When 12 % too long is good enough, `distance` in [trig.md](trig.md) takes 31 to 48 cycles.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `sqrt16` | √`num` | `num`, 16 bits | Y | 59 | 268–348 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The bytes include a table of 8.

## examples
The whole program: [../examples/math/sqrt.asm](../examples/math/sqrt.asm)

The most important lines:

```kickass excerpt
.const num = $fb                // 16-bit number, low byte first; is changed
.const tmp = $fd
// ...
// Y = square root of num, rounded down
sqrt16: {
    ldy #0
    ldx #7
    clc
next:
    tya
    ora bits-1,x
    sta tmp
    lda num+1
    bcs take
    cmp tmp
    bcc !+
take:
    sbc tmp
    sta num+1
    tya
    ora bits,x
    tay
!:  asl num
    rol num+1
    dex
    bne next
    bcs up                      // the last bit
    sty tmp
    lda num
    cmp #$80
    lda num+1
    sbc tmp
    bcc !+
up: iny
!:  rts
bits: .byte 1, 2, 4, 8, 16, 32, 64, 128
}
sqrt16_end:
```

## constraints
- `num` is changed.
- `dx² + dy²` MUST NOT be over 65535.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- All 65536 numbers.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without `BCS take`.

## links
- squares and products: [multiply.md](multiply.md)
- distance and direction: [trig.md](trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [16-bit and 24-bit sqrt](https://codebase64.net/doku.php?id=base:16bit_and_24bit_sqrt) — CC BY-NC-SA 4.0. The code is this repository's own.
