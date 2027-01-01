---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Numbers with a fraction in two bytes (8.8), for speeds, positions and rotation."
keywords: [fixed point, 8.8, fraction, subpixel, negative numbers]
---

# Numbers with a fraction
How to keep a number such as 1.5 or -0.25 in two bytes, and how to negate and multiply such numbers. Use them for speeds, positions and rotation.

## facts
- An 8.8 number takes two bytes. The high byte is the whole part, and the low byte counts 1/256 parts.
- Add and subtract them as usual 16-bit numbers. An object that moves 0.3 pixels per frame adds `$004D` (77/256) to its position, and the high byte is the pixel.
- A negative number is stored as 65536 minus its size: -1.5 is `$FE80`. Its high byte alone is the number rounded down: -2.
- When you multiply two 8.8 numbers, the product has 16 fraction bits. `mulfixed` drops the lowest 8, so it rounds down.

## lookup
| number | bytes, high and low | |
|---|---|---|
| 1.5 | `$01 $80` | 1 + 128/256 |
| 0.25 | `$00 $40` | 64/256 |
| -1.5 | `$FE $80` | -2 + 128/256 |
| -0.25 | `$FF $C0` | -1 + 192/256 |
| 127.996 | `$7F $FF` | the highest |
| -128 | `$80 $00` | the lowest |

| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `negate` | `-a88` | `a88` | `a88` | 14 | 18 |
| `mulfixed` | `a88 * b88`, signed | `a88`, `b88` | `res+1`, `res+2` | 76 | 313–349 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

## examples
The whole program: [../examples/math/fixed-point.asm](../examples/math/fixed-point.asm)

The most important lines:

```kickass excerpt
// a88 * b88, both signed: result in res+1 (parts) and res+2 (whole part), rounded down
mulfixed: {
    lda a88
    ldx b88
    jsr mul8table               // low * low: 1/256 of 1/256 parts
    sty res
    sta res+1
    lda a88+1
    ldx b88+1
    jsr mul8table               // high * high: only the low byte fits
    sty res+2
    lda a88+1
    ldx b88
    jsr addmiddle
    lda a88
    ldx b88+1
    jsr addmiddle
    lda a88+1                   // negative a: take b away from the whole part
    bpl !+
    lda res+2
    sec
    sbc b88
    sta res+2
!:  lda b88+1
    bpl !+
    lda res+2
    sec
    sbc a88
    sta res+2
!:  rts
addmiddle:
    jsr mul8table
    sta high
    tya
    clc
    adc res+1
    sta res+1
    lda res+2
    adc high: #0
    sta res+2
    rts
}
mulfixed_end:
```

## constraints
- The result MUST fit in -128 to 127.996. The routines do not check it.
- When both numbers are between -1 and 1, one byte each is enough. Then `mul8signed` in [multiply.md](multiply.md) is much faster.
- `mulfixed` needs `mul8table` with its 2048 bytes of tables.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `mulfixed` was run with 16384 random pairs and compared with 24 shifts and adds, and also with 1.5 × -2.25 = -3.375. `negate` was run with all 65536 numbers.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the correction for a negative number fails the test, as it should.

## links
- 16-bit addition: [add-sub.md](add-sub.md)
- sine and direction: [trig.md](trig.md)
- 3D: [../algorithms/3d-math.md](../algorithms/3d-math.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
