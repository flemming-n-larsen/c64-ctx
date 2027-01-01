// Explained in toolchains/self-testing.md: A program that tests a routine with every input and shows the result in the border.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
// A / 10: the result in X, the rest in A
divide_10: {
    ldx #$ff
    sec
!:  inx
    sbc #10
    bcs !-
    adc #10
    rts
}

// ---- test ----
start:
    ldy #0                      // the number to divide: every value from 0 to 255
next:
    tya
    jsr divide_10
    cpx tens                    // compare with the right answer
    bne bad
    cmp ones
    bne bad
    inc ones                    // the right answer for the next number, found by counting
    lda ones
    cmp #10
    bne !+
    lda #0
    sta ones
    inc tens
!:  iny
    bne next
good:
    lda #5                      // green
    sta $d020
    lda #0                      // for VICE: exit code 0
    sta $d7ff
passed:                         //! pal: line=0-311 hits>=1000
    jmp passed
bad:                            // Y = the number that went wrong
    lda #2                      // red
    sta $d020
    lda #1                      // for VICE: exit code 1
    sta $d7ff
    jmp *
tens: .byte 0
ones: .byte 0
