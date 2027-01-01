// Explained in music/player.md: A small music player: three voices, arpeggio, vibrato, slides and hard restart.
//! run: cycles=16000000
// Another program can use the player alone: #define PLAYER_ONLY, then #import "player.asm"
#if !PLAYER_ONLY
BasicUpstart2(start)
#endif

.const p = $fb                  // the only two bytes in page zero
// effects of a sound
.const SLIDE = 64
.const VIBRATO = 128
.const MINOR = 1                // place in chords
.const MAJOR = 4
// the tune: a note 0-95, REST, TIME + frames (3 to 63), SOUND + number, END
.const REST = 96
.const TIME = 128
.const SOUND = 192
.const END = 255

* = $1000 "player"
        jmp init                // $1000: start the tune
                                // $1003: once per frame
play: {
    inc frame
    lda frame                   // a pulse width for all voices, slowly up and down
    asl
    bcc !+
    eor #$ff
!:  sta width
    lda #0
    asl width
    rol
    asl width
    rol
    asl width
    rol
    adc #4                      // 1024 to 3056 of 4096
    sta width+1
    ldx #14                     // voice 3, 2, 1: offset 14, 7, 0 in all tables
voice:
    dec wait,x
    beq new
    lda wait,x
    cmp #2
    beq !+
    jmp effects
!:  lda #0                      // hard restart, two frames before the next note
    sta regs+5,x
    sta regs+6,x
    lda regs+4,x
    and #%11111110
    sta regs+4,x
    jmp next

new:
    lda place_low,x
    sta p
    lda place_high,x
    sta p+1
    ldy #0
read:
    lda (p),y
    iny
    cmp #END
    bne !+
    lda tune_low,x              // from the beginning again
    sta p
    lda tune_high,x
    sta p+1
    ldy #0
    beq read
!:  cmp #SOUND
    bcc !+
    and #15
    sta sound,x
    bpl read
!:  cmp #TIME
    bcc !+
    and #$3f
    sta time,x
    bpl read
!:  sta note,x
    tya
    clc
    adc p
    sta place_low,x
    lda p+1
    adc #0
    sta place_high,x
    lda time,x
    sta wait,x
    lda note,x
    cmp #REST
    bne !+
    jmp next
!:  ldy sound,x
    lda attack_decay,y
    sta regs+5,x
    lda sustain_release,y
    sta regs+6,x
    lda wave,y
    sta regs+4,x
    lda #0
    sta step,x
    ldy note,x                  // 1/8 of the way to the next note
    lda freq_low+1,y
    sec
    sbc freq_low,y
    sta delta,x
    lda freq_high+1,y
    sbc freq_high,y
    lsr
    ror delta,x
    lsr
    ror delta,x
    lsr
    ror delta,x
    ldy sound,x
    lda effect,y
    cmp #SLIDE
    beq pulse                   // slide: start from the old note
    ldy note,x
    jmp pitch

effects:
    lda note,x
    cmp #REST
    beq next
    ldy sound,x
    inc step,x
    lda effect,y
    beq pulse
    bmi vibrato
    cmp #SLIDE
    beq slide

    clc                         // arpeggio: effect = chord, 3 notes in turn
    adc turn,x
    tay
    dec turn,x
    bpl !+
    lda #2
    sta turn,x
!:  lda chords-1,y
    clc
    adc note,x
    tay
pitch:
    lda freq_low,y
    sta regs,x
    lda freq_high,y
    sta regs+1,x
pulse:
    lda width
    sta regs+2,x
    lda width+1
    sta regs+3,x
next:
    txa
    sec
    sbc #7
    tax
    bcc !+
    jmp voice
!:  jmp copy

vibrato:                        // 4 frames up, 8 down, 4 up
    lda step,x
    cmp #16
    bcc pulse                   // not in the first 16 frames
    and #15
    cmp #4
    bcc up
    cmp #12
    bcs up
down:
    lda regs,x
    sec
    sbc delta,x
    sta regs,x
    bcs pulse
    dec regs+1,x
    bcc pulse
up:
    lda regs,x
    clc
    adc delta,x
    sta regs,x
    bcc pulse
    inc regs+1,x
    bcs pulse

slide:                          // 1/8 note per frame, until the note is reached
    ldy note,x
    lda regs,x
    cmp freq_low,y
    lda regs+1,x
    sbc freq_high,y
    bcs falling
    jsr rise
    lda regs,x
    cmp freq_low,y
    lda regs+1,x
    sbc freq_high,y
    bcs pitch                   // too far: the note itself
    bcc pulse
falling:
    lda regs,x
    sec
    sbc delta,x
    sta regs,x
    bcs !+
    dec regs+1,x
!:  lda regs,x
    cmp freq_low,y
    lda regs+1,x
    sbc freq_high,y
    bcs !+
    jmp pitch
!:  jmp pulse
rise:
    lda regs,x
    clc
    adc delta,x
    sta regs,x
    bcc !+
    inc regs+1,x
!:  rts
}
copy:                           // GATE first, then the envelope: see hard-restart.md
    .for (var v = 0; v < 21; v += 7) .for (var i = 0; i < 7; i++) {
        lda regs + v + List().add(4, 5, 6, 0, 1, 2, 3).get(i)
        sta $d400 + v + List().add(4, 5, 6, 0, 1, 2, 3).get(i)
    }
    rts

init: {
    ldx #23
    lda #0
!:  sta regs,x
    sta $d400,x
    dex
    bpl !-
    sta frame
    lda #15                     // volume, no filter
    sta $d418
    ldx #14
!:  lda tune_low,x
    sta place_low,x
    lda tune_high,x
    sta place_high,x
    lda #1
    sta wait,x
    lda #2
    sta turn,x
    txa
    sec
    sbc #7
    tax
    bcs !-
    rts
}
player_end:

frame: .byte 0
width: .word 0
regs:  .fill 24, 0
// 7 variables for each voice, at offset 0, 7 and 14
place_low:  .fill 1, 0
place_high: .fill 1, 0
wait:  .byte 0
time:  .byte 0
note:  .byte 0
sound: .byte 0
step:  .byte 0
       .fill 14, 0
delta: .byte 0
turn:  .byte 0
tune_low:  .byte <bass
tune_high: .byte >bass
       .fill 3, 0
       .byte 0, 0, <chord, >chord, 0, 0, 0
       .byte 0, 0, <melody, >melody, 0, 0, 0

// ---- sounds ----
//                        bass  minor  major  melody   slide
attack_decay:     .byte    $09,   $09,   $09,    $29,    $29
sustain_release:  .byte    $69,   $89,   $89,    $a9,    $a9
wave:             .byte    $41,   $41,   $41,    $11,    $11
effect:           .byte      0, MINOR, MAJOR, VIBRATO, SLIDE
chords: .byte 0, 3, 7
        .byte 0, 4, 7

.function Freq(n) .return min(65535, round(440 * pow(2, (n - 57) / 12) * 16777216 / 985248))
freq_low:  .fill 96, <Freq(i)
freq_high: .fill 96, >Freq(i)

// ---- the tune ----
.const C = 0
.const D = 2
.const E = 4
.const F = 5
.const G = 7
.const A = 9
.const B = 11
bass:
    .byte SOUND + 0, TIME + 12
    .for (var i = 0; i < 4; i++) .byte 24 + List().add(A - 12, F - 12, C, G - 12).get(i), 36 + List().add(A - 12, F - 12, C, G - 12).get(i), 24 + List().add(A - 12, F - 12, C, G - 12).get(i), 36 + List().add(A - 12, F - 12, C, G - 12).get(i)
    .byte END
chord:
    .byte TIME + 24, SOUND + 1, 48 + A - 12, 48 + A - 12
    .byte SOUND + 2, 48 + F - 12, 48 + F - 12, 48 + C, 48 + C, 48 + G - 12, 48 + G - 12
    .byte END
melody:
    .byte SOUND + 3, TIME + 48, 60 + E, TIME + 24, 60 + C, SOUND + 4, 60 + E
    .byte SOUND + 3, TIME + 48, 60 + G, TIME + 36, 60 + D, TIME + 12, REST
    .byte END
tune_end:

// ---- test: two rounds of the tune ----
#if !PLAYER_ONLY
.const count = $02
start:
    TestInit()
    jsr $1000
    lda #<384
    sta count
    lda #>384
    sta count+1
frames:
    jsr test_line
    Timed($1003)
    ldx #23                     // a checksum of all values in all frames
!:  lda sum
    asl
    lda sum+1
    rol
    rol sum
    adc regs,x
    sta sum+1
    dex
    bpl !-
    lda count
    bne !+
    dec count+1
!:  dec count
    lda count
    ora count+1
    bne frames
    Cycles(393, 1249)
    lda sum
    cmp #21
    Equal()
    lda sum+1
    cmp #217
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3
sum: .word 0

#import "measure.asm"
#endif
