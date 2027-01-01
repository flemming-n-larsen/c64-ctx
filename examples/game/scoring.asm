// Explained in game/scoring.md: Keep a score in BCD, or count directly on the screen; cycles and display.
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
