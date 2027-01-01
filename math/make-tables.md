---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Make tables when the program starts: squares for multiplication, and a sine from its first quarter."
keywords: [table generator, sine table, square table, smaller file, intro, quarter sine]
---

## facts
- Tables make the program file longer, and loading slower. Many of them can be made in less than two frames when the program starts.
- **Squares:** from (n − 1)² / 4 to n² / 4 it is always n / 2 more, rounded down. So each value is the last one plus half the counter, and nothing is multiplied.
- **Sine:** the first quarter is enough. The second is the same backwards, and the lower half is the same with the sign changed. 65 bytes become 256.
- A packer does some of this by itself. Compare the packed sizes before you spend time on it.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `make_squares` | the four tables for [multiply.md](multiply.md) |  | 2048 bytes | 84 | 30467 |
| `make_sine` | a whole sine, −127 to 127 | `quarter`, 65 bytes | `sine`, 257 bytes | 31 | 2538 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const v = $fb                  // 16 bits

* = $0810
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

// A whole sine of 256 steps, -127 to 127, from the first quarter. Byte 257 is 0 again.
make_sine: {
    ldx #128
    ldy #0
!:  lda quarter,y
    sta sine,y                  // up
    sta sine,x                  // and down again
    eor #$ff
    clc
    adc #1
    sta sine + 128,y            // the same below zero
    sta sine + 128,x
    dex
    iny
    cpy #65
    bne !-
    rts
}
make_sine_end:
quarter: .fill 65, round(127*sin(toRadians(i*360/256)))

// ---- test: compare with tables that the assembler made ----
.errorif make_squares_end - make_squares != 84, "size"
.errorif make_sine_end - make_sine != 31, "size"
start:
    TestInit()
    Timed(make_squares)
    Cycles(30467, 30467)
    Timed(make_sine)
    Cycles(2538, 2538)
    ldx #0
all:
    .for (var p = 0; p < 8; p++) {
        lda squares_low + p*$100,x
        cmp want + p*$100,x
        Equal()
    }
    lda sine,x
    cmp want_sine,x
    Equal()
    inx
    beq !+
    jmp all
!:  lda sine + 256
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
#import "measure.asm"
.align $100
want:
    .fill 512, <floor(i*i/4)
    .fill 512, >floor(i*i/4)
    .fill 512, <floor((i-255)*(i-255)/4)
    .fill 512, >floor((i-255)*(i-255)/4)
want_sine: .fill 256, round(127*sin(toRadians(i*360/256)))
.align $100
.label squares_low = *          // not in the file
.label squares_high = * + $200
.label squares2_low = * + $400
.label squares2_high = * + $600
.label sine = * + $800
```

## constraints
- The tables MUST NOT lie where the program or its file is.
- `sine` takes one byte more than 256: the last one is the 0 of the next round.
- Each table MUST start on a page, or the cycles are different.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- All 2048 + 257 bytes are compared with tables that the assembler made from the formula.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that adds too little in the upper half.

## links
- what the squares are for: [multiply.md](multiply.md)
- sine: [trig.md](trig.md)
- code that is made at the start: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
