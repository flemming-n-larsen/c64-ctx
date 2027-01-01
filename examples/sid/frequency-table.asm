// Explained in sid/frequency-table.md: Note tables for PAL and NTSC, the formula, and code that picks the right one.
BasicUpstart2(start)
//! run: cycles=30000000

.const note = $02

* = $0810
// ---- the table: A of octave 4 is 440 Hz, and note 57 of 96 ----
.const PAL = 985248             // cycles per second
.const NTSC = 1022727
.function Note(n, clock) .return round(440 * pow(2, (n - 57) / 12) * 16777216 / clock)
pal_low:   .fill 95, <Note(i, PAL)
pal_high:  .fill 95, >Note(i, PAL)
ntsc_low:  .fill 96, <Note(i, NTSC)
ntsc_high: .fill 96, >Note(i, NTSC)
.errorif Note(95, PAL) < 65536, "the highest B is possible on PAL"

// X = note. Frequency of voice 3 for this machine.
play: {
    lda is_ntsc
    bne !+
    lda pal_low,x
    sta $d40e
    lda pal_high,x
    sta $d40f
    rts
!:  lda ntsc_low,x
    sta $d40e
    lda ntsc_high,x
    sta $d40f
    rts
}
is_ntsc: .byte 0

// Carry set: 262 or 263 lines, NTSC. Carry clear: 312 lines, PAL.
system: {                       // changes A and X
!:  bit $d011                   // wait for line 256
    bpl !-
!:  lda $d012
    bit $d011
    bpl !+                      // line 0
    tax
    jmp !-
!:  txa                         // the last line: 261, 262 or 311
    cmp #20
    lda #0
    rol
    eor #1
    lsr
    rts
}

// ---- test: the time of 1, 2, 4 ... 128 waves of each note, in all 8 octaves ----
.const waves = $03
.const octave = $04
.const tone = $05
start:
    TestInit()
    jsr system
    lda #0
    rol
    sta is_ntsc
    lda #1
    sta waves
    lda #0
    sta note
    sta tone
all:
    ldx note
    jsr play
    lda #%00001000              // from 0
    sta $d412
    lda #%00100000              // sawtooth
    ldy #%00010001
    ldx waves
    sta $d412
    lda #$ff
    sta $dd04
    sta $dd05
    sty $dd0e                   // count cycles
high:
!:  lda $d41b
    bpl !-
!:  lda $d41b
    bmi !-
    dex
    bne high
    lda #0
    sta $dd0e
    lda #$ff                    // cycles, minus the right number, plus 128
    sec
    sbc $dd04
    sta time
    lda #$ff
    sbc $dd05
    sta time+1
    ldx tone
    lda is_ntsc
    beq !+
    txa
    clc
    adc #12
    tax
!:  sec
    lda time
    sbc right_low,x
    sta time
    lda time+1
    sbc right_high,x
    sta time+1
    lda time
    clc
    adc #128
    sta time
    lda time+1
    adc #0
    Equal()
    lda time
    cmp #255
    Less()
    inc note
    inc tone
    lda tone
    cmp #12
    bne !+
    lda #0
    sta tone
    asl waves
!:  lda note
    cmp #95
    beq !+
    jmp all
!:  jsr test_frame
passed:                         //! pal: line=100 hits>=1
                                //! ntsc: line=100 hits>=1
    jmp *-3
time: .word 0
// cycles of one wave in octave 0: clock / frequency
.function Wave(n) .return round((n < 12 ? PAL : NTSC) / (440 * pow(2, (mod(n, 12) - 57) / 12)))
right_low:  .fill 24, <Wave(i)
right_high: .fill 24, >Wave(i)

#import "measure.asm"
