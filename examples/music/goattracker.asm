// Explained in music/goattracker.md: A tune from GoatTracker 2 with sound effects on top of it.
BasicUpstart2(start)
//! run: cycles=26000000

// Both files are the same song, made by goattracker-song.py and exported with
//   gt2reloc tune.sng goattracker-tune.bin -W10 -D1
//   gt2reloc tune.sng goattracker-tune-small.bin -W20
.const INIT   = $1000
.const PLAY   = $1003
.const EFFECT = $1006           // only in a tune exported with sound effects
.const SMALL  = $2000           // the other file: without sound effects

* = $0810
music:                          // interrupt: once per frame
    jsr PLAY
    asl $d019
    jmp $ea31

shoot:                          // start the effect on voice 3
    lda #<shot
    ldy #>shot
    ldx #14                     // 0, 7 or 14: voice 1, 2 or 3
    jmp EFFECT

// attack/decay, sustain/release, pulse width with its digits the other way round, then notes and waveforms
shot:
    .byte $0a, $00, $08
    .byte $d0, $81, $c8, $41, $c0, $b8, $b0, $a8, $a0, $98, $90, 0

play_music:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
    lda #<music
    sta $0314
    lda #>music
    sta $0315
    lda #251                    // below the picture
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    lda #0                      // the first song in the file
    jsr INIT
    cli
    rts

// ---- test: the time of 768 frames, twice through the song ----
.const frames = $02
start:
    TestInit()
    lda #0
    jsr SMALL
    Frames(SMALL + 3, false)
    Cycles(355, 712)
    lda #0
    jsr INIT
    Frames(PLAY, false)
    Cycles(475, 828)
    lda #0                      // the same with an effect in every 32nd frame
    jsr INIT
    Frames(PLAY, true)
    Cycles(488, 853)
    jsr play_music
again:
    jsr shoot
    ldx #50                     // one second
!:  lda #100
!:  cmp $d012
    bne !-
passed:                         //! pal: line=100 hits>=100
    lda #101
!:  cmp $d012
    bne !-
    dex
    bne !---
    jmp again

.macro Frames(play, effects) {
    lda #0
    sta frames
    sta frames+1
next:
    .if (effects) {
        lda frames
        and #31
        bne !+
        jsr shoot
    !:
    }
    Timed(play)
    inc frames
    bne !+
    inc frames+1
!:  lda frames+1
    cmp #3
    bne next
}
#import "measure.asm"

* = $1000
    .import binary "goattracker-tune.bin"
* = $2000
    .import binary "goattracker-tune-small.bin"
