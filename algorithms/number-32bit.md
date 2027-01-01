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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const num = $f7                // 32-bit number, low byte first
.const bcd = $fb                // five bytes, two digits in each, low byte first

* = $0810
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

// The ten digits in bcd to text, with spaces for the zeros in front
digits: {
    ldx #4
    ldy #0
    sty seen
next:
    lda bcd,x
    lsr
    lsr
    lsr
    lsr
    jsr one
    lda bcd,x
    and #15
    jsr one
    dex
    bpl next
    lda text+9                  // the number 0 is one digit, not ten spaces
    ora #'0'
    sta text+9
    rts
one:
    bne digit
    bit seen
    bmi digit
    lda #' '
    bne put
digit:
    ora #'0'
    dec seen                    // from now on zeros are digits
put:
    sta text,y
    iny
    rts
seen: .byte 0
}
digits_end:
text: .fill 10, 0

// ---- test: 230 numbers, compared with the assembler ----
.errorif bcd32_end - bcd32 != 58, "size"
.errorif digits_end - digits != 57, "size"
.const COUNT = 230
.const numbers = List().add(0, 1, 9, 10, 99, 100, 65535, 65536, 999999, 1000000, 16777216, 999999999, 1000000000, 2147483647, 2147483648, 4294967295)
.var r = 4711
.while (numbers.size() < COUNT) {
    .eval r = mod(r * 69069 + 12345, 4294967296)
    .eval numbers.add(floor(r / pow(10, mod(numbers.size(), 9))))
}
.function part(value, unit, size) .return mod(floor(value / unit), size)
.const row = $02
start:
    TestInit()
    lda #0
    sta row
loop:
    ldx row
    .for (var b = 0; b < 4; b++) {
        lda value + b * 256,x
        sta num + b
    }
    Timed(bcd32)
    ldx row
    .for (var b = 0; b < 5; b++) {
        lda want + b * 256,x
        cmp bcd + b
        Equal()
    }
    inc row
    lda row
    cmp #COUNT
    bne loop
    Cycles(2262, 2262)
    lda #0
    sta row
again:
    ldx row
    .for (var b = 0; b < 5; b++) {
        lda want + b * 256,x
        sta bcd + b
    }
    Timed(digits)
    ldx row
    .for (var b = 0; b < 10; b++) {
        lda string + b * 256,x
        cmp text + b
        Equal()
    }
    inc row
    lda row
    cmp #COUNT
    beq !+
    jmp again
!:  Cycles(432, 486)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
.align $100
value:  .for (var b = 0; b < 4; b++) .fill 256, part(numbers.get(mod(i, COUNT)), pow(256, b), 256)
want:   .for (var b = 0; b < 5; b++) .fill 256, part(numbers.get(mod(i, COUNT)), pow(100, b), 10) + 16 * part(numbers.get(mod(i, COUNT)), 10 * pow(100, b), 10)
string: .for (var b = 9; b >= 0; b--) .fill 256, b > 0 && numbers.get(mod(i, COUNT)) < pow(10, b) ? ' ' : '0' + part(numbers.get(mod(i, COUNT)), pow(10, b), 10)

#import "measure.asm"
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
