// Explained in music/pal-ntsc-playback.md: Play a PAL tune at the right speed on NTSC, and the other way round.
BasicUpstart2(start)
//! run: cycles=25000000

.const PAL = 985248             // cycles per second
.const NTSC = 1022727
.const PAL_FRAME = 312 * 63
.const NTSC_FRAME = 263 * 65

* = $0810
// Cycles between two calls, minus 1: how long a frame of the tune's own system is, on this one
.function Timer(frame, clock, here) .return round(frame * here / clock) - 1
timer_low:  .byte <Timer(PAL_FRAME, PAL, PAL), <Timer(PAL_FRAME, PAL, NTSC)
            .byte <Timer(NTSC_FRAME, NTSC, PAL), <Timer(NTSC_FRAME, NTSC, NTSC)
timer_high: .byte >Timer(PAL_FRAME, PAL, PAL), >Timer(PAL_FRAME, PAL, NTSC)
            .byte >Timer(NTSC_FRAME, NTSC, PAL), >Timer(NTSC_FRAME, NTSC, NTSC)

// X = 0: a PAL tune. X = 2: an NTSC tune.
start_music: {
    sei
    jsr system                  // carry: this is NTSC
    bcc !+
    inx
!:  lda timer_low,x
    sta $dc04
    lda timer_high,x
    sta $dc05
    lda #%10000001              // CIA 1 timer A makes the interrupt
    sta $dc0d
    lda #%00010001
    sta $dc0e
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    cli
    rts
}
irq:
    jsr play
    lda $dc0d                   // this interrupt is handled
    jmp $ea81

// Carry set: 262 or 263 lines, NTSC. Carry clear: 312 lines, PAL.
system: {
!:  bit $d011                   // wait for line 256
    bpl !-
!:  lda $d012
    bit $d011
    bpl !+                      // line 0
    tay
    jmp !-
!:  cpy #20                     // the last line: 261, 262 or 311
    lda #0
    rol
    eor #1
    lsr
    rts
}

// ---- test: count the calls in 512 frames ----
.const mode = $02
play:
    inc calls
    bne !+
    inc calls+1
!:  rts
calls: .word 0

start:
    lda #0
    sta mode
both:
    ldx mode
    jsr start_music
    jsr line
    sei
    lda #0
    sta calls
    sta calls+1
    cli
    ldx #0
!:  jsr line
    jsr line
    dex
    bne !-
    sei
    jsr system
    lda mode
    adc #0
    tax
    lda calls
    sec
    sbc right_low,x
    tay
    lda calls+1
    sbc right_high,x
    bne wrong
    cpy #2                      // the right number, or one more
    bcs wrong
    lda mode
    eor #2
    sta mode
    bne both
    lda #GREEN
    sta $d020
!:  jsr line
passed:                         //! pal: line=101 hits>=1
                                //! ntsc: line=101 hits>=1
    jmp !-
wrong:
    lda #RED
    sta $d020
    jmp *-3
line: {
    lda #100
!:  cmp $d012
    bne !-
!:  cmp $d012
    beq !-
    rts
}
// 512 frames of this system, in frames of the tune's system
right_low:  .byte <512, <428, <611, <512
right_high: .byte >512, >428, >611, >512
