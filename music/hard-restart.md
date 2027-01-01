---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Make every note start in time: two frames of rest, and GATE before the envelope."
keywords: [hard restart, ADSR bug, envelope delay, GATE, note start]
---

# Make notes start on time
On the SID, a new note can start up to 33 ms late. This page shows why, and how a "hard restart" before each note makes it start at once.

## facts
- The envelope has a counter that runs from 0 up to the step time of the chosen speed (see [../sid/envelope.md](../sid/envelope.md)).
- If you choose a shorter time and the counter is already past it, the counter goes on to 32768 before it starts again. That takes 33 ms, or 1.7 frames, and the note comes late.
- This happens when attack, decay or release become faster. It also happens when GATE changes from release to attack.
- **Hard restart:** two frames before the note, set the envelope to 0 and GATE off. When the note starts, any wait is over and the voice is silent.
- **One frame is not enough**, because 32768 cycles are longer than one frame.
- **To start the note, set GATE first and then the envelope.** The usual order is the other way round, and it can wait 32768 cycles again. A slow release is then chosen for a short moment, and the counter passes the time of a fast attack.

![Red: the second and third note start late, at a level that never falls. Green: every note starts at once from silence](../images/hard-restart.png)

The picture shows the envelope of a voice that gets a new note every five frames. Red: only GATE off and on. Green: with hard restart.

## lookup
The numbers are for attack 0 or 3, after a note that is held. Each is the worst of 32 starts at random moments:

| what happens before the note | cycles late, attack 0 | cycles late, attack 3 |
|---|---:|---:|
| GATE off and on at once | 32713 | 32637 |
| GATE off for two frames | 32705 | 32631 |
| envelope 0 and GATE off for one frame | 13048 | 13031 |
| for two frames, then envelope, then GATE | 32734 | 0 |
| for two frames, then GATE, then envelope | 0 | 0 |

| frame | write |
|---|---|
| note − 2 | envelope 0, 0; waveform with GATE off |
| note − 1 | nothing |
| note | waveform with GATE on; attack and decay; sustain and release |

## examples
The whole program: [../examples/music/hard-restart.asm](../examples/music/hard-restart.asm)

The most important lines:

```kickass excerpt
.const AD = $09                 // attack 0, decay 9
.const SR = $a9                 // sustain 10, release 9
.const WAVE = %00010000         // triangle, GATE off
.const bitmap = $2000
.const curve = $5000
.const p = $fb
// ...
// Two frames before the new note
restart: {
    lda #0
    sta $d413                   // attack and decay
    sta $d414                   // sustain and release
    lda #WAVE
    sta $d412                   // GATE off
    rts
}
// The new note: GATE before the envelope
note: {
    lda #WAVE | 1
    sta $d412
    lda #AD
    sta $d413
    lda #SR
    sta $d414
    rts
}
```

## constraints
- The player MUST know the next note two frames before it starts.
- The voice is silent for up to two frames before each note. With fast notes you can hear that. Then use a longer decay instead of a new note, or change only the frequency.
- A note MUST be longer than two frames.
- The example uses voice 3, because only its envelope can be read. For voice 1 the addresses are 14 lower, and for voice 2 they are 7 lower.

## verification
- Covers: the restart of voice 3 and the picture with both SID models, in VICE. Real hardware has not been run.
- 256 notes start at random moments. Each is silent before it starts, and is at full level in time.
- The table was measured outside this test, with the same routines in another order.
- The picture is drawn from ENV3 by the program. `image:` locks it.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all 256 notes start in time. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that sets the envelope before GATE fails the test, as it should.

## links
- all envelope times: [../sid/envelope.md](../sid/envelope.md)
- in a player: [player.md](player.md)
- play a note: [../sid/play-note.md](../sid/play-note.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [Classic Hard-Restart and About ADSR in Generally](https://codebase64.net/doku.php?id=base:classic_hard-restart_and_about_adsr_in_generally), by mixer and others — CC BY-NC-SA 4.0
