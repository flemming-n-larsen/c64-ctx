// Explained in display-modes/ecm.md: Four new backgrounds in every row: 100 in one picture, with text that stays still.
BasicUpstart2(start)
//! run: cycles=5000000

* = $0810
start:
    sei
    lda #$35
    sta $01
    ldx #0
clear:
    lda #$20
    .for (var p = 0; p < 4; p++) sta $0400 + p * 250,x
    lda #WHITE
    .for (var p = 0; p < 4; p++) sta $d800 + p * 250,x
    inx
    bne clear
    ldx #39                     // the same row 25 times: four words on four backgrounds
words:
    lda text,x
    ora back,x
    .for (var row = 0; row < 25; row++) sta $0400 + row * 40,x
    lda #BLACK                  // black letters on the light rows
    .for (var row = 6; row < 19; row++) sta $d800 + row * 40,x
    dex
    bmi !+
    jmp words
!:  lda #BLACK
    sta $d020
    lda #$5b                    // ECM on
    sta $d011
    lda #$c8
    sta $d016
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #0
    sta row
    lda #49
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *                       // an interrupt here starts at most 2 cycles late

// Before each row: in its last line but one, wait for the right border, then change all four
.align $100
irq: {
    pha
    txa
    pha
    tya
    pha
    ldx row
    lda color3,x
    sta fourth+1
    lda color0,x
    ldy color1,x
    pha
    lda color2,x
    tax
    pla
    bit $ea                     // until the last dot of the line has been drawn
    nop
first:                          //! pal: line=49-241 cycle=60-62 hits>=1000
    sta $d021                   // the left end of the row comes first
    sty $d022
    stx $d023
fourth:
    lda #0
    sta $d024
last:                           //! pal: line=50-242 cycle=15-17 hits>=1000
    ldx row
    inx
    cpx #25
    bne !+
    ldx #0
    dec frames
    bne !+
shown:                          //! pal: line=242 hits>=1
                                //! image: pal=f8cd2cbfa98231ed
                                //! picture: images/ecm-rows.png
    nop
!:  stx row
    lda lines,x
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti
}
row:    .byte 0
frames: .byte 20
lines:  .fill 25, 49 + i * 8
.const ramps = List().add(List().add(0, 9, 2, 8, 10, 15, 7), List().add(0, 6, 4, 14, 3, 13, 1), List().add(0, 11, 5, 12, 3, 13, 1), List().add(0, 9, 11, 8, 12, 10, 15))
.function Ramp(which, row) {    // dark at the top and at the bottom
    .return ramps.get(which).get(min(6, floor((12 - abs(row - 12)) / 2)))
}
color0: .fill 25, Ramp(0, i)
color1: .fill 25, Ramp(1, i)
color2: .fill 25, Ramp(2, i)
color3: .fill 25, Ramp(3, i)
text:
    .encoding "screencode_upper"
    .text "  FIRE       ICE      FOREST    STONE   "
back:
    .fill 40, floor(i / 10) * 64    // bits 6 and 7 choose the background
