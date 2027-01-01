// Explained in effects/scrolltext.md: One-line text scroller: smooth x-scroll in $D016 plus moving the text, tested code.
// One-row text scroller, one pixel per frame, rest of the screen stands still.
BasicUpstart2(start)
//! run: cycles=8000000

.const ROW  = 12
.const LINE = 51 + ROW*8 - 2    // two lines above the row
.const TEXT = $0400 + ROW*40
.const fine = $07f0

* = $0810
start:
    sei
    ldx #39
    lda #$20
!:  sta TEXT,x
    dex
    bpl !-
    lda #7
    sta fine
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

irq:                            //! pal: line=145 hits>=100
    asl $d019
    lda $d012                   // write in the border, not inside the last line above
!:  cmp $d012
    beq !-
    lda fine                    // 38 columns and x-scroll 0-7
    sta $d016
    lda #LINE + 10              // first line below the row
!:  cmp $d012
    bne !-
    lda #$c8                    // 40 columns, x-scroll 0
    sta $d016
finished:                       //! pal: line=155 hits>=100
                                //! picture: images/scrolltext-1.png cycles=8000000
                                //! picture: images/scrolltext-2.png cycles=8080000
    dec fine
    bpl done
    lda #7                      // 8 pixels done: move the text one column
    sta fine
    ldx #0
!:  lda TEXT+1,x
    sta TEXT,x
    inx
    cpx #39
    bne !-
next:
    ldx #0
    lda message,x
    bne !+
    sta next+1                  // end of the text: start again
    lda message
!:  sta TEXT+39
    inc next+1
done:
    jmp $ea81

    .encoding "screencode_upper"
message:
    .text "A SCROLLER MOVES THE PICTURE WITH $D016 AND THE TEXT WITH THE CPU.   "
    .byte 0
