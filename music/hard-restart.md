---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Make every note start in time: two frames of rest, and GATE before the envelope."
keywords: [hard restart, ADSR bug, envelope delay, GATE, note start]
---

## facts
- The envelope has a counter that runs from 0 up to the step time of the chosen speed (see [../sid/envelope.md](../sid/envelope.md)). When a shorter time is chosen and the counter is past it already, it goes on to 32768 before it starts again. That is 33 ms, 1.7 frames: the note comes late.
- It happens when attack, decay or release become faster, also when GATE changes from release to attack.
- **Hard restart:** two frames before the note, set the envelope to 0 and GATE off. Any wait is over when the note starts, and the voice is silent.
- **One frame is not enough**, because 32768 cycles are longer than one.
- **Set GATE first and then the envelope.** The usual other way round can wait 32768 cycles again: a slow release is chosen for a short moment, and the counter passes the time of a fast attack.

![Red: the second and third note start late, at a level that never falls. Green: every note starts at once from silence](../images/hard-restart.png)

The envelope of a voice that gets a new note every five frames. Red: only GATE off and on. Green: with hard restart.

## lookup
Attack 0 or 3, after a note that is held. The worst of 32 starts, at random moments:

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=61000000 sid=6581,8580

.const AD = $09                 // attack 0, decay 9
.const SR = $a9                 // sustain 10, release 9
.const WAVE = %00010000         // triangle, GATE off
.const bitmap = $2000
.const curve = $5000
.const p = $fb

* = $0810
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

// ---- test: 256 notes that start at a random moment, each one restarted 8 frames later ----
.const count = $02
.const x = $03
.const tick = $05
.const kind = $06

start:
    TestInit()
    lda #0
    sta count
notes:
    jsr test_random             // the frames do not start with the notes
    tax
!:  ldy #15
!:  dey
    bne !-
    dex
    bne !--
    jsr note
    ldx #8
    jsr frames
    jsr restart
    ldx #2
    jsr frames
    lda $d41c                   // it is silent now
    Equal()
    jsr note
    ldx #0
!:  inx                         // 11 cycles for each turn
    lda $d41c
    cmp #255
    bne !-
    cpx #212                    // 255 steps of 9 cycles
    Less()
    dec count
    bne notes

    jsr pictures
    jsr test_line
    jsr test_line
shot:                           //! image: pal=8ffd61b2406eb260
                                //! picture: images/hard-restart.png
    jsr test_line
passed:                         //! pal: line=100 hits>=1
    jmp *-3

frames:
    jsr test_line
    dex
    bne frames
    rts

// ---- the picture: ENV3 every 16 lines. Above without restart, below with it ----
pictures: {
    ldx #0
!:  lda #LIGHT_RED << 4
    sta $0400,x
    sta $0500,x
    lda #LIGHT_GREEN << 4
    sta $0600,x
    sta $0700,x
    lda #0
    .for (var i = 0; i < 32; i++) sta bitmap+i*$100,x
    inx
    beq !+
    jmp !-
!:  lda #BLACK
    sta $d020
    lda #$18
    sta $d018
    lda #0
    sta kind
    jsr record
    inc kind
    jsr record
    lda #$3b
    sta $d011
    rts
}
record: {
    jsr restart
    ldx #3
    jsr frames
    lda #0
    sta tick
    sta x
    sta x+1
dot:
    ldy #16
line:
    lda $d012
!:  cmp $d012
    beq !-
    lda $d012
    cmp #60
    bne !+
    bit $d011
    bmi !+
    jsr player
!:  dey
    bne line
    lda $d41c
    sta to: curve
    inc to
    bne !+
    inc to+1
!:  inc x
    bne !+
    inc x+1
!:  lda x+1
    beq dot
    lda x
    cmp #<320
    bne dot
    lda #<curve
    sta to
    sta plot.from
    lda #>curve
    sta to+1
    sta plot.from+1
    lda #0
    sta x
    sta x+1
!:  jsr plot
    inc x
    bne !-
    inc x+1
!:  jsr plot
    inc x
    lda x
    cmp #<320
    bne !-
    rts
}
player: {                       // a new note every 5 frames
    inc tick
    lda tick
    cmp #4                      // two frames before
    bne !+
    lda kind
    beq !+
    jmp restart
!:  lda tick
    cmp #6
    beq new
    cmp #1
    bne done
    jmp note
new:
    lda #1
    sta tick
    lda kind
    bne !+
    lda #WAVE                   // only GATE off and on again
    sta $d412
!:  jmp note
done:
    rts
}
plot: {                         // a column from the level down
    lda from: curve
    inc from
    bne !+
    inc from+1
!:  lsr
    lsr
    eor #$ff
    clc
    adc #80+1                   // line 80 is 0 in the first picture
    ldy kind
    beq !+
    clc
    adc #104
!:  tay
    lda #81
    ldx kind
    beq !+
    lda #185
!:  sta end
next:
    lda row_low,y
    sta p
    lda row_high,y
    sta p+1
    lda x
    and #$f8
    clc
    adc p
    sta p
    lda p+1
    adc x+1
    sta p+1
    lda x
    and #7
    tax
    lda bits,x
    sty keep
    ldy #0
    ora (p),y
    sta (p),y
    ldy keep: #0
    iny
    cpy end: #0
    bcc next
    rts
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1
}
row_low:  .fill 200, <(bitmap + (i >> 3) * 320 + (i & 7))
row_high: .fill 200, >(bitmap + (i >> 3) * 320 + (i & 7))
.errorif * > bitmap, "the program reaches the bitmap"

#import "measure.asm"
```

## constraints
- The player MUST know the next note two frames before it starts.
- The voice is silent for up to two frames before each note. With fast notes that can be heard. Then use a longer decay instead of a new note, or change only the frequency.
- A note MUST be longer than two frames.
- The example uses voice 3, because only its envelope can be read. For voice 1 and 2 the addresses are 14 and 7 lower.

## verification
- Covers: the restart of voice 3 and the picture with both SID models, in VICE. Real hardware has not been run.
- 256 notes that start at random moments: each is silent before it starts, and is at full level in time.
- The table was measured outside this test, with the same routines in another order.
- The picture is drawn from ENV3 by the program. `image:` locks it.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all 256 notes start in time. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that sets the envelope before GATE.

## links
- all envelope times: [../sid/envelope.md](../sid/envelope.md)
- in a player: [player.md](player.md)
- play a note: [../sid/play-note.md](../sid/play-note.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Classic Hard-Restart and About ADSR in Generally](https://codebase64.net/doku.php?id=base:classic_hard-restart_and_about_adsr_in_generally) — CC BY-NC-SA 4.0
