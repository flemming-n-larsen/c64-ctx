// Explained in io/processor-port.md: The port of the 6510 at $00 and $01: memory banking, tape recorder and unused bits.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Borrow the RAM under the I/O chips. $01 is $35 before and after: no register is used.
underio: {
    dec $01                     // $34: RAM everywhere
    sta $d020                   // goes to the RAM, not to the border
    inc $01                     // $35: the chips are back
    rts
}

// ---- test ----
start:
    lda $00                     // the values after power on
    cmp #$2f
    Equal()
    lda $01
    cmp #$37
    Equal()
    sei

    lda #$35
    sta $01
    lda #2                      // red border
    sta $d020
    lda #$5a
    jsr underio
    ldx $01
    cpx #$35
    Equal()
    lda $d020                   // the border is still red
    and #15
    cmp #2
    Equal()
    lda #$34
    sta $01
    lda $d020                   // and the byte is in the RAM
    cmp #$5a
    Equal()

    lda #$30                    // all RAM
    sta $01
    lda #0                      // all bits input: the three banking lines go high by themselves
    sta $00
    lda $a000
    cmp #$94                    // BASIC ROM
    Equal()
    lda $e000
    cmp #$85                    // KERNAL ROM
    Equal()
    lda $01
    and #%00010111              // no key on the tape recorder is down: bit 4 is 1
    cmp #%00010111
    Equal()
    lda #$37
    sta $01
    lda #$2f
    sta $00

    lda #$ff                    // bits 6 and 7 have no pin. Charge them as outputs,
    sta $00
    lda #$f7
    sta $01
    lda #$2f                    // then read them as inputs
    sta $00
    lda $01
    and #$c0
    cmp #$c0                    // they still hold the old value
    Equal()
    ldx #30                     // after 30 frames it is gone
!:  jsr test_line
    dex
    bne !-
    lda $01
    and #$c0
    Equal()
    lda #$37
    sta $01
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
