// Explained in tasks/print-to-screen.md: Write text with `CHROUT`, set the cursor with `PLOT`, or write to the screen directly.
BasicUpstart2(start)
//! run: cycles=9000000

.const CHROUT = $ffd2
.const PLOT   = $fff0

* = $0810
start:
    lda #6                      // blue screen and border
    sta $d020
    sta $d021
// Text through the KERNAL: PETSCII, with codes for color, position and reverse
    ldx #0
!:  lda petscii,x
    beq !+
    jsr CHROUT
    inx
    bne !-
!:
// Row and column first
    clc                         // carry clear = set the cursor
    ldx #12                     // row
    ldy #14                     // column
    jsr PLOT
    lda #'*'
    jsr CHROUT

// Text straight to the screen: screen codes, and a color for every character
    ldx #direct_end - direct - 1
!:  lda direct,x
    sta $0400 + 20 * 40 + 4,x
    lda #7                      // yellow
    sta $d800 + 20 * 40 + 4,x
    dex
    bpl !-
    sei                         // the picture is ready
wait:
    lda #251
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! image: pal=5d97b6cd641c135d
                                //! picture: images/print-to-screen.png
    lda $d012
!:  cmp $d012
    beq !-
    jmp wait

.encoding "petscii_upper"
petscii:
    .byte 147                   // clear the screen
    .byte 5                     // white
    .text "TEXT WITH CHROUT"
    .byte 13, 13                // two new lines
    .byte 28                    // red
    .text "RED "
    .byte 18                    // reverse on
    .text "REVERSE"
    .byte 146                   // reverse off
    .byte 158                   // yellow
    .byte 0                     // end
.encoding "screencode_upper"
direct: .text "SCREEN CODES, WRITTEN DIRECTLY"
direct_end:
