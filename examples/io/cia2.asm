// Explained in io/cia2.md: CIA 2: VIC bank, serial bus lines, user port and NMI, with two ways to change the bank.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// VIC bank A (0 to 3) through port A. The lines of the serial bus are kept.
setbank: {
    eor #3                      // the two bits count backwards
    sta bits
    lda $dd00
    and #%00111100
    ora bits: #0
    sta $dd00
    rts
}

// The same through the direction register: nothing is read or turned around, and $DD00 is free
// for a loader. Once before: bits 0 and 1 of $DD00 = 0.
setbank2: {
    ora #%00111100
    sta $dd02                   // an input gives 1, an output gives 0
    rts
}

// ---- test ----
start:
    sei
    lda $dd02                   // values after power on
    cmp #$3f
    Equal()
    lda $dd00                   // bank 0, and the KERNAL holds CLOCK down
    cmp #$97
    Equal()
    lda #$34                    // another byte at the end of every bank
    sta $01
    ldx #1
    stx $3fff
    inx
    stx $7fff
    inx
    stx $bfff
    inx
    stx $ffff
    lda #$37
    sta $01

    ldy #3
banks:
    tya
    jsr setbank
    jsr readbank
    dey
    bpl banks
    lda $dd00
    and #%00111100              // the other bits are as before
    cmp #%00010100
    Equal()

    lda $dd00
    and #%00111100
    sta $dd00
    ldy #3
banks2:
    tya
    jsr setbank2
    jsr readbank
    dey
    bpl banks2
    lda #1                      // the KERNAL reads and writes $dd00. The bank stays ...
    jsr setbank2
    lda $dd00
    ora #%00010000
    sta $dd00
    ldy #1
    jsr readbank
    lda #$3f                    // ... but the input was read as 1 and is now in the output
    sta $dd02
    lda $dd00
    and #3
    cmp #%00000010
    Equal()

    // serial bus: a 1 in the output pulls the line down, and the input then reads 0
    ldx #3
lines:
    lda out,x
    sta $dd00
    lda $dd00
    and #%11000000
    cmp in,x
    Equal()
    dex
    bpl lines
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
out:    .byte %00000111, %00010111, %00100111, %00110111        // none, CLOCK, DATA, both
in:     .byte %11000000, %10000000, %01000000, %00000000

// Below the picture the VIC reads $3fff of its bank. Without a cartridge the byte is seen at $de00.
readbank: {
    lda #$ff                    // line 255
!:  cmp $d012
    bne !-
    ldx #4
!:  dex
    bne !-
    ldx $de00
    dex
    sty now
    cpx now
    Equal()
    rts
}
now: .byte 0

#import "measure.asm"
