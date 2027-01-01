---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "32-bit numbers as ten decimal digits: 2262 cycles to BCD, then text without zeros in front."
keywords: [32-bit number, decimal digits, BCD, leading zeros, large number]
---

## facts
- 32 bits hold 0 to 4,294,967,295. That is ten digits, or five bytes of BCD.
- The decimal mode of the 6502 doubles BCD numbers. `bcd32` shifts the number in from the top, one bit at a time, and always takes the same time.
- `digits` also works alone for a number that is kept in BCD, such as a score.
- For 16 bits there are shorter and faster routines: [number-conversion.md](number-conversion.md).

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `bcd32` | 32 bits as BCD | `num`, 4 bytes, low byte first | `bcd`, 5 bytes, low byte first | 58 | 2262 |
| `digits` | BCD as text, with spaces for the zeros in front | `bcd` | `text`, 10 characters | 57 | 432–486 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

Together they take about 2750 cycles: 44 raster lines on PAL. Do it only when the number has changed.

## examples
The whole program: [../examples/algorithms/number-32bit.asm](../examples/algorithms/number-32bit.asm)

The most important lines:

```kickass excerpt
.const num = $f7                // 32-bit number, low byte first
.const bcd = $fb                // five bytes, two digits in each, low byte first
// ...
// num as ten digits in bcd. Changes num.
bcd32: {
    lda #0
    sta bcd
    sta bcd+1
    sta bcd+2
    sta bcd+3
    sta bcd+4
    ldx #32
    sed
next:
    asl num                     // the next bit of the number, from the top
    rol num+1
    rol num+2
    rol num+3
    .for (var i = 0; i < 5; i++) {
        lda bcd + i             // bcd = 2 * bcd + the bit
        adc bcd + i
        sta bcd + i
    }
    dex
    bne next
    cld
    rts
}
bcd32_end:
```

## constraints
- `num` and `bcd` MUST be in page zero for these cycles and bytes. `bcd32` leaves 0 in `num`.
- Decimal mode: an own interrupt routine that adds MUST begin with `CLD`, or `bcd32` must run with `SEI`.
- The digits are the same in PETSCII and as screen codes, and so is the space. The text can go to `CHROUT` or directly to the screen.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 230 numbers, among them 0, powers of ten, 2,147,483,648 and the highest one. All digits are compared with what the assembler calculated.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that takes only 31 of the 32 bits.

## links
- 8 and 16 bits, hexadecimal: [number-conversion.md](number-conversion.md)
- a score that is always decimal: [../game/scoring.md](../game/scoring.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
