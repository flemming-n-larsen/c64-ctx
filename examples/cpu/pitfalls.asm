// Explained in cpu/pitfalls.md: Small mistakes in 6502 code that no assembler finds, each next to the code that works.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Each pair: the way that looks right, and the way that is right.

// 16 bit: INC does not change the carry, so the high byte is asked with BNE
step_wrong: {
    inc number
    bcc !+
    inc number+1
!:  rts
}
step_right: {
    inc number
    bne !+
    inc number+1
!:  rts
}

// ADC adds the carry that happens to be there
add_wrong: {
    adc #10
    rts
}
add_right: {
    clc
    adc #10
    rts
}

// LDA changes Z: the result of DEX is lost
loop_wrong: {
    ldx #5
    ldy #0
!:  iny
    dex
    lda #1                      // Z clear: the loop would never end
    cpy #20                     // (stopped here for the test)
    bcs !+
    lda #1
    bne !-
!:  rts
}
loop_right: {
    ldx #5
    ldy #0
!:  iny
    lda #1                      // first the work ...
    dex                         // ... then the counter, right before the branch
    bne !-
    rts
}

// BPL ends a loop at once when it starts above 128
clear_wrong: {
    ldy #0
    ldx #199
!:  iny
    dex
    bpl !-
    rts
}
clear_right: {
    ldy #0
    ldx #200
!:  iny                         // the address is then base - 1,x
    dex
    bne !-
    rts
}

// Signed numbers: CMP and BCC or BMI are not enough. Is A smaller than B? N set = yes
.const B = $7f
signed_wrong: {
    cmp #B
    php
    pla
    rts
}
signed_right: {
    sec
    sbc #B
    bvc !+
    eor #$80                    // turn the sign around after an overflow
!:  php
    pla
    rts
}

number: .word 0

// ---- test ----
.macro Number(value) {
    lda #<value
    sta number
    lda #>value
    sta number+1
}
.macro Is(value) {
    lda number
    cmp #<value
    Equal()
    lda number+1
    cmp #>value
    Equal()
}
start:
    sei
    Number($12ff)
    clc
    jsr step_wrong
    Is($1200)                   // wrong: the high byte stands still
    Number($12ff)
    jsr step_right
    Is($1300)

    sec
    lda #5
    jsr add_wrong
    cmp #16                     // one too much
    Equal()
    sec
    lda #5
    jsr add_right
    cmp #15
    Equal()

    jsr loop_wrong
    cpy #20
    Equal()
    jsr loop_right
    cpy #5
    Equal()

    jsr clear_wrong
    cpy #1                      // one round instead of 200
    Equal()
    jsr clear_right
    cpy #200
    Equal()

    lda #$80                    // -128 is smaller than 127
    jsr signed_wrong
    and #$80
    Equal()                     // N clear: "not smaller"
    lda #$80
    jsr signed_right
    and #$80
    cmp #$80
    Equal()

    lda #$a9                    // LDA 5 reads from address 5, LDA #5 is the number
    sta $05
    lda 5
    cmp #$a9
    Equal()
    lda #5
    cmp $05
    beq bad

    lda #$42                    // STA changes no flag, LDA and PLA do
    sta number
    ldx #0
    sta number
    Equal()
    lda #1
    pha
    lda #0
    pla
    beq bad

    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
bad:
    Fail()

#import "measure.asm"
