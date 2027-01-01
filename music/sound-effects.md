---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Play sound effects over any tune: borrow a voice, start on time, and give it back."
keywords: [sound effects, sfx, game sound, borrow a voice, voice stealing, priority]
---

# Sound effects over music
Shots, coins and explosions while the music plays on. The SID has only three voices, so an effect borrows one from the tune and gives it back. This works with any tune that you call once per frame, also a finished one that you cannot change.

## facts
- The tune always runs on, also while its voice is borrowed. So it is never out of step when it gets the voice back.
- The trick is to keep the tune away from the SID. The routine sets `$01` to `$34` before it calls the tune, so the tune writes into the RAM behind the SID. The routine then reads the 25 values, changes those of the borrowed voice, and writes all of them to the SID.
- If both the tune and the effect wrote to the SID, the voice would get two values for GATE in each frame. That starts or stops its envelope at the wrong moment.
- An effect is a list with three bytes for each frame: waveform with GATE, frequency, and sustain with release. Attack and decay are 0.
- An effect starts 2 frames after the request. In these 2 frames the voice gets a [hard restart](hard-restart.md). Without it, the start can come up to 33 ms late, and at another moment each time.
- **Giving the voice back:** in the middle of a note, the tune has GATE on. If the voice goes back at once, the rest of the note starts like a new one. The routine waits until the tune switches GATE off, and is silent until then. Set `WAIT` to 0 if the tune has long notes and the silence is worse.
- **Priority:** an effect is only replaced by one that is just as important or more. A coin does not stop an explosion.
- The tune's filter is switched off for the borrowed voice. The volume and the filter of the other voices stay with the tune.
- The game starts an effect with one write: `lda #SHOT`, `sta request + V3`. The interrupt does the rest, so it does not matter when the game writes.

## lookup
| | |
|---|---:|
| to catch the values of the tune, besides the tune itself | 380 cycles |
| to mix and write to the SID, no effect | 299 cycles |
| the same, slowest frame with effects on all voices | 631 cycles |
| code | 362 bytes |
| page zero, only inside the routine | 2 bytes |

| effect | waveform | what moves | priority |
|---|---|---|---:|
| shot | noise in the first frame, then pulse | the pitch falls fast, and the volume falls | 2 |
| coin | triangle | two high notes | 1 |
| jump | pulse | the pitch rises | 1 |
| explosion | noise | the pitch falls slowly, with a long release | 3 |

## examples
The whole program: [../examples/music/sound-effects.asm](../examples/music/sound-effects.asm). After the test it plays on, with another effect about every second, so you can listen. The small tune in it writes to the SID itself, like a finished one.

The most important lines:

```kickass excerpt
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
// ...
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
// ...
// for each frame: waveform + GATE, frequency, sustain and release. 0 = end
shot:      .fill 12 * 3, List().add(i == 0 ? $81 : $41, i < 3 ? $60 : max(2, 48 - 2*i), (15 - floor(i/3)) * 16).get(mod(i, 3))
           .byte $40, 5, 4,  0
coin:      .fill 4 * 3, List().add($11, $3f, $f0).get(mod(i, 3))
           .fill 10 * 3, List().add($11, $54, $f0).get(mod(i, 3))
           .fill 6 * 3, List().add($10, $54, $f8).get(mod(i, 3))
           .byte 0
jump:      .fill 14 * 3, List().add($41, 10 + i/3*2, $a0).get(mod(i, 3))
           .byte $40, 38, 4,  0
```

## constraints
- The tune MUST NOT lie at `$D000`–`$DFFF`, and its data MUST NOT be there. For such a tune see [tune-integration.md](tune-integration.md).
- The tune MUST NOT read a register in the I/O area, such as OSC3 (`$D41B`), and MUST NOT change `$01`. It would get a byte from the RAM.
- Call the start routine of the tune with `$01` = `$34` too. Otherwise its first values, such as the volume, go to the SID and are lost at the next frame.
- While `$01` is `$34`, the ROMs are off. An NMI then goes through `$FFFA` in RAM: put the address of an `RTI` there.
- If the tune uses ring modulation or sync, a voice also depends on the one before it: 1 on 3, 2 on 1, 3 on 2. An effect on that voice changes the sound of both.
- A tune that is called more than once per frame needs the routine in each call. The effects then run faster too.
- The frequency of an effect has only its high byte. That is enough for noises, but low notes are out of tune.

## verification
- Covers: PAL in VICE, with both SID models. Real hardware has not been run.
- The tune first runs alone for 192 frames. Then it runs 20 times more, with random effects on random voices. In every frame each voice without an effect must have exactly the same 7 values as in the tune alone. The shortest and the longest time must be as written.
- Then an explosion starts on voice 3 at 24 places in a long note. The envelope, read from ENV3, must be at 255 within 68 lines after the beginning of the third frame.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when everything is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the two frames of hard restart fails: the envelope was still 0 when it was read. A copy with `WAIT` = 0 passes the comparison with the tune.
- The sounds themselves are a matter of taste, and nobody has judged them here.

## links
- how a tune is made: [player.md](player.md)
- call it from an interrupt: [irq-music-player.md](irq-music-player.md)
- waveforms: [../sid/waveforms.md](../sid/waveforms.md)
- other parts of a game: [../game/README.md](../game/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- how the envelope can be late: [hard-restart.md](hard-restart.md)
- The code, the tune and the effects are this repository's own.
