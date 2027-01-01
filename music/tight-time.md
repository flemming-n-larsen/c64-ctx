---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Music beside a heavy effect: a queue of finished frames, or recorded SID registers; measured."
keywords: [raster time, music player, register queue, recorded registers, SID stream, heavy effect, ghost registers]
---

# Music when the effect needs nearly all the time
A music player does not take the same time in every frame. This page shows two ways to keep its slow frames away from an effect: calculate the notes in advance, or record them. Both play exactly what the player plays.

## facts
- The effect must leave room for the slowest call of the player, even if most calls are much shorter. Our [small player](player.md) takes 562 cycles on average and 1249 at most.
- **A queue.** The player runs when there is time and puts the values for the SID in a queue, several frames ahead. Once per frame, a short routine copies one set to the SID. That routine always takes the same time.
- With a queue, the average counts. The four slowest calls in a row took 2818 cycles, which is 705 per frame and not 1249.
- **A record.** The program plays the tune once without sound and writes down which registers change. After that, the player is not needed any more.
- A record must keep the order of the writes: GATE first, then the envelope. See [hard-restart.md](hard-restart.md).
- A tune called in every second frame gives every other frame free, but each call takes as long as before. The tune must be written for it, or it plays at half speed.

## lookup
Cycles per frame with the player of this repository:

| method | shortest | longest | memory |
|---|---:|---:|---|
| the player itself | 393 | 1249 | its code and the tune |
| queue: to the SID, in every frame | 193 | 193 | 24 bytes for each frame in the queue |
| queue: one frame in advance, when there is time | 484 | 1340 | the player and the tune as well |
| record | 112 | 616 | 11,070 bytes for 768 frames, or 14.4 per frame |

The record is long because this tune changes the pulse width of all voices in every frame. Its first frame writes all registers and is the longest.

Other ways, from people who write players:

| way | by |
|---|---|
| start a note over several frames: go to the next pattern in one frame, and read the note in the next | Cadaver |
| leave out vibrato and pulse changes in frames that read new notes | Cadaver |
| write the code three times, once for each voice, in place of a loop | Cadaver |
| a player without vibrato and arpeggio that takes one raster line, 63 cycles | Linus Åkesson |

## examples
The whole program: [../examples/music/tight-time.asm](../examples/music/tight-time.asm)

![Colored bars close together over the whole width of the picture, with black above and below](../images/tight-time.png)

Its effect calculates 36 bars in three frames of four and is ready in line 48, two lines before the bars begin. There is no time for the player. In the fourth frame the bars stand still, and the program calculates four frames of music.

The queue. `regs` holds the 24 values that the player wants to write:

```kickass excerpt
// Call it when there is time: calculates one frame more. Carry set: the queue is full
ahead: {
    lda filled
    cmp #SLOTS
    bcc !+
    rts
!:
    jsr play                    // without its own copy to the SID, see start
    ldx place
    .for (var i = 0; i < 24; i++) {
        lda regs + i
        sta queue + i*SLOTS,x
    }
    inx
    txa
    and #SLOTS - 1
    sta place
    inc filled
    clc
    rts
place: .byte 0
}
// Call it once per frame, always in the same line
from_queue: {
    lda filled
    bne !+
    rts                         // empty: the last notes go on
!:
    ldx place: #0
    .for (var v = 0; v < 21; v += 7) .for (var i = 0; i < 7; i++) {
        lda queue + (v + ORDER.get(i))*SLOTS,x
        sta $d400 + v + ORDER.get(i)
    }
    inx
    txa
    and #SLOTS - 1
    sta place
    dec filled
    rts
}
filled: .byte 0
queue:  .fill 24*SLOTS, 0
```

The record:

```kickass excerpt
// Each frame: how many registers, then number and value of each. 255 = from the beginning
from_record: {
    ldy #0
    lda (q),y
    bpl !+
    lda #<RECORD
    sta q
    lda #>RECORD
    sta q+1
    lda (q),y
!:  sta count
    beq done
next:
    iny
    lax (q),y                   // the number of the register
    iny
    lda (q),y
    sta $d400,x
    dec count
    bne next
done:
    tya                         // to the next frame
    sec
    adc q
    sta q
    bcc !+
    inc q+1
!:  rts
count: .byte 0
}
```

## constraints
- The player must write to normal memory and not to the SID. The player here does that, and its copy to the SID is switched off with one `RTS`. For a finished tune, switch the I/O chips off while it runs, so that it writes to the RAM behind them: see [tune-integration.md](tune-integration.md).
- The queue must never be empty. Then the last notes go on, and the tune gets slower.
- The queue makes everything later that depends on the tune. A sound effect that goes through the player is heard only when its frame comes out of the queue. Start effects at the exit: see [sound-effects.md](sound-effects.md).
- A player that writes to one register twice in a call does not fit, because only the last value is kept.
- A record must be as long as the whole tune until everything repeats. Here the notes repeat after 192 frames and the pulse width after 256, so the record has 768 frames. The arpeggio starts again at the end of the record, and the player alone would go on with the next note of it.
- `from_record` uses the unofficial instruction [`LAX`](../optimization/secret-opcodes.md).
- The volume and the filter are not in the record, and the player here sets them only once.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- The program compares both methods in 1536 frames, while the queue holds between one and eight frames: all 21 registers are the same each time. It also checks the cycles of every call.
- In the demo, the calculation must end in line 48 in every frame, and the queue must never be empty.
- With the player called directly in place of the queue, the same calculation ended in line 51 to 54. The bars then missed their first line, and 1464 pictures were shown in place of 2563. This was tried once, as were the average and the four slowest calls in a row.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that always plays the same place of the queue fails the test, as it should.

## links
- a player with source code: [player.md](player.md)
- how much time is left: [../toolchains/raster-time.md](../toolchains/raster-time.md)
- finished tunes: [irq-music-player.md](irq-music-player.md)
- an effect that needs all lines: [../sprites/full-screen.md](../sprites/full-screen.md)

## sources
- Cadaver (Lasse Öörni): [Building a musicroutine](https://cadaver.github.io/rants/music.html)
- Linus Åkesson: [Air on a Rasterline](https://www.linusakesson.net/music/sidstuff/air-on-a-rasterline.php), 2013
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The code and the tune are this repository's own.
