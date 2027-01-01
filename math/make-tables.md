---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Make tables when the program starts: squares for multiplication, and a sine from its first quarter."
keywords: [table generator, sine table, square table, smaller file, intro, quarter sine]
---

# Make tables when the program starts
Two routines that fill tables in memory when the program starts, so the tables do not have to be in the file. One makes squares for fast multiplication, the other makes a whole sine from its first quarter.

## facts
- Tables make the program file longer and loading slower. Many of them can be made in less than two frames when the program starts.
- **Squares:** the step from (n − 1)² / 4 to n² / 4 is always n / 2, rounded down. Each value is therefore the last one plus half the counter, and nothing is multiplied.
- **Sine:** the first quarter is enough. The second quarter is the same values backwards, and the lower half is the same with the sign changed. This way 65 bytes become 256.
- A packer does some of this by itself. Compare the packed sizes before you spend time on it.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `make_squares` | the four tables for [multiply.md](multiply.md) |  | 2048 bytes | 84 | 30467 |
| `make_sine` | a whole sine, −127 to 127 | `quarter`, 65 bytes | `sine`, 257 bytes | 31 | 2538 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

| | in the file | made at the start |
|---|---:|---:|
| squares | 2048 bytes | 84 bytes, 30,467 cycles |
| sine | 256 bytes | 96 bytes, 2538 cycles |

| other tables | how |
|---|---|
| addresses of screen rows | add 40 each time |
| sine with another height | multiply each value once: [multiply.md](multiply.md) |
| sine, logarithm or a power without any table | the routines in BASIC ROM, about one frame for each value: [float.md](float.md) |

## examples
The whole program: [../examples/math/make-tables.asm](../examples/math/make-tables.asm)

The most important lines:

```kickass excerpt
// The four tables of ../math/multiply.md, 2048 bytes: n * n / 4, and the same for n - 255
make_squares: {
    ldx #0
    stx v
    stx v+1
!:  txa                         // from n-1 to n the value grows by n / 2
    lsr
    clc
    adc v
    sta v
    sta squares_low,x
    bcc no1
    inc v+1
no1:
    lda v+1
    sta squares_high,x
    inx
    bne !-
!:  txa                         // the same for 256 to 511
    lsr
    ora #$80
    clc
    adc v
    sta v
    sta squares_low + $100,x
    bcc no2
    inc v+1
no2:
    lda v+1
    sta squares_high + $100,x
    inx
    bne !-
!:  txa                         // the other two: the same values, turned round and moved
    eor #$ff
    tay
    lda squares_low,x
    sta squares2_low,y
    lda squares_high,x
    sta squares2_high,y
    lda squares_low + 1,x
    sta squares2_low + $100,x
    lda squares_high + 1,x
    sta squares2_high + $100,x
    inx
    bne !-
    rts
}
make_squares_end:
```

## constraints
- The tables MUST NOT overlap the place where the program or its file is.
- `sine` takes one byte more than 256. The last byte is the 0 that starts the next round.
- Each table MUST start on a page, or the cycles are different.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- All 2048 + 257 bytes are compared with tables that the assembler made from the formula.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that adds too little in the upper half fails the test, as it should.

## links
- what the squares are for: [multiply.md](multiply.md)
- sine: [trig.md](trig.md)
- code that is made at the start: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
