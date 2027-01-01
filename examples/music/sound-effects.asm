// Explained in music/sound-effects.md: Sound effects over a finished tune: borrow a voice, and give it back.
BasicUpstart2(start)
//! run: cycles=44000000 sid=6581,8580

.const p = $fb                  // two bytes in page zero, used only inside "sound"
.const V1 = 0                   // the three voices
.const V2 = 7
.const V3 = 14
.const SHOT = 1                 // the effects
.const COIN = 2
.const JUMP = 3
.const EXPLOSION = 4
.const WAIT = 1                // 1: the tune gets the voice back at its next note. 0: at once

* = $0810
// The game starts an effect with one write:   lda #SHOT   sta request + V3
// Call this once per frame, in an interrupt, in place of the play routine of the tune.
sound:
    jsr capture
    jmp mix

capture:
    lda $01
    pha
    lda #$34                    // I/O off: the tune writes to the RAM behind the SID
    sta $01
    jsr tune+3
    ldx #24
!:  lda $d400,x
    sta out,x
    dex
    bpl !-
    pla
    sta $01
    rts

mix: {
    ldx #V3
voice:
    ldy request,x
    beq running
    lda #0
    sta request,x
    lda priority-1,y
    cmp active,x                // is a more important effect running?
    bcc running
    sta active,x
    lda list_low-1,y
    sta place_low,x
    lda list_high-1,y
    sta place_high,x
    lda #2                      // two frames of hard restart
    sta delay,x
running:
    lda active,x
    bne effect
    lda waiting,x
    beq next                    // the voice belongs to the tune
    lda out+4,x
    lsr
    bcs silent                  // the tune is in the middle of a note: wait for the end
    lda #0
    sta waiting,x
    beq next

effect:
    lda delay,x
    beq play
    dec delay,x
silent:
    lda #0
    sta out+5,x
    sta out+6,x
    lda out+4,x
    and #%11111110              // GATE off
    sta out+4,x
    jmp no_filter

play:
    lda place_low,x
    sta p
    lda place_high,x
    sta p+1
    ldy #0
    lda (p),y
    bne !+
    sta active,x                // the end of the effect
    lda #WAIT
    sta waiting,x
    jmp running
!:  sta out+4,x                 // waveform and GATE
    iny
    lda (p),y
    sta out+1,x                 // frequency, high byte
    lda #0
    sta out,x
    sta out+5,x                 // attack 0, decay 0
    sta out+2,x
    iny
    lda (p),y
    sta out+6,x                 // sustain: how loud. Release
    lda #8
    sta out+3,x                 // pulse width 2048
    lda p
    clc
    adc #3
    sta place_low,x
    bcc no_filter
    inc place_high,x
no_filter:
    lda out+23                  // the filter is for the tune only
    and no_voice,x
    sta out+23
next:
    txa
    sec
    sbc #7
    tax
    bcc !+
    jmp voice
!:
    .for (var v = 0; v < 21; v += 7) .for (var i = 0; i < 7; i++) {
        lda out + v + List().add(4, 5, 6, 0, 1, 2, 3).get(i)
        sta $d400 + v + List().add(4, 5, 6, 0, 1, 2, 3).get(i)
    }
    .for (var i = 21; i < 25; i++) {
        lda out+i
        sta $d400+i
    }
    rts
}
sound_end:

out: .fill 25, 0                // what goes to the SID
// 7 variables for each voice, at offset 0, 7 and 14
request:    .byte 0
active:     .byte 0             // priority of the effect, 0 = none
waiting:    .byte 0             // the effect is over, the tune is still in a note
delay:      .byte 0
place_low:  .byte 0
place_high: .byte 0
no_voice:   .byte %11111110
            .fill 6, 0
            .byte %11111101
            .fill 6, 0
            .byte %11111011

// ---- the effects ----
//                 SHOT   COIN   JUMP   EXPLOSION
priority:  .byte      2,     1,     1,     3
list_low:  .byte  <shot, <coin, <jump, <explosion
list_high: .byte  >shot, >coin, >jump, >explosion
// for each frame: waveform + GATE, frequency, sustain and release. 0 = end
shot:      .fill 12 * 3, List().add(i == 0 ? $81 : $41, i < 3 ? $60 : max(2, 48 - 2*i), (15 - floor(i/3)) * 16).get(mod(i, 3))
           .byte $40, 5, 4,  0
coin:      .fill 4 * 3, List().add($11, $3f, $f0).get(mod(i, 3))
           .fill 10 * 3, List().add($11, $54, $f0).get(mod(i, 3))
           .fill 6 * 3, List().add($10, $54, $f8).get(mod(i, 3))
           .byte 0
jump:      .fill 14 * 3, List().add($41, 10 + i/3*2, $a0).get(mod(i, 3))
           .byte $40, 38, 4,  0
explosion: .fill 24 * 3, List().add($81, max(3, 24 - floor(i/3)), $f0).get(mod(i, 3))
           .fill 24 * 3, List().add($80, 3, $fa).get(mod(i, 3))
           .byte 0

.function Freq(n) .return round(440 * pow(2, (n - 45) / 12) * 16777216 / 985248)

// ---- in place of a finished tune: init at +0, play at +3, writes to the SID itself ----
tune: {
    jmp init
    dec wait
    lda wait
    cmp #2
    beq rest
    cmp #0
    bne !+
    lda #12                     // a new step every 12 frames
    sta wait
    inc step
    lda #0
    tax
    jsr note                    // bass: every step
    lda step
    and #1
    bne !+
    ldx #7
    jsr note                    // every second step
    lda step
    and #3
    bne !+
    ldx #14
    jsr note                    // every fourth step
!:  rts
rest:                           // hard restart for the voices that get a new note
    ldx #0
    jsr off
    lda step
    lsr
    bcc !+
    ldx #7
    jsr off
    lda step
    and #2
    beq !+
    ldx #14
off:
    lda #0
    sta $d405,x
    sta $d406,x
    lda waves,x
    and #$fe
    sta $d404,x
!:  rts
note:
    lda waves,x
    sta $d404,x
    lda #$09
    sta $d405,x
    lda #$a8
    sta $d406,x
    lda step
    and #15
    clc
    adc where,x
    tay
    lda notes,y
    tay
    lda freq_low,y
    sta $d400,x
    lda freq_high,y
    sta $d401,x
    rts
init:
    ldx #24
    lda #0
!:  sta $d400,x
    dex
    bpl !-
    lda #8
    sta $d403
    sta $d40a
    lda #$1f                    // low-pass filter on voice 2
    sta $d418
    lda #$42
    sta $d417
    lda #$50
    sta $d416
    lda #1
    sta wait
    lda #$ff
    sta step
    rts
wait:  .byte 0
step:  .byte 0
waves: .byte $41, 0, 0, 0, 0, 0, 0, $21, 0, 0, 0, 0, 0, 0, $11
where: .byte 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 32
notes: .byte 9,21,9,21, 5,17,5,17, 12,24,12,24, 7,19,7,19
       .byte 33,0,36,0, 33,0,29,0, 31,0,36,0, 35,0,31,0
       .byte 52,0,0,0, 48,0,0,0, 55,0,0,0, 50,0,0,0
freq_low:  .fill 64, <Freq(i)
freq_high: .fill 64, >Freq(i)
}

// ---- test ----
.const count = $02
.const q = $f9
.const FRAMES = 192             // one round of the tune
.const alone = $4000            // 32 bytes for each frame of the tune without effects
start:
    TestInit()
    lda #<alone
    sta q
    lda #>alone
    sta q+1
    jsr restart
    lda #FRAMES
    sta count
record:
    jsr sound
    ldy #24
!:  lda out,y
    sta (q),y
    dey
    bpl !-
    jsr next_frame
    bne record

    lda #20                     // 20 rounds with effects at random moments
    sta rounds
round:
    lda #<alone
    sta q
    lda #>alone
    sta q+1
    jsr restart
    lda #FRAMES
    sta count
frames:
    jsr test_random
    cmp #16                     // about every 16 frames
    bcs !+
    and #3
    tay
    jsr test_random
    and #15
    tax
    lda offsets,x
    tax
    iny
    tya
    sta request,x
!:  jsr capture
    Timed(mix)
    ldx #14
compare:                        // a voice without an effect must be the same as in the tune alone
    lda active,x
    ora waiting,x
    bne other
    stx from+1
    txa
    tay
    lda #7
    sta left
!:  lda out,y
    cmp (q),y
    Equal()
    iny
    dec left
    bne !-
from:
    ldx #0
    jmp checked
other:
checked:
    txa
    sec
    sbc #7
    tax
    bcs compare
    jsr next_frame
    bne frames
    dec rounds
    bne round

    Cycles(299, 631)

    lda #2                      // voice 3 in every part of its long note:
    sta round2                  // the effect must be at full level 2 frames later, never late
late:
    jsr restart
    lda round2
    sta count
!:  jsr test_line
    jsr sound
    dec count
    bne !-
    lda #EXPLOSION
    sta request + V3
    jsr test_line
    jsr sound
    jsr test_line
    jsr sound
    jsr test_line
    jsr sound
    lda #168                    // the attack takes 2295 cycles, 37 lines
!:  cmp $d012
    bne !-
    lda $d41c
    cmp #255
    Equal()
    inc round2
    inc round2
    lda round2
    cmp #50
    bne late
    jsr restart
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jsr sound                   // now listen: another effect about every second
    jsr test_line
    inc count
    lda count
    and #63
    bne passed
    lda count
    asl
    rol
    rol
    and #3
    tay
    iny
    sty request + V3
    jmp passed

next_frame:
    lda q
    clc
    adc #32
    sta q
    bcc !+
    inc q+1
!:  dec count
    rts
restart:
    ldx #14
    lda #0
!:  sta request,x
    sta active,x
    sta waiting,x
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    bpl !-
    lda #$34
    sta $01
    jsr tune
    lda #$37
    sta $01
    rts
rounds:   .byte 0
round2:   .byte 0
left:     .byte 0
offsets:  .byte 0,7,14,0, 7,14,0,7, 14,0,7,14, 0,7,14,14

#import "measure.asm"
