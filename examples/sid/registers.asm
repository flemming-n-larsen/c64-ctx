// Explained in sid/registers.md: All 29 SID registers, their bits, and what can be read back.
BasicUpstart2(start)
//! run: cycles=9000000 sid=6581,8580

.const voice3 = $d40e           // voice 1 is $d400, voice 2 is $d407
.const FREQ = 0
.const PULSE = 2
.const CONTROL = 4
.const ENVELOPE = 5

* = $0810
// ---- test of what a program can read back ----
start:
    TestInit()
    ldx #24                     // all registers to 0: the usual start
    lda #0
!:  sta $d400,x
    dex
    bpl !-
    lda $d419                   // no paddles
    and $d41a
    cmp #255
    Equal()

    lda #$5a                    // the others give what was written last, to any register
    sta voice3+ENVELOPE
    lda $d418
    cmp #$5a
    Equal()

    lda #%00100000              // sawtooth, GATE off
    sta voice3+CONTROL
    lda #$20
    sta voice3+FREQ+1
    jsr moves                   // the oscillator runs without GATE
    lda #%10000000              // voice 3 off in $d418: it still runs
    sta $d418
    jsr moves
    lda #%00101000              // TEST: it stands at 0
    sta voice3+CONTROL
    jsr stands
    lda #0
    cmp $d41b
    Equal()
    lda #%00100000
    sta voice3+CONTROL
    jsr moves
    lda #0                      // frequency 0: it stands
    sta voice3+FREQ+1
    jsr stands

    lda #%01000000              // pulse: 0 below the width, 255 above
    sta voice3+CONTROL
    lda #0
    sta voice3+PULSE
    sta voice3+PULSE+1
    lda $d41b
    cmp #255
    Equal()                     // width 0: always 255
    lda #$ff
    sta voice3+PULSE
    lda #$0f
    sta voice3+PULSE+1
    lda $d41b
    Equal()                     // width 4095, and the oscillator stands low

    .for (var mirror = $d420; mirror < $d800; mirror += $20) {
        lda #$f0                // the same registers again every 32 bytes
        sta mirror + $14
        lda #0
        sta mirror + $13
        lda #%00000001
        sta mirror + $12
        jsr long
        lda $d41c
        cmp #255
        Equal()
        lda mirror + $1c
        cmp #255
        Equal()
        lda #0
        sta $d414
        sta $d412
        jsr long
        lda mirror + $1c
        Equal()
    }
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3

moves: {                        // OSC3 has another value soon
    lda $d41b
    ldx #0
!:  cmp $d41b
    bne done
    dex
    bne !-
    Fail()
done:
    rts
}
stands: {                       // OSC3 has the same value for 2000 cycles
    lda $d41b
    ldx #0
!:  cmp $d41b
    Equal()
    dex
    bne !-
    rts
}
long: {                         // more than 32768 cycles
    jsr test_line
    jmp test_line
}

#import "measure.asm"
