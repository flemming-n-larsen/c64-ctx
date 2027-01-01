// Explained in sid/model-detect.md: Find out in 34 bytes if the SID is a 6581 or an 8580.
BasicUpstart2(start)
//! run: cycles=12000000 sid=6581,8580

* = $0810
// Carry set: 6581. Carry clear: 8580. Uses voice 3, without a sound.
detect: {
    sei
!:  lda $d011                   // lines 256-311 have no bad lines
    bpl !-
    lda #$ff
    sta $d412                   // TEST: the oscillator stands at 0
    sta $d40e                   // highest frequency
    sta $d40f
    ldx #%00100000              // sawtooth
    stx $d412                   // it runs
    lda $d41b                   // 3 on a 6581. An 8580 is one cycle later: 2
    ldx #0
    stx $d412
    cli
    lsr
    rts
}
detect_end:
.errorif detect_end - detect != 33, "size"

// ---- test: 256 times the same answer, then show it ----
start:
    ldx #0
    stx different
    jsr detect
    ror first                   // bit 7 = answer
again:
    txa
    pha
    tay                         // start at another place in the frame
!:  dey
    bne !-
    jsr detect
    ror
    eor first
    and #$80
    ora different
    sta different
    pla
    tax
    inx
    bne again
    lda different
    bne wrong
    lda #$93
    jsr $ffd2
    ldy #0
    bit first
    bmi !+
    ldy #5
!:  lda names,y
    beq !+
    jsr $ffd2
    iny
    bne !-
!:  lda #$1b
    sta $d011
    sei
    lda #100
!:  cmp $d012
    bne !-
!:  cmp $d012
    beq !-
    jsr line
    jsr line
passed:                         //! image: pal=f4d10950c393d79b sid=6581
                                //! image: pal=f8d56db23a02182d sid=8580
                                //! pal: line=100 hits>=1
    jsr line
    jmp passed
wrong:
    inc $d020
    jmp wrong
line:
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
    rts
first: .byte 0
different: .byte 0
names: .text "6581" ; .byte 0 ; .text "8580" ; .byte 0
