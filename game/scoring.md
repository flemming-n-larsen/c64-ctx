---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Keep a score in BCD, or count directly on the screen; cycles and display."
keywords: [score, BCD, decimal mode, points, digit counter]
---

# Count and show a score
Two ways to keep a score of six digits: as decimal numbers in memory that you write to the screen, or as digits that count directly on the screen.

## facts
- In decimal mode (`SED`), `ADC` adds two decimal digits per byte and carries correctly. This form is called BCD. The score is then easy to show, because every half byte is a digit.
- A counter that only goes up by 1, 10 or 100 can live on the screen itself. Add 1 to the digit. When it passes "9", write "0" and go one digit to the left.
- It takes longer to show six digits than to add points, so only do it when the score has changed.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `addscore` | score + points, six digits | `points`, two bytes | `score`, three bytes | 33 | 49 |
| `showscore` | write six digits | `score` | the screen | 32 | 126 |
| `countup` | add 1 to a digit on the screen | X = digit, 0 = first | the screen | 19 | 16–151 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

`countup` takes the fewest cycles when no digit passes "9", and the most when 099999 becomes 100000.

## examples
The whole program: [../examples/game/scoring.asm](../examples/game/scoring.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- You MUST switch decimal mode off again before you calculate anything else. An interrupt MUST NOT come while it is on, unless the interrupt routine starts with `CLD`.
- `points` MUST be in BCD too: 125 points is `$25`, `$01`.
- Above 999,999 the score starts again from 0. Carry is set after the last `ADC` when this happens, but this routine loses it.
- Before you use `countup`, you MUST set the digits on the screen to "0" (`$30`).

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The program adds 125 points 8000 times, from 0 to 1,000,000. After each addition, `showscore` and the counter on the screen must show the same number.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without decimal mode fails the test, as it should.

## links
- high scores: [hiscore.md](hiscore.md)
- binary numbers as text: [../algorithms/number-conversion.md](../algorithms/number-conversion.md)
- decimal mode in interrupts: [../optimization/secret-opcodes.md](../optimization/secret-opcodes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [Scoring points](https://codebase64.net/doku.php?id=base:scoring_points), by Achim — CC BY-NC-SA 4.0. The code is this repository's own.
