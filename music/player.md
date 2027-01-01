---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "A small music player: three voices, arpeggio, vibrato, slides and hard restart."
keywords: [music player, arpeggio, vibrato, portamento, pulse width, tune data]
---

## facts
- A player is called once per frame. It counts down the frames of each note, reads the next one when it is over, and changes the sound a little in all frames between.
- **Arpeggio:** three notes in turn, one per frame. Three voices then sound like many more.
- **Vibrato:** the frequency goes a little up and down. The step is 1/8 of the way to the next semitone, so it sounds the same for low and high notes.
- **Slide** (portamento): the frequency moves to the new note in steps, and stops when it is there.
- **Pulse width:** a slow change makes a plain pulse sound alive.
- The player writes to 24 bytes in memory, and copies them to the SID at the end. So all writes come at the same time in each frame, the values can be read, and the player can also run with the I/O chips switched off.
- To write bigger tunes, use a music editor. It gives you a file with its own player: see [irq-music-player.md](irq-music-player.md).

## lookup
| | |
|---|---:|
| time per frame, both rounds of the tune | 393–1249 cycles, 6 to 20 lines |
| page zero | 2 bytes |

| byte in the tune | meaning |
|---:|---|
| 0–95 | a note: 12 × octave + place in the octave |
| 96 | rest |
| 131–191 | the length of the next notes: 3 to 63 frames |
| 192–196 | the sound of the next notes |
| 255 | from the beginning again |

| sound | waveform | effect |
|---|---|---|
| 0, bass | pulse | |
| 1 and 2, chords | pulse | arpeggio, minor and major |
| 3, melody | triangle | vibrato after 16 frames |
| 4 | triangle | slide from the last note |

## examples
The tune is this repository's own. The player starts at `$1000`, the test after the tune.

The whole program: [../examples/music/player.asm](../examples/music/player.asm)

The most important lines:

```kickass excerpt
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
// ...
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
```

## constraints
- A note MUST be at least 3 frames long, because of the hard restart.
- `play` MUST NOT run in two interrupts at the same time. Do not call it from the main program and an interrupt.
- `play` changes A, X, Y and `$FB`, `$FC`.
- All voices use the same pulse width here.
- The note table is for PAL. For NTSC see [../sid/frequency-table.md](../sid/frequency-table.md) and [pal-ntsc-playback.md](pal-ntsc-playback.md).

## verification
- Covers: the values the player gives and the time it takes, on PAL in VICE. Real hardware has not been run.
- 384 frames, twice through the tune: the time of each call, and a checksum of all 24 SID values in all frames.
- Once, outside this test, the frequencies of all three voices were written down in every frame. The notes, chords, slides and the vibrato of half a semitone were as the tune says.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the shortest and the longest call take as many cycles as written, and the checksum is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy where the hard restart comes one frame before the note.

## links
- start notes in time: [hard-restart.md](hard-restart.md)
- call it from an interrupt: [irq-music-player.md](irq-music-player.md)
- waveforms: [../sid/waveforms.md](../sid/waveforms.md)
- filter: [../sid/filter-sweep.md](../sid/filter-sweep.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
