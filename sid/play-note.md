---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Start and end a note on any voice, with sounds from a table."
keywords: [play note, GATE, chord, sound table, instrument]
---

## facts
- A note needs a frequency, an envelope, a waveform with GATE on, and the volume in `$D418`.
- The voices are 7 bytes apart. With 0, 7 or 14 in X, the same code plays on all three.
- To end the note, write the same waveform with GATE off. Writing 0 instead cuts the sound at once, because the waveform is gone.
- A new note on a voice that still sounds needs GATE off first, and a hard restart to start in time: see [../music/hard-restart.md](../music/hard-restart.md).

## lookup
| write | to | note |
|---|---|---|
| 0 | `$D400`–`$D418` | once, first |
| 15 | `$D418` | volume, once |
| frequency | `$D400`, `$D401` | from the table |
| pulse width | `$D402`, `$D403` | only for pulse; 2048 is the middle |
| waveform + 1 | `$D404` | GATE on |
| attack, decay | `$D405` | |
| sustain, release | `$D406` | |
| … | | the note is held |
| waveform | `$D404` | GATE off |

| sound in the example | waveform | envelope |
|---|---|---|
| 0, organ | pulse, 50 % | short attack, full level, short release |
| 1, bell | triangle | no attack, dies away |
| 2, bass | sawtooth | no attack, level 10 |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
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
```

## constraints
- `note_on` changes A and Y. X is kept.
- The highest note in the table is A#-7, number 94. B-7 does not fit in 16 bits on PAL.
- The frequencies are for PAL. For NTSC see [frequency-table.md](frequency-table.md).

## verification
- Covers: the routines and the envelope of voice 3, with both SID models, in VICE. Real hardware has not been run.
- The envelope of voice 3 is at full level while the chord is held, and at 0 after `note_off`.
- The sound was recorded from VICE once. Its strongest tones were 262, 329 and 393 Hz: C, E and G are 261.6, 329.6 and 392.0 Hz, and the recording could tell tones 2.2 Hz apart.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the envelope is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that never sets GATE.

## links
- all registers: [registers.md](registers.md)
- envelope: [envelope.md](envelope.md)
- a whole tune: [../music/player.md](../music/player.md)
- in BASIC: [../basic/graphics-sound.md](../basic/graphics-sound.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
