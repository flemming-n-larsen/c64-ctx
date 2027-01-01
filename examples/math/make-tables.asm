// Explained in math/make-tables.md: Make tables when the program starts: squares for multiplication, and a sine from its first quarter.
BasicUpstart2(start)
//! run: cycles=7000000

.const v = $fb                  // 16 bits

* = $0810
// The four tables of ../math/multiply.md, 2048 bytes: n * n / 4, and the same for n - 255
make_squares: {
    ldx #0
    stx v
    stx v+1
!:  txa                         // from n-1 to n the value grows by n / 2
    lsr
    clc
    adc v
    sta v
    sta squares_low,x
    bcc no1
    inc v+1
no1:
    lda v+1
    sta squares_high,x
    inx
    bne !-
!:  txa                         // the same for 256 to 511
    lsr
    ora #$80
    clc
    adc v
    sta v
    sta squares_low + $100,x
    bcc no2
    inc v+1
no2:
    lda v+1
    sta squares_high + $100,x
    inx
    bne !-
!:  txa                         // the other two: the same values, turned round and moved
    eor #$ff
    tay
    lda squares_low,x
    sta squares2_low,y
    lda squares_high,x
    sta squares2_high,y
    lda squares_low + 1,x
    sta squares2_low + $100,x
    lda squares_high + 1,x
    sta squares2_high + $100,x
    inx
    bne !-
    rts
}
make_squares_end:

// A whole sine of 256 steps, -127 to 127, from the first quarter. Byte 257 is 0 again.
make_sine: {
    ldx #128
    ldy #0
!:  lda quarter,y
    sta sine,y                  // up
    sta sine,x                  // and down again
    eor #$ff
    clc
    adc #1
    sta sine + 128,y            // the same below zero
    sta sine + 128,x
    dex
    iny
    cpy #65
    bne !-
    rts
}
make_sine_end:
quarter: .fill 65, round(127*sin(toRadians(i*360/256)))

// ---- test: compare with tables that the assembler made ----
.errorif make_squares_end - make_squares != 84, "size"
.errorif make_sine_end - make_sine != 31, "size"
start:
    TestInit()
    Timed(make_squares)
    Cycles(30467, 30467)
    Timed(make_sine)
    Cycles(2538, 2538)
    ldx #0
all:
    .for (var p = 0; p < 8; p++) {
        lda squares_low + p*$100,x
        cmp want + p*$100,x
        Equal()
    }
    lda sine,x
    cmp want_sine,x
    Equal()
    inx
    beq !+
    jmp all
!:  lda sine + 256
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
#import "measure.asm"
.align $100
want:
    .fill 512, <floor(i*i/4)
    .fill 512, >floor(i*i/4)
    .fill 512, <floor((i-255)*(i-255)/4)
    .fill 512, >floor((i-255)*(i-255)/4)
want_sine: .fill 256, round(127*sin(toRadians(i*360/256)))
.align $100
.label squares_low = *          // not in the file
.label squares_high = * + $200
.label squares2_low = * + $400
.label squares2_high = * + $600
.label sine = * + $800
