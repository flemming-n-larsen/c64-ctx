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
The whole program: [../examples/algorithms/number-conversion.asm](../examples/algorithms/number-conversion.asm)

The most important lines:

```kickass excerpt
.const num = $fb                // 16-bit number, low byte first
.const tmp = $fd
// ...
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
// ...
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
