---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Numbers with a fraction in two bytes (8.8), for speeds, positions and rotation."
keywords: [fixed point, 8.8, fraction, subpixel, negative numbers]
---

## facts
- An 8.8 number has a whole part in the high byte and 1/256 parts in the low byte.
- Addition and subtraction are the usual 16-bit ones. An object that moves 0.3 pixels per frame adds `$004D` (77/256) to its position, and the high byte is the pixel.
- A negative number is 65536 minus its size: -1.5 is `$FE80`. The high byte is then rounded down: -2.
- The product of two 8.8 numbers has 16 fraction bits. `mulfixed` drops the lowest 8, so it rounds down.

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

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=53000000

// 8.8 numbers: high byte = whole part, low byte = 1/256 parts. $0180 = 1.5, $fe80 = -1.5
.const a88 = $f7                // two bytes, low byte first
.const b88 = $f9
.const res = $fb                // three bytes; the 8.8 result is in res+1 and res+2

* = $0810
// a88 = -a88
negate: {
    sec
    lda #0
    sbc a88
    sta a88
    lda #0
    sbc a88+1
    sta a88+1
    rts
}
negate_end:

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

// A * X: high byte in A, low byte in Y. From the page about multiplication.
mul8table: {
    sta f1+1
    sta f2+1
    eor #$ff
    sta g1+1
    sta g2+1
    sec
f1: lda squares_low,x
g1: sbc squares2_low,x
    tay
f2: lda squares_high,x
g2: sbc squares2_high,x
    rts
}
.align $100
squares_low:   .fill 512, <floor(i*i/4)
squares_high:  .fill 512, >floor(i*i/4)
squares2_low:  .fill 512, <floor((i-255)*(i-255)/4)
squares2_high: .fill 512, >floor((i-255)*(i-255)/4)

// ---- test ----
.const n = $02
.const x24 = $04
.const y24 = $07
.const sum = $0a
.errorif negate_end - negate != 14, "size"
.errorif mulfixed_end - mulfixed != 76, "size"
.macro Set(address, number) {
    lda #<floor(number*256)
    sta address
    lda #>floor(number*256)
    sta address+1
}

start:
    TestInit()
    Set(a88, 1.5)
    Set(b88, -2.25)
    jsr mulfixed
    lda res+1
    cmp #<floor(-3.375*256)
    Equal()
    lda res+2
    cmp #>floor(-3.375*256)
    Equal()
    lda #0
    sta n
    sta n+1
more:                           // 16384 random pairs
    jsr test_random
    sta a88
    sta x24
    jsr test_random
    sta a88+1
    jsr extend
    sta x24+1
    stx x24+2
    jsr test_random
    sta b88
    sta y24
    jsr test_random
    sta b88+1
    jsr extend
    sta y24+1
    stx y24+2
    Timed(mulfixed)
    lda #0                      // the same with 24 shifts and adds
    sta sum
    sta sum+1
    sta sum+2
    ldy #24
bit24:
    lsr x24+2
    ror x24+1
    ror x24
    bcc !+
    clc
    lda sum
    adc y24
    sta sum
    lda sum+1
    adc y24+1
    sta sum+1
    lda sum+2
    adc y24+2
    sta sum+2
!:  asl y24
    rol y24+1
    rol y24+2
    dey
    bne bit24
    lda sum+1
    cmp res+1
    Equal()
    lda sum+2
    cmp res+2
    Equal()
    inc n
    beq !+
    jmp more
!:  inc n+1
    lda n+1
    cmp #64
    beq !+
    jmp more
!:  Cycles(313, 349)
    lda #0
    sta n+1
neg:                            // a + (-a) = 0 for all 65536 numbers
    lda n
    sta a88
    lda n+1
    sta a88+1
    Timed(negate)
    clc
    lda a88
    adc n
    sta sum
    lda a88+1
    adc n+1
    ora sum
    cmp #0
    Equal()
    inc n
    bne neg
    inc n+1
    lda n+1
    bne neg
    Cycles(18, 18)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
extend:
    ldx #0
    cmp #$80
    bcc !+
    dex
!:  rts

#import "measure.asm"
```

## constraints
- The result MUST fit in -128 to 127.996. The routines do not check it.
- When both numbers are between -1 and 1, one byte each is enough, and `mul8signed` in [multiply.md](multiply.md) is much faster.
- `mulfixed` needs `mul8table` with its 2048 bytes of tables.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `mulfixed`: 16384 random pairs against 24 shifts and adds, and 1.5 × -2.25 = -3.375. `negate`: all 65536 numbers.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the correction for a negative number.

## links
- 16-bit addition: [add-sub.md](add-sub.md)
- sine and direction: [trig.md](trig.md)
- 3D: [../algorithms/3d-math.md](../algorithms/3d-math.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
