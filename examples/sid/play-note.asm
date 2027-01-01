// Explained in sid/play-note.md: Start and end a note on any voice, with sounds from a table.
BasicUpstart2(start)
//! run: cycles=9000000 sid=6581,8580

.const PAL = 985248
.function Note(n) .return round(440 * pow(2, (n - 57) / 12) * 16777216 / PAL)

* = $0810
// Start a note: X = voice (0, 7 or 14), Y = number of the sound, A = note, C-0 is 0
note_on: {
    sty sound
    tay
    lda freq_low,y
    sta $d400,x
    lda freq_high,y
    sta $d401,x
    ldy sound: #0
    lda width_low,y
    sta $d402,x
    lda width_high,y
    sta $d403,x
    lda wave,y                  // GATE first, then the envelope
    ora #%00000001
    sta $d404,x
    lda attack_decay,y
    sta $d405,x
    lda sustain_release,y
    sta $d406,x
    rts
}
// End a note: X = voice, Y = number of the sound
note_off: {
    lda wave,y                  // the same waveform, GATE off: release
    sta $d404,x
    rts
}
silence: {                      // all registers to 0
    ldx #24
    lda #0
!:  sta $d400,x
    dex
    bpl !-
    rts
}
//                       organ bell  bass
wave:            .byte    $40,  $10,  $20
width_low:       .byte    $00,  $00,  $00
width_high:      .byte    $08,  $00,  $00
attack_decay:    .byte    $20,  $0a,  $09
sustain_release: .byte    $f4,  $0a,  $a8
freq_low:  .fill 95, <Note(i)
freq_high: .fill 95, >Note(i)

// ---- a chord: C, E and G, one after another, held, and ended ----
start:
    TestInit()
    jsr silence
    lda #15                     // volume
    sta $d418
    ldx #0
    ldy #0
    lda #4 * 12 + 0
    jsr note_on
    jsr wait
    ldx #7
    ldy #0
    lda #4 * 12 + 4
    jsr note_on
    jsr wait
    ldx #14
    ldy #0
    lda #4 * 12 + 7
    jsr note_on
    jsr wait

// ---- test: the envelope of voice 3 ----
    lda $d41c
    cmp #255                    // sustain 15
    Equal()
    ldx #14
!:  ldy #0
    jsr note_off
    txa
    sec
    sbc #7
    tax
    bcs !-
    jsr wait
    lda $d41c                   // release 4: silent after 114 ms, 6 frames
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3
wait:
    ldy #25
!:  jsr test_line
    dey
    bne !-
    rts

#import "measure.asm"
