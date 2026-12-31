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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=94000000

.const a16 = $fb                // two bytes, low byte first
.const b16 = $fd

* = $0810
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

// ---- test ----
.const n = $02
.const m = $03
.const want = $04
.errorif add16_end - add16 != 14, "size"
.errorif sub16_end - sub16 != 14, "size"
.errorif add8_end - add8 != 10, "size"
.errorif add8signed_end - add8signed != 16, "size"
.errorif subfrom_end - subfrom != 6, "size"
.errorif extend_end - extend != 8, "size"

start:
    TestInit()
    lda #0
    sta n
    sta m
    sta a16
    sta a16+1
    lda #<$0101                 // $0101 is added 65536 times: every value of a16 comes up
    sta b16
    lda #>$0101
    sta b16+1
adding:
    Timed(add16)
    inc n                       // after k times: low byte = low byte of k,
    bne !+                      // high byte = low byte of k + high byte of k
    inc m
!:  lda n
    cmp a16
    Equal()
    clc
    adc m
    cmp a16+1
    Equal()
    lda n
    ora m
    bne adding
    Cycles(20, 20)
    jmp subtract

subtract:                       // random numbers: (a + b) - b must be a
    jsr test_random
    sta a16
    sta want
    jsr test_random
    sta a16+1
    sta want+1
    jsr test_random
    sta b16
    jsr test_random
    sta b16+1
    jsr add16
    Timed(sub16)
    lda a16
    cmp want
    Equal()
    lda a16+1
    cmp want+1
    Equal()
    inc n
    bne subtract
    inc m
    bne subtract
    Cycles(20, 20)

bytes:                          // n + m in all 65536 combinations, unsigned
    lda m
    sta a16
    lda #$20
    sta a16+1
    lda n
    Timed(add8)
    lda a16
    sta want
    lda #0                      // the carry of n + m by another way: n > 255 - m
    sta want+1
    lda m
    eor #$ff
    cmp n
    bcs !+
    inc want+1
!:  lda want+1
    ora #$20
    cmp a16+1
    Equal()
    lda want                    // low byte: taking n away gives m
    sec
    sbc n
    cmp m
    Equal()
    inc n
    bne bytes
    inc m
    bne bytes
    Cycles(11, 15)

signed:                         // extend and add16 against add8signed
    lda m
    sta a16
    lda #$20
    sta a16+1
    lda n
    Timed(add8signed)
    lda a16
    pha
    lda a16+1
    pha
    lda m
    sta a16
    lda #$20
    sta a16+1
    lda n
    jsr extend
    sta b16
    stx b16+1
    jsr add16
    pla
    cmp a16+1
    Equal()
    pla
    cmp a16
    Equal()
    inc n
    bne signed
    inc m
    bne signed
    Cycles(14, 24)

from:
    lda m
    sta b16
    lda n
    Timed(subfrom)
    clc
    adc n
    cmp m
    Equal()
    inc n
    bne from
    inc m
    bne from
    Cycles(7, 7)
ext:
    lda n
    Timed(extend)
    cmp n
    Equal()
    ldy n
    txa
    cmp signs,y
    Equal()
    inc n
    bne ext
    Cycles(7, 8)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

signs:  .fill 256, i < 128 ? 0 : $ff

#import "measure.asm"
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
