// Explained in sid/samples-volume-table.md: Measure how far each of the 256 values of $D418 moves the sound.
// Record it, then make the table with volume-levels.py. It takes 8 seconds.
BasicUpstart2(start)
//! run: cycles=12000000 sid=6581,8580

.const HOLD = 2048              // cycles for each level

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda #0
    sta $d011                   // no picture, so no bad lines
    jsr voices
    lda #<HOLD - 1
    sta $dd04
    lda #>HOLD - 1
    sta $dd05
    lda #$11
    sta $dd0e
    ldx #100                    // silence
!:  jsr hold
    dex
    bne !-
    ldy #15                     // a mark: the script looks for it
    jsr level
    ldx #20
!:  jsr hold
    dex
    bne !-
all:
    ldx #6                      // each value six times, and 0 in between
!:  ldy value
    jsr level
    dex
    bne !-
    inc value
    bne all
    lda #5
    sta $d020
wait:
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=100 hits>=10
    jmp wait
value: .byte 0

level:
    sty $d418
    jsr hold
    lda #0
    sta $d418
hold:
    lda $dd0d
    and #1
    beq hold
    rts

// All three voices stand still at full level. The first two go through the open filter.
voices: {
    ldx #24
    lda #0
!:  sta $d400,x
    dex
    bpl !-
    lda #$ff
    sta $d415
    sta $d416
    sta $d406                   // sustain 15
    sta $d40d
    sta $d414
    lda #%00000011
    sta $d417
    lda #%01001001              // pulse, TEST, GATE
    sta $d404
    sta $d40b
    sta $d412
    rts
}
