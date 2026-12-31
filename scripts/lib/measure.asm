// Test part of the tested routines in this repository. It is not needed to use a routine.
//
//   TestInit()              no interrupts, no picture (so no bad lines), start values
//   Timed(routine)          call the routine; A, X, Y and flags go in and come out unchanged;
//                           remembers the lowest and highest number of cycles, without JSR and RTS
//   Cycles(lowest,highest)  fail unless exactly these were measured since the last Cycles
//   Equal() Less()          fail unless the comparison before was equal / less (carry clear)
//   Fail()                  stop with a red border
//   jsr test_frame          green border, then wait for raster line 100
//   jsr test_random         A = next pseudo-random byte; X and Y are kept
#importonce

.macro TestInit() {
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #0
    sta $d011
    jsr test_line               // bad lines go on until the frame is over
    jsr test_line
    jsr test_reset
}
.macro Timed(routine) {
    pha
    lda #<routine
    sta test_target
    lda #>routine
    sta test_target+1
    pla
    jsr test_timed
}
.macro Cycles(lowest, highest) {
    lda test_low
    ldx test_low+1
    cmp #<lowest
    bne no
    cpx #>lowest
    bne no
    lda test_high
    ldx test_high+1
    cmp #<highest
    bne no
    cpx #>highest
    beq yes
no: jmp test_failed
yes:
    jsr test_reset
}
.macro Equal() {
    beq ok
    jmp test_failed
ok:
}
.macro Less() {
    bcc ok
    jmp test_failed
ok:
}
.macro Fail() {
    jmp test_failed
}

test_reset:
    lda #$ff
    sta test_low
    sta test_low+1
    sta $dd04
    sta $dd05
    lda #0
    sta test_high
    sta test_high+1
    rts

test_timed: {
    pha
    lda #%00011001              // CIA 2 timer A: load $ffff and start
    sta $dd0e
    pla
    jsr target: $ffff
    php
    pha
    lda #0
    sta $dd0e
    txa
    pha
    cld
    sec
    lda #<($ffff-27)            // 27 = the same call of a routine that is only RTS
    sbc $dd04
    tax
    lda #>($ffff-27)
    sbc $dd05
    sta now
    cpx test_low
    sbc test_low+1
    bcs !+
    stx test_low
    lda now
    sta test_low+1
!:  lda test_high
    stx now2
    cmp now2
    lda test_high+1
    sbc now
    bcs !+
    stx test_high
    lda now
    sta test_high+1
!:  pla
    tax
    pla
    plp
    rts
now:  .byte 0
now2: .byte 0
}
.label test_target = test_timed.target

test_failed:
    lda #2
    sta $d020
    jsr test_line
failed:
    jmp *-3

test_frame:
    lda #5
    sta $d020
test_line:
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
    rts

test_random: {
    inc x1                      // X ABC, see effects/rng.md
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
test_low:  .word 0
test_high: .word 0
