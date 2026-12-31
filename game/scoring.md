---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Keep a score in BCD, or count directly on the screen; cycles and display."
keywords: [score, BCD, decimal mode, points, digit counter]
---

## facts
- With decimal mode (`SED`), `ADC` adds two decimal digits per byte and carries correctly. The score is then easy to show: every half byte is a digit.
- A counter that only goes up by 1, 10 or 100 can live on the screen itself: add 1 to the digit, and when it passes "9", write "0" and go one digit to the left.
- Showing six digits takes longer than adding. Do it only when the score has changed.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `addscore` | score + points, six digits | `points`, two bytes | `score`, three bytes | 33 | 49 |
| `showscore` | write six digits | `score` | the screen | 32 | 126 |
| `countup` | add 1 to a digit on the screen | X = digit, 0 = first | the screen | 19 | 16–151 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

`countup` takes the fewest cycles when no digit passes "9", and the most when 099999 becomes 100000.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=12000000

.const SCREEN = $0400
.const DIGITS = SCREEN + 40

* = $0810
// Way 1: two digits in each byte (BCD). Add points, two bytes, to score, three bytes. Low byte first.
addscore: {
    php                         // keep the interrupt flag
    sei                         // decimal mode would reach the interrupt too
    sed
    clc
    lda score
    adc points
    sta score
    lda score+1
    adc points+1
    sta score+1
    lda score+2
    adc #0
    sta score+2
    cld
    plp
    rts
}
addscore_end:

// Write the six digits
showscore: {
    ldx #2
    ldy #0
!:  lda score,x
    lsr
    lsr
    lsr
    lsr
    ora #$30                    // screen code of the digit
    sta SCREEN,y
    iny
    lda score,x
    and #$0f
    ora #$30
    sta SCREEN,y
    iny
    dex
    bpl !-
    rts
}
showscore_end:
score:  .byte 0, 0, 0
points: .byte 0, 0

// Way 2: the digits on the screen are the counter. X = the digit to add 1 to, 0 = the first.
countup: {
!:  inc DIGITS,x
    lda DIGITS,x
    cmp #$3a                    // one more than "9"
    bne done
    lda #$30
    sta DIGITS,x
    dex
    bpl !-
done:
    rts
}
countup_end:

// ---- test ----
.const n = $02
.errorif addscore_end - addscore != 33, "size"
.errorif showscore_end - showscore != 32, "size"
.errorif countup_end - countup != 19, "size"

start:
    TestInit()
    ldx #5
    lda #$30
!:  sta DIGITS,x
    dex
    bpl !-
    lda #$25                    // 125 points, and 1 + 2 + 5 steps of the counter
    sta points
    lda #$01
    sta points+1
next:
    Timed(addscore)
    ldx #5
    jsr countup
    ldx #5
    jsr countup
    ldx #5
    jsr countup
    ldx #5
    jsr countup
    ldx #5
    jsr countup
    ldx #4
    jsr countup
    ldx #4
    jsr countup
    ldx #3
    jsr countup
    jsr showscore
    ldx #5                      // both ways show the same number
!:  lda SCREEN,x
    cmp DIGITS,x
    Equal()
    dex
    bpl !-
    lda score                   // until 1,000,000 is reached: 8000 times
    ora score+1
    ora score+2
    beq !+
    jmp next
!:  Cycles(49, 49)
    Timed(showscore)
    Cycles(126, 126)
    ldx #5                      // "000000" + 1, and "099999" + 1
    Timed(countup)
    lda #$39
    ldx #5
!:  sta DIGITS,x
    dex
    bne !-
    ldx #5
    Timed(countup)
    Cycles(16, 151)
    lda DIGITS
    cmp #$31
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- Decimal mode MUST be off again before anything else is calculated, and an interrupt MUST NOT come while it is on, unless it starts with `CLD`.
- `points` MUST be in BCD too: 125 points is `$25`, `$01`.
- Over 999,999 the score starts again from 0. Carry is lost here; it is set after the last `ADC`.
- The digits on the screen MUST be set to "0" (`$30`) first.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 8000 additions of 125 points, from 0 to 1,000,000. After each one, `showscore` and the counter on the screen must show the same number.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without decimal mode.

## links
- high scores: [hiscore.md](hiscore.md)
- binary numbers as text: [../algorithms/number-conversion.md](../algorithms/number-conversion.md)
- decimal mode in interrupts: [../optimization/secret-opcodes.md](../optimization/secret-opcodes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Scoring points](https://codebase64.net/doku.php?id=base:scoring_points) — CC BY-NC-SA 4.0. The code is this repository's own.
