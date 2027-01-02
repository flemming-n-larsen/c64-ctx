---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Numbers as decimal or hex digits, BCD, digits back to a number, and bits reversed."
keywords: [decimal, hexadecimal, BCD, number to text, text to number, bit reversal]
---

# Numbers as text and back
Short routines that turn 8- and 16-bit numbers into decimal, BCD or hexadecimal digits, and digits back into a number. One more routine reverses the bits of a byte.

## facts
- The digits 0 to 9 are `$30`–`$39` both in PETSCII and as screen codes. `ORA #$30` or `ADC #'0'` therefore makes a digit that works for `CHROUT` and for the screen.
- The letters differ: A is `$41` in PETSCII and `$01` as a screen code. The `.encoding` line decides which of them `hex8` returns.
- Subtraction is the simplest way to get decimal digits: count how many times you can subtract 100, then 10. It needs no division.
- BCD holds one decimal digit in each half byte. In decimal mode, the 6502 can double BCD numbers. `bcd16` shifts the number in from the top, one bit at a time, and always takes the same time.
- Hexadecimal digits are easier to read than decimal ones: each digit is 4 bits, so `hexnumber` shifts it into the number and needs no multiplication.
- If you only add points and show them, keep them in decimal all the time: see [../game/scoring.md](../game/scoring.md).

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `dec8` | A as three digits | A | X, Y, A: hundreds, tens, ones | 21 | 24–94 |
| `dec16` | 16 bits as five digits | `num` | `text` | 53 | 162–1282 |
| `bcd16` | 16 bits as BCD | `num` | `bcd`, 3 bytes | 44 | 739 |
| `number` | digits as a number | `text`, X = first place | `num`, X = place after the digits | 53 | 401–409 |
| `hex8` | A as two hexadecimal digits | A | A high, X low | 34 | 31 |
| `hexnumber` | hexadecimal digits as a number | `text`, X = first place | `num`, X = place after the digits | 47 | 413–465 |
| `reverse` | bit 7 becomes bit 0 and so on | A | A | 10 | 84 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

`number` was measured with five digits and `hexnumber` with four. `hexnumber` takes PETSCII letters with and without SHIFT. `hexscreen` in the example is the same routine for screen codes, made by the same macro.

| character | PETSCII | screen code |
|---|---:|---:|
| 0–9 | `$30`–`$39` | `$30`–`$39` |
| A–F, unshifted keys | `$41`–`$46` | `$01`–`$06` |
| A–F with SHIFT | `$C1`–`$C6` | `$41`–`$46` |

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
```

## constraints
- On a 6510, the KERNAL interrupt starts with the decimal flag as it is. If your own interrupt routine adds, it MUST begin with `CLD`, or `bcd16` must run with interrupts off (`SEI`).
- `number` does not check that the number fits: above 65535 it starts over from 0. `hexnumber` keeps the last four digits.
- After the last digit, `number` and `hexnumber` MUST find a character that is not a digit.
- `hexnumber` takes the stated time when none of its branches crosses a page. `.align $40` in the example makes sure of that.
- `dec16` and `bcd16` leave 0 or a remainder in `num`. Keep a copy if you need the number again.
- To reverse many bytes, use a table of 256 bytes. It is faster: `LDA table,X` takes 4 cycles.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `dec8`, `hex8` and `reverse` were run with all 256 values. `dec16`, `bcd16` and `number` were run with all 65536 values and compared with five digits that count along.
- `hexnumber` and `hexscreen` were run with every byte in both halves of the number, with both kinds of letters, and with each of the 256 characters alone.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy where text to number multiplies wrongly fails the test, as it should. So does one where the letters are one too low.

## links
- 32-bit numbers: [number-32bit.md](number-32bit.md)
- points: [../game/scoring.md](../game/scoring.md)
- text on the screen: [../tasks/print-to-screen.md](../tasks/print-to-screen.md)
- division by 10: [../math/divide.md](../math/divide.md)
- signed numbers with more bits: [../math/add-sub.md](../math/add-sub.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
