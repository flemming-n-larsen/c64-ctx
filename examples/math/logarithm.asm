// Explained in math/logarithm.md: Rough products and ratios in at most 22 cycles, with two 256-byte logarithm tables.
BasicUpstart2(start)
//! run: cycles=30000000

* = $0810
// About A * X / 256, in A. Uses X.
mullog: {
    tay
    beq !+
    lda logs,x
    clc
    adc logs,y                  // no carry: the product is under 256, or X is 0
    bcc none
    tax
    lda powers,x
!:  rts
none:
    lda #0
    rts
}
mullog_end:

// About 256 * A / X, in A, for A < X. Uses X and Y.
divlog: {
    tay
    beq !+
    lda logs,y
    sec
    sbc logs,x
    bcs most                    // same logarithm: nearly 256
    tax
    lda powers,x
!:  rts
most:
    lda #255
    rts
}
divlog_end:

.align $100
logs:   .fill 256, i == 0 ? 0 : min(255, round(32 * log(i) / log(2)))
powers: .fill 256, round(pow(2, i / 32))

// ---- test ----
.const n = $02
.const m = $03
.const sum = $04
.const num = $06
.const rem = $08
.errorif mullog_end - mullog != 20, "size"
.errorif divlog_end - divlog != 20, "size"

start:
    TestInit()
    lda #0
    sta n
    sta m
    sta sum
    sta sum+1
all:                            // all pairs: 9 under to 5 over A * X / 256
    lda n
    ldx m
    Timed(mullog)
    sec
    sbc sum+1
    clc
    adc #9
    cmp #9+5+1
    Less()
    lda sum
    clc
    adc m
    sta sum
    bcc !+
    inc sum+1
!:  inc n
    bne all
    lda #0
    sta sum
    sta sum+1
    inc m
    bne all
    Cycles(5, 22)

    lda #1                      // all pairs n < m: 6 under to 8 over 256 * n / m
    sta m
ratio:
    lda #0
    sta n
    sta num                     // 256 * n / m by adding 256 for every n
    sta rem
    sta rem+1
one:
    lda n
    ldx m
    Timed(divlog)
    sec
    sbc num
    clc
    adc #6
    cmp #6+8+1
    Less()
    inc rem+1
away:
    lda rem
    cmp m
    lda rem+1
    sbc #0
    bcc ready
    lda rem
    sbc m
    sta rem
    bcs !+
    dec rem+1
!:  inc num
    jmp away
ready:
    inc n
    lda n
    cmp m
    bne one
    inc m
    bne ratio
    Cycles(5, 22)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
