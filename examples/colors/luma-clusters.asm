// Explained in colors/luma-clusters.md: The 9 brightness levels of the 16 colors (5 on 6569R1), and a tested fade table.
// All 16 colors in order of brightness, and four fade steps below.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    tax
!:  lda #$20                    // clear the screen
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    ldx #15
column:
    ldy order,x
    .for (var step = 0; step < 5; step++) {
        txa                     // X is kept in the stack while it is an index
        pha
        asl                     // two characters for each color
        tax
        tya
        .for (var r = 0; r < 4; r++) {
            sta $d804 + (step*5 + r)*40,x
            sta $d805 + (step*5 + r)*40,x
        }
        lda #$a0                // solid block
        .for (var r = 0; r < 4; r++) {
            sta $0404 + (step*5 + r)*40,x
            sta $0405 + (step*5 + r)*40,x
        }
        pla
        tax
        lda darker,y            // one step darker
        tay
    }
    dex
    bmi frame
    jmp column
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=4ef5a5b5898136b0
                                //! picture: images/luma-fade.png
    nop
!:  lda $d012
    cmp #252
    beq !-
    jmp frame

order:                          // dark to bright
    .byte 0, 6, 9, 2, 11, 4, 8, 12, 14, 5, 10, 3, 15, 7, 13, 1
darker:                         // the next color in a fade, for colors 0-15
    .byte 0, 15, 9, 5, 2, 12, 0, 8, 2, 0, 2, 0, 11, 5, 6, 12
