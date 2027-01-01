---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Start and end a note on any voice, with sounds from a table."
keywords: [play note, GATE, chord, sound table, instrument]
---

# Play a note
How to start and end a note on any of the three voices. The example takes its sounds from a table.

## facts
- A note needs a frequency, an envelope, a waveform with GATE on, and the volume in `$D418`.
- The registers of the voices are 7 bytes apart. With 0, 7 or 14 in X, the same code plays on all three.
- To end the note, write the same waveform with GATE off. If you write 0 instead, the sound is cut at once, because the waveform is gone.
- If a voice still sounds, it needs GATE off before a new note. To start the new note in time, it also needs a hard restart: see [../music/hard-restart.md](../music/hard-restart.md).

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
The whole program: [../examples/sid/play-note.asm](../examples/sid/play-note.asm)

The most important lines:

```kickass excerpt
.const PAL = 985248
// ...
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
```

## constraints
- `note_on` changes A and Y, and keeps X.
- The highest note in the table is A#-7, number 94. B-7 does not fit in 16 bits on PAL.
- The frequencies are for PAL. For NTSC see [frequency-table.md](frequency-table.md).

## verification
- Covers: the routines and the envelope of voice 3, with both SID models, in VICE. Real hardware has not been run.
- The envelope of voice 3 is at full level while the chord is held, and at 0 after `note_off`.
- The sound was recorded from VICE once. Its strongest tones were 262, 329 and 393 Hz: C, E and G are 261.6, 329.6 and 392.0 Hz, and the recording could tell tones 2.2 Hz apart.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the envelope is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that never sets GATE fails the test, as it should.

## links
- all registers: [registers.md](registers.md)
- envelope: [envelope.md](envelope.md)
- a whole tune: [../music/player.md](../music/player.md)
- in BASIC: [../basic/graphics-sound.md](../basic/graphics-sound.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
