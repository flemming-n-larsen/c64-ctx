---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Numbers as decimal or hex digits, BCD, digits back to a number, and bits reversed."
keywords: [decimal, hexadecimal, BCD, number to text, text to number, bit reversal]
---

## facts
- The digits 0 to 9 are `$30`–`$39` both in PETSCII and as screen codes. So `ORA #$30` or `ADC #'0'` makes a digit for `CHROUT` and for the screen.
- The letters are not the same: A is `$41` in PETSCII and `$01` as a screen code. The `.encoding` line decides which ones `hex8` returns.
- Subtraction is the simplest way to decimal digits: count how often 100 fits, then 10. It needs no division.
- The decimal mode of the 6502 doubles BCD numbers. `bcd16` shifts the number in from the top, one bit at a time. It always takes the same time.
- Points that only are added and shown are best kept in decimal all the time: see [../game/scoring.md](../game/scoring.md).

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `dec8` | A as three digits | A | X, Y, A: hundreds, tens, ones | 21 | 24–94 |
| `dec16` | 16 bits as five digits | `num` | `text` | 53 | 162–1282 |
| `bcd16` | 16 bits as BCD | `num` | `bcd`, 3 bytes | 44 | 739 |
| `number` | digits as a number | `text`, X = first place | `num`, X = place after the digits | 53 | 401–409 |
| `hex8` | A as two hexadecimal digits | A | A high, X low | 34 | 31 |
| `reverse` | bit 7 becomes bit 0 and so on | A | A | 10 | 84 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

`number` was measured with five digits.

| character | PETSCII | screen code |
|---|---:|---:|
| 0–9 | `$30`–`$39` | `$30`–`$39` |
| A–F, unshifted keys | `$41`–`$46` | `$01`–`$06` |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=191000000

.const num = $fb                // 16-bit number, low byte first
.const tmp = $fd

* = $0810
// A as decimal digits: hundreds in X, tens in Y, ones in A
dec8: {
    ldx #'0'-1
    sec
!:  inx
    sbc #100
    bcs !-
    adc #100
    ldy #'0'-1
    sec
!:  iny
    sbc #10
    bcs !-
    adc #10+'0'
    rts
}
dec8_end:

// num as five decimal digits in text. Changes num.
dec16: {
    ldx #0
digit:
    ldy #'0'
subtract:
    lda num
    sec
    sbc low,x
    sta tmp
    lda num+1
    sbc high,x
    bcc done
    sta num+1
    lda tmp
    sta num
    iny
    bne subtract
done:
    tya
    sta text,x
    inx
    cpx #4
    bne digit
    lda num
    ora #'0'
    sta text+4
    rts
low:  .byte <10000, <1000, <100, <10
high: .byte >10000, >1000, >100, >10
}
dec16_end:

// num as BCD: 5 digits in bcd, lowest byte first. Changes num.
bcd16: {
    lda #0
    sta bcd
    sta bcd+1
    sta bcd+2
    ldx #16
    sed
next:
    asl num
    rol num+1
    lda bcd                     // bcd = 2 * bcd + the next bit
    adc bcd
    sta bcd
    lda bcd+1
    adc bcd+1
    sta bcd+1
    rol bcd+2                   // the highest digit is at most 6
    dex
    bne next
    cld
    rts
}
bcd16_end:

// Decimal digits at text,x as a number in num. Stops at the first character that is not a digit.
number: {
    lda #0
    sta num
    sta num+1
next:
    lda text,x
    sec
    sbc #'0'
    cmp #10
    bcs done
    pha
    lda num                     // num = 10 * num
    ldy num+1
    asl
    rol num+1
    asl
    rol num+1
    adc num
    sta num
    tya
    adc num+1
    asl num
    rol
    sta num+1
    pla
    clc                         // + the digit
    adc num
    sta num
    bcc !+
    inc num+1
!:  inx
    bne next
done:
    rts
}
number_end:

// A as two hexadecimal digits: high in A, low in X
hex8: {
    pha
    and #15
    tax
    lda digits,x
    tax
    pla
    lsr
    lsr
    lsr
    lsr
    tay
    lda digits,y
    rts
.encoding "screencode_mixed"
digits: .text "0123456789abcdef"
}
hex8_end:

// The bits of A in opposite order
reverse: {
    sta tmp
    lda #1                      // the 1 falls out after 8 bits
!:  lsr tmp
    rol
    bcc !-
    rts
}
reverse_end:

text: .fill 6, 0                // the last one ends the number
bcd:  .fill 3, 0

// ---- test ----
.const n = $02
.const count = $04              // five decimal digits, counted by hand
.errorif dec8_end - dec8 != 21, "size"
.errorif dec16_end - dec16 != 53, "size"
.errorif bcd16_end - bcd16 != 44, "size"
.errorif number_end - number != 53, "size"
.errorif hex8_end - hex8 != 34, "size"
.errorif reverse_end - reverse != 10, "size"

start:
    TestInit()
    jsr zero
all8:
    lda n
    Timed(dec8)
    cmp count+4
    Equal()
    cpx count+2
    Equal()
    cpy count+3
    Equal()
    jsr one_more
    lda n
    bne all8
    Cycles(24, 94)

    jsr zero
all16:
    jsr load
    Timed(dec16)
    ldx #4
!:  lda text,x
    cmp count,x
    Equal()
    dex
    bpl !-
    jsr one_more
    bne all16
    Cycles(162, 1282)

    jsr zero
allbcd:
    jsr load
    Timed(bcd16)
    lda count+4
    ldx count+3
    ldy #0
    jsr pair
    lda count+2
    ldx count+1
    iny
    jsr pair
    lda count
    ldx #'0'
    iny
    jsr pair
    jsr one_more
    bne allbcd
    Cycles(739, 739)

    jsr zero
alltext:
    ldx #4
!:  lda count,x
    sta text,x
    dex
    bpl !-
    ldx #0
    Timed(number)
    cpx #5
    Equal()
    lda num
    cmp n
    Equal()
    lda num+1
    cmp n+1
    Equal()
    jsr one_more
    bne alltext
    Cycles(401, 409)

    ldy #0
allhex:
    sty n
    tya
    Timed(hex8)
    cmp high_digit,y            // Y is the high digit now
    Equal()
    sty n+1
    stx count
    lda n
    and #15
    tax
    lda high_digit,x
    cmp count
    Equal()
    tya
    asl
    asl
    asl
    asl
    sta count
    txa
    ora count
    cmp n
    Equal()
    ldy n
    iny
    bne allhex
    Cycles(31, 31)

    ldx #0
allbits:
    txa
    Timed(reverse)
    cmp reversed,x
    Equal()
    inx
    bne allbits
    Cycles(84, 84)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

zero:
    lda #0
    sta n
    sta n+1
    lda #'0'
    ldx #4
!:  sta count,x
    dex
    bpl !-
    rts
load:
    lda n
    sta num
    lda n+1
    sta num+1
    rts
one_more: {                     // Z = 1 after 65535
    ldx #4
next:
    inc count,x
    lda count,x
    cmp #'9'+1
    bne done
    lda #'0'
    sta count,x
    dex
    bpl next
done:
    inc n
    bne !+
    inc n+1
!:  lda n
    ora n+1
    rts
}
pair: {                         // digits X and A must be the BCD byte Y
    and #15
    sta low
    txa
    asl
    asl
    asl
    asl
    ora low: #0
    cmp bcd,y
    Equal()
    rts
}
high_digit: .text "0123456789abcdef"
.function mirror(b) {
    .var r = 0
    .for (var i = 0; i < 8; i++) .if ((b & (1 << i)) != 0) .eval r = r | (128 >> i)
    .return r
}
reversed: .fill 256, mirror(i)

#import "measure.asm"
```

## constraints
- Decimal mode: the KERNAL interrupt starts with the flag as it is on a 6510, so an own interrupt routine that adds MUST begin with `CLD`, or `bcd16` must run with `SEI`.
- `number` does not check that the number fits: more than 65535 starts over from 0.
- `number` MUST find a character that is not a digit after the last one.
- `dec16` and `bcd16` leave 0 or a rest in `num`. Keep a copy when the number is needed again.
- To reverse many bytes, a table of 256 bytes is faster: `LDA table,X` takes 4 cycles.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `dec8`, `hex8` and `reverse`: all 256 values. `dec16`, `bcd16` and `number`: all 65536 values, against five digits that count along.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy where text to number multiplies wrongly.

## links
- 32-bit numbers: [number-32bit.md](number-32bit.md)
- points: [../game/scoring.md](../game/scoring.md)
- text on the screen: [../tasks/print-to-screen.md](../tasks/print-to-screen.md)
- division by 10: [../math/divide.md](../math/divide.md)
- signed numbers with more bits: [../math/add-sub.md](../math/add-sub.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
