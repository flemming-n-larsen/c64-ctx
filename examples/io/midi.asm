// Explained in io/midi.md: Send and receive MIDI with a Passport cartridge: registers and three short routines.
BasicUpstart2(start)
//! run: cycles=9000000
//! midi: passport

.const CONTROL = $de08          // write: control, read: status
.const DATA    = $de09

* = $0810
// Once at the start
initmidi: {
    lda #$13                    // reset. This must come first.
    sta CONTROL
    lda #$11                    // 8 bits, clock divided by 16, no interrupts
    sta CONTROL
    rts
}

// Send the byte in A. X and Y are kept.
send: {
    pha
!:  lda CONTROL                 // bit 1: ready for the next byte
    and #%00000010
    beq !-
    pla
    sta DATA
    rts
}

// Get a byte. Carry set: it is in A. Carry clear: nothing has come.
receive: {
    lda CONTROL                 // bit 0: a byte has come
    lsr
    bcc !+
    lda DATA
    sec
!:  rts
}

// Play note X on channel 1 with the force Y
noteon: {
    lda #$90
    jsr send
    txa
    jsr send
    tya
    jmp send
}

// ---- test ----
start:
    TestInit()
    jsr initmidi
    lda CONTROL                 // ready to send, nothing received
    and #%00000011
    cmp #%00000010
    Equal()
    ldx #60                     // the middle C
    ldy #100
    jsr noteon
    cpx #60
    Equal()
    cpy #100
    Equal()
    jsr receive                 // no instrument: nothing comes
    bcc !+
    Fail()
!:  jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
