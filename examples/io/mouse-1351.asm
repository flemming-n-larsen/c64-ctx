// Explained in io/mouse-1351.md: Read the 1351 mouse: choose the port, turn its counter into movement, and its two buttons.
BasicUpstart2(start)
//! run: cycles=9000000
//! port1: mouse

* = $0810
// Choose the port that the SID measures: A = $40 for port 1, $80 for port 2
selectport: {
    sta $dc00
    ldx #0                      // the value is only right after 1.6 milliseconds
!:  nop
    dex
    bne !-                      // 1791 cycles
    rts
}

// How far did the mouse move? A = new value of $D419 or $D41A, X = 0 for X and 1 for Y.
// Out: A = movement, -32 to 31
moved: {
    lsr                         // bits 1 to 6 are the position; bits 0 and 7 say nothing
    and #%00111111
    tay
    sec
    sbc last,x
    and #%00111111              // around the end of the counter
    cmp #%00100000
    bcc !+
    ora #%11000000              // more than half a round: backwards
!:  pha
    tya
    sta last,x
    pla
    rts
}
last:   .byte 0, 0

// ---- test ----
start:
    TestInit()
    ldy #0                      // every start with every movement, and any value in bits 0 and 7
all:
    sty from
    lda #-32
    sta by
movements:
    lda from
    sta last
    clc
    adc by
    asl
    and #%01111110
    sta value
    jsr test_random
    and #%10000001
    ora value
    ldx #0
    jsr moved
    cmp by
    Equal()
    inc by
    lda by
    cmp #32
    bne movements
    ldy from
    iny
    cpy #64
    bne all

    lda #$40                    // the mouse is in port 1
    jsr selectport
    lda $d419
    cmp #$ff
    bne !+
    Fail()
!:  lda $d41a
    cmp #$ff
    bne !+
    Fail()
!:  lda #$80                    // there is nothing in port 2
    jsr selectport
    lda $d419
    and $d41a
    cmp #$ff
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
from:   .byte 0
by:     .byte 0
value:  .byte 0

#import "measure.asm"
