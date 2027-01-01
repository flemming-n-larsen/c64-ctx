// Explained in io/color-ram.md: Color RAM at $D800: four bits per character, what a read gives, and a fast fill.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Give all 1000 characters the color in A
fillcolor: {
    ldx #250
!:  sta $d800 - 1,x
    sta $d800 + 249,x
    sta $d800 + 499,x
    sta $d800 + 749,x
    dex
    bne !-
    rts
}
fillcolor_end:

// Read the color of character X in the first 256. Only four bits are real.
getcolor: {
    lda $d800,x
    and #%00001111
    rts
}

// ---- test ----
start:
    TestInit()
    lda #$5e                    // the upper half is lost
    Timed(fillcolor)
    Cycles(6251, 6251)
    ldx #0
!:  jsr getcolor
    cmp #$0e
    Equal()
    lda $d800 + 744,x
    and #15
    cmp #$0e
    Equal()
    inx
    bne !-
    lda #$1b                    // picture on again
    sta $d011

    // the upper half of a read is the upper half of the byte the VIC-II reads
    ldy #$90
    jsr residue
    cmp #$90
    Equal()
    ldy #$30
    jsr residue
    cmp #$30
    Equal()

    lda #$34                    // I/O off: color RAM is gone too, this is normal RAM
    sta $01
    lda #$a7
    sta $d800
    cmp $d800
    Equal()
    lda #$37
    sta $01
    ldx #0
    jsr getcolor                // and the color is as before
    cmp #$0e
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
residue: {
    sty $3fff                   // read below the picture
    lda #$ff
!:  cmp $d012
    bne !-
    ldx #4
!:  dex
    bne !-
    lda $d800
    and #$f0
    rts
}

.errorif fillcolor_end - fillcolor != 18, "size"
#import "measure.asm"
