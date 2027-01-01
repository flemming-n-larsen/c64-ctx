// Explained in toolchains/self-testing.md: Shows how long a routine takes, as a stripe in the border.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
start:
    sei                         // no interrupt in the middle of the routine
loop:
    lda #100                    // in the picture
    jsr wait
    inc $d020                   // another color
    jsr routine
    dec $d020                   // and back
first:                          //! pal: line=126 hits>=100
    lda #251                    // below the picture
    jsr wait
    inc $d020
    jsr routine
    dec $d020
second:                         //! pal: line=275 hits>=100
                                //! picture: images/self-testing-stripes.png
    jmp loop
wait:
    cmp $d012
    bne wait
    rts

routine: {                      // the same work both times
    ldx #150
!:  inc $02
    dex
    bne !-
    rts
}
