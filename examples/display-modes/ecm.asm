// Explained in display-modes/ecm.md: Extended Color Mode: a choice of four backgrounds for every character, with tested code.
// Extended color mode: the same words on four backgrounds, chosen by bits 6-7 of the screen code.
BasicUpstart2(start)
//! run: cycles=5000000

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                        // clear the screen; white letters
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #15
copy:
    lda text,x
    sta $0400 + 5*40 + 12,x         // codes 0-63: background $d021
    ora #%01000000
    sta $0400 + 9*40 + 12,x         // codes 64-127: $d022
    eor #%11000000
    sta $0400 + 13*40 + 12,x        // codes 128-191: $d023
    ora #%11000000
    sta $0400 + 17*40 + 12,x        // codes 192-255: $d024
    dex
    bpl copy
    lda #6
    sta $d021
    lda #2
    sta $d022
    lda #5
    sta $d023
    lda #11
    sta $d024
    lda #0
    sta $d020
    lda #$5b                        // ECM on, bitmap off
    sta $d011
    lda #$c8                        // multicolor off
    sta $d016
wait:
    lda $d012                       // one complete picture in the new mode
    bne wait
    lda $d011
    bmi wait
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
shown:                          //! pal: line=0 hits>=1
                                //! image: pal=ce778c2fbadb161e
                                //! picture: images/ecm.png
    nop
    jmp *
text:
    .encoding "screencode_upper"
    .text " COMMODORE  64  "
