// Explained in effects/credits.md: Text that scrolls up over the whole screen with $D011, one pixel per frame, one screen.
// Text that scrolls up over the whole screen, one pixel per frame.
BasicUpstart2(start)
//! run: cycles=12000000

.const SCREEN = $0400
.const fine = $fb
.const from = $fc                       // the next line of the text

* = $0810
start:
    sei
    ldx #0
!:  lda #' '
    .for (var p = 0; p < 4; p++) sta SCREEN + p*250,x
    lda #1
    .for (var p = 0; p < 4; p++) sta $d800 + p*250,x
    inx
    cpx #250
    bne !-
    lda #0
    sta $d020
    sta $d021
    lda #7
    sta fine
    lda #<text
    sta from
    lda #>text
    sta from+1
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #250
    sta $d012
    lda #$17                            // 24 rows, YSCROLL 7
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                                    //! pal: line=250 hits>=100
    asl $d019
    dec fine
    bmi row
    jsr write
    jmp $ea81
row:
    lda #7                              // 8 pixels: everything goes one row up
    sta fine
    jsr write
    .for (var part = 0; part < 4; part++) {     // from the top, 6 rows at a time
        ldx #39
!:      .for (var r = part*6; r < part*6 + 6; r++) {
            lda SCREEN + r*40 + 40,x
            sta SCREEN + r*40,x
        }
        dex
        bpl !-
    }
    ldy #39                             // the new row is hidden by the border now
!:  lda (from),y
    sta SCREEN + 24*40,y
    dey
    bpl !-
moved:                                  //! picture: images/credits.png cycles=8000000
                                        //! pal: line=104-105 hits>=20
    lda from
    clc
    adc #40
    sta from
    bcc !+
    inc from+1
!:  lda from
    cmp #<text_end
    lda from+1
    sbc #>text_end
    bcc !+
    lda #<text                          // start again
    sta from
    lda #>text
    sta from+1
!:  jmp $ea81
write:                                  // after line 247, so no bad line is made or lost
    lda fine
    ora #$10
    sta $d011
    rts

.encoding "screencode_upper"
.macro Line(s) {
    .fill floor((40 - s.size()) / 2), ' '
    .text s
    .fill 40 - s.size() - floor((40 - s.size()) / 2), ' '
}
text:
    Line("A GAME BY")
    Line("")
    Line("NOBODY IN PARTICULAR")
    Line("")
    Line("")
    Line("GRAPHICS")
    Line("")
    Line("SOMEBODY WITH A JOYSTICK")
    Line("")
    Line("")
    Line("MUSIC")
    Line("")
    Line("THREE VOICES AND A FILTER")
    Line("")
    Line("")
    Line("TESTING")
    Line("")
    Line("A CAT ON THE KEYBOARD")
    Line("")
    Line("")
    Line("THANK YOU FOR PLAYING")
    Line("")
    Line("* * *")
    Line("")
    Line("")
    Line("")
    Line("")
text_end:
