// Explained in sid/samples-8bit.md: Samples with 8 bits on one voice, while a picture and a tune go on.
// The idea is SounDemon's, see the page. PAL only: 126 cycles are two raster lines.
BasicUpstart2(start)
//! run: cycles=16000000 sid=6581,8580

.const PERIOD = 126             // cycles from one sample to the next: 7,819 per second
.const LATE   = 40              // where in the line the NMI comes: between two bad lines, which are odd lines
.const LINE   = 268             // in the lower border: no bad lines

* = $0810
// Play the pages from X up to, but without, A again and again. Uses voice 3 and both timers of CIA 2.
// The timer starts in a line without bad lines, so call this with interrupts off
play: {
    sta nmi.end
    stx nmi.first
    stx nmi.from+1
    inx                         // the page after the first one
    cpx nmi.end
    bne !+
    ldx nmi.first
!:  stx nmi.next
    lda #0
    sta nmi.from
    sta $d40e                   // the low byte of the frequency stays 0
    sta $d413
    lda #$f0                    // full volume at once, for as long as we want
    sta $d414
    lda #%00001001              // no waveform, TEST, GATE
    sta $d412
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #<PERIOD - 1
    sta $dd04
    sta $dd06
    lda #>PERIOD - 1
    sta $dd05
    sta $dd07
    jsr cycle_exact
    lda #%00010001
    sta $dd0e                   // timer A makes the NMI
    bit $02
    sta $dd0f                   // timer B runs 7 cycles behind: 119 to 112 in the NMI, so the low 3 bits are 7 to 0
    lda $dd0d                   // forget an old one, or no new one comes
    lda #%10000001
    sta $dd0d
    rts
}
stop:
    lda #%01111111
    sta $dd0d
    lda #0
    sta $dd0e
    sta $dd0f
    rts

.align $100
nmi: {
    pha
    lda $dd06                   // how late are we? 0 to 7 cycles
    and #7
    eor #7
    sta skip
    bpl skip: *+2               // wait so much less
    cmp #$c9                    // entered at any byte, this takes 9 to 2 cycles
    cmp #$c9
    cmp #$c9
    bit $ea
    lda #%00010001              // triangle: the level that the oscillator has reached goes out
    sta $d412
    lda #%00001001              // no waveform: the level stays. TEST: the oscillator goes back to 0
    sta $d412
    lda from: $ffff             // the next sample is the speed of the oscillator
    sta $d40f
    lda #%00000001              // it starts, and has 112 cycles to reach the level
    sta $d412
    bit $dd0d                   // the next NMI can come
    inc from
    beq page
    pla
    rti
page:
    lda next: #0                // ready since the last page: a bad line can take 43 cycles here
    sta from+1
    clc                         // from here on the next NMI may interrupt us
    adc #1
    cmp end: #0
    bne !+
    lda first: #0
!:  sta next
    pla
    rti
}
nmi_end:
.errorif floor(nmi/256) != floor((nmi_end - 1)/256), "the NMI must lie in one page"

// Comes back in a fixed cycle of an even line in the lower border
cycle_exact: {
    lda #<LINE
!:  cmp $d012
    bne !-
    tax                         // 0 to 6 cycles after the start of the line
next:                           // look again 62 cycles later: one cycle earlier in the line each time
    inx
    ldy #9
!:  dey
    bne !-
    nop
    nop
    bit $02
    cpx $d012
    beq next                    // until we look just before the line begins
    txa
    lsr
    bcs odd
    jsr line
odd:
    ldy #LATE/5
!:  dey
    bne !-
    rts
line:                           // one line more
    ldy #9
!:  dey
    bne !-
    nop
    nop
    nop
    rts
}

// ---- a tune on voices 1 and 2, once per frame ----
irq: {
    pha
    lda done                    // for the test
    beq !+
passed:                         //! pal: line=251 hits>=50
!:  txa
    pha
    tya
    pha
    lda #1
    sta $d019
    jsr music
    inc frames
    bne !+
    inc frames+1
!:  pla
    tay
    pla
    tax
    pla
    rti
}
frames: .word 0
done:   .byte 0
music: {                        // 16 steps of 8 frames, exactly as long as the drums
    dec wait
    bpl chord
    lda #7
    sta wait
    inc step
    lda step
    lsr
    lsr
    lsr
    lsr
    and #3
    sta harmony
    tax
    lda step
    and #15
    tay
    lda rhythm,y                // 0 = no bass note, 1 = low, 13 = an octave higher
    beq chord
    clc
    adc bass,x
    tay
    lda freq_low - 1,y
    sta $d400
    lda freq_high - 1,y
    sta $d401
    lda #$40
    sta $d404
    lda #$41
    sta $d404
chord:
    ldx turn                    // notes 0, 1, 2 of the chord in turn
    inx
    cpx #3
    bne !+
    ldx #0
!:  stx turn
    lda harmony
    asl
    asl
    adc turn
    tax
    ldy chords,x
    lda freq_low,y
    sta $d407
    lda freq_high,y
    sta $d408
    rts
wait:    .byte 0
step:    .byte 255
harmony: .byte 0
turn:    .byte 0
rhythm:  .byte 1,0,13,1, 0,1,13,0, 1,0,13,1, 0,13,1,13
bass:    .byte 9, 5, 0, 7       // A, F, C, G
chords:  .byte 21,24,28,0, 21,24,29,0, 19,24,28,0, 19,23,26,0
freq_low:  .fill 48, <round(440*pow(2, (i - 33)/12)*16777216/985248)
freq_high: .fill 48, >round(440*pow(2, (i - 33)/12)*16777216/985248)
sid:     .byte 0,0, 0,8, $41, $09,$00,  0,0, 0,4, $41, $00,$30
}
play_demo: {
    ldx #13
!:  lda music.sid,x
    sta $d400,x
    dex
    bpl !-
    lda #>drums_end
    ldx #>drums
    jsr play
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #251                    // an odd line: the NMI comes in even lines
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    cli
    rts
}

// ---- test ----
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$35
    sta $01
    lda #15
    sta $d418
    lda #>ramp + $100           // first all 256 levels, with the screen on
    ldx #>ramp
    jsr play
    ldx #0                      // the first round is not complete
!:  lda nmi.from
    beq !-
!:  lda nmi.from
    bne !-
!:  lda nmi.from
    beq !-
    lda #40                     // 40 * 256 looks at what voice 3 puts out
    sta rounds
look:
    ldy nmi.from
    lda $d41b
    cpy nmi.from                // an NMI came between: look again
    bne look
    cmp levels,y                // an oscillator of the 6581 runs for 112 cycles
    beq !+
    inc wrong
!:  cmp levels2,y               // one of the 8580 starts a cycle later
    beq !+
    inc wrong2
!:  dec looks
    bne look
    dec rounds
    bne look
    jsr stop
    lda wrong
    beq !+
    lda wrong2
    bne bad
!:  jsr play_demo
!:  lda frames                  // the drums twice, with the tune
    cmp #200
    bne !-
    lda #5
    sta $d020
    sta done
    jmp *                       // the samples and the tune go on
bad:
    lda #2
    sta $d020
    jmp bad
rounds: .byte 0
looks:  .byte 0
wrong:  .byte 0
wrong2: .byte 0
.align $100
ramp:   .fill 256, i
// Two samples later: one is waiting, one is on its way
levels:  .fill 256, floor(((i - 2) & 255)*112/128)
levels2: .fill 256, floor(((i - 2) & 255)*111/128)

.align $100
drums:  .import binary "drums.bin"                  // 19,968 samples: 128 frames
        .fill mod(256 - mod(*, 256), 256), 128      // silence until the page is full
drums_end:
