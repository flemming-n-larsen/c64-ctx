// Explained in kernal/serial-bus.md: Talk to a drive directly: find it, send commands, read answers, write to its memory.
BasicUpstart2(start)
//! run: cycles=8000000
//! disk: empty

.const SECOND = $ff93
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const CIOUT  = $ffa8
.const UNTLK  = $ffab
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const TALK   = $ffb4
.const STATUS = $90

* = $0810
// Is there a drive with number A? Carry clear = yes.
finddevice: {
    ldx #0
    stx STATUS
    jsr LISTEN
    lda #$6f                    // channel 15
    jsr SECOND
    jsr UNLSN
    lda STATUS                  // bit 7: no answer
    asl
    rts
}

// Send the command at X/Y with A bytes to drive 8
command: {
    stx from
    sty from+1
    sta length
    lda #0
    sta STATUS
    lda #8
    jsr LISTEN
    lda #$6f                    // $60 + channel 15
    jsr SECOND
    ldx #0
!:  lda from: $ffff,x
    jsr CIOUT                   // X and Y are kept
    inx
    cpx length: #0
    bne !-
    jmp UNLSN                   // the drive now does the command
}

// Read the answer of channel 15 from drive 8 into answer. Out: X = number of bytes
getanswer: {
    lda #0
    sta STATUS
    lda #8
    jsr TALK
    lda #$6f
    jsr TKSA
    ldx #0
!:  jsr ACPTR
    sta answer,x
    inx
    lda STATUS                  // bit 6: that was the last byte
    beq !-
    jmp UNTLK
}
answer: .fill 40, 0

.encoding "petscii_upper"
mwrite: .text "M-W"             // write to the memory of the drive: address, number, bytes
        .byte $00, $05, 4, $11, $22, $33, $44
mwrite_end:
mread:  .text "M-R"             // read from the memory of the drive: address, number
        .byte $00, $05, 4
mread_end:
init:   .text "I"
init_end:

// ---- test ----
start:
    lda #8
    jsr finddevice
    Less()
    lda #9                      // there is no drive 9
    jsr finddevice
    bcs !+
    Fail()
!:
    jsr getanswer               // after power on the drive tells its name: 73
    lda answer
    cmp #'7'
    Equal()
    lda answer+1
    cmp #'3'
    Equal()

    lda #init_end - init
    ldx #<init
    ldy #>init
    jsr command
    jsr getanswer
    ldx #ok_end - ok - 1
!:  lda answer,x
    cmp ok,x
    Equal()
    dex
    bpl !-

    lda #mwrite_end - mwrite
    ldx #<mwrite
    ldy #>mwrite
    jsr command
    lda #mread_end - mread
    ldx #<mread
    ldy #>mread
    jsr command
    jsr getanswer
    ldx #3
!:  lda answer,x
    cmp mwrite+6,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
ok:     .text "00, OK,00,00"
ok_end:

#import "measure.asm"
