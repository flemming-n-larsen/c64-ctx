// Explained in math/sqrt.md: Square root of a 16-bit number, rounded down, in 268-348 cycles without big tables.
BasicUpstart2(start)
//! run: cycles=39000000

.const num = $fb                // 16-bit number, low byte first; is changed
.const tmp = $fd

* = $0810
// Y = square root of num, rounded down
sqrt16: {
    ldy #0
    ldx #7
    clc
next:
    tya
    ora bits-1,x
    sta tmp
    lda num+1
    bcs take
    cmp tmp
    bcc !+
take:
    sbc tmp
    sta num+1
    tya
    ora bits,x
    tay
!:  asl num
    rol num+1
    dex
    bne next
    bcs up                      // the last bit
    sty tmp
    lda num
    cmp #$80
    lda num+1
    sbc tmp
    bcc !+
up: iny
!:  rts
bits: .byte 1, 2, 4, 8, 16, 32, 64, 128
}
sqrt16_end:

// ---- test: all 65536 numbers ----
.const n = $02
.const root = $04
.const left = $05               // numbers left with this root: 2 * root + 1
.errorif sqrt16_end - sqrt16 != 59, "size"

start:
    TestInit()
    lda #0
    sta n
    sta n+1
    sta root
    sta left+1
    lda #1
    sta left
all:
    lda n
    sta num
    lda n+1
    sta num+1
    Timed(sqrt16)
    cpy root
    Equal()
    lda left
    bne !+
    dec left+1
!:  dec left
    lda left
    ora left+1
    bne !+
    inc root
    lda root
    sec
    rol
    sta left
    lda #0
    rol
    sta left+1
!:  inc n
    bne all
    inc n+1
    bne all
    Cycles(268, 348)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
