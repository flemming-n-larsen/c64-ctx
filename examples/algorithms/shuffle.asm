// Explained in algorithms/shuffle.md: Mix a list in random order: every number is there once, and all orders are equally likely.
BasicUpstart2(start)
//! run: cycles=32000000

.const COUNT = 64               // 2 to 256 things
.const mask = $fd
.const limit = $fe
.const FIRST_MASK = pow(2, ceil(log(COUNT)/log(2))) - 1   // 63 for 33 to 64 things

* = $0810
// Put the numbers 0 to COUNT-1 in table, in order
fill: {
    ldx #0
!:  txa
    sta table,x
    inx
    cpx #<COUNT
    bne !-
    rts
}
fill_end:

// Mix the table: each number is still there once
shuffle: {
    lda #FIRST_MASK
    sta mask
    ldx #COUNT - 1              // from the last place down
next:
    stx limit
again:
    jsr random                // a place from 0 to X, all equally often
    and mask
    cmp limit
    beq !+
    bcs again
!:  tay
    lda table,x                 // change the two
    pha
    lda table,y
    sta table,x
    pla
    sta table,y
    lda mask                    // a smaller mask when it is enough
    lsr
    dex
    beq done
    stx limit
    cmp limit
    bcc next
    sta mask
    bcs next
done:
    rts
}
shuffle_end:

// ---- random byte, from ../effects/rng.md: four bytes of state. X is kept ----
random: {
    inc x1
    clc
    lda x1: #$00
    eor c1: #$c2
    eor a1: #$11
    sta a1
    adc b1: #$37
    sta b1
    lsr
    eor a1
    adc c1
    sta c1
    rts
}

// ---- test: 2048 times. All numbers are there once, and number 5 comes equally often in all places ----
.errorif fill_end - fill != 12, "size"
.errorif shuffle_end - shuffle != 51, "size"
start:
    TestInit()
    Timed(fill)
    Cycles(897, 897)
    lda #0
    sta rounds
    lda #8
    sta rounds+1
all:
    jsr fill
    Timed(shuffle)
    ldx #COUNT - 1
    lda #0
!:  sta seen,x
    dex
    bpl !-
    ldx #COUNT - 1
!:  lda table,x
    cmp #COUNT
    Less()
    stx limit
    cmp #5
    bne other
    inc places,x
other:
    tax
    lda seen,x
    Equal()
    inc seen,x
    ldx limit
    dex
    bpl !-
    dec rounds
    bne all
    dec rounds+1
    bne all
    Cycles(7132, 9509)
    ldx #COUNT - 1              // 32 is the mean
!:  lda places,x
    sec
    sbc #12
    cmp #44
    Less()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
rounds: .word 0
table:  .fill 256, 0
seen:   .fill COUNT, 0
places: .fill COUNT, 0
#import "measure.asm"
