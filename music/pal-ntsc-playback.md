---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Play a PAL tune at the right speed on NTSC, and the other way round."
keywords: [PAL, NTSC, tempo, CIA timer, music speed]
---

# Play a tune at the right speed on PAL and NTSC
A tune made for PAL plays too fast on an NTSC machine, and an NTSC tune plays too slowly on PAL. This page shows how to keep the speed with a timer, and gives the timer values.

## facts
- A tune that is called once per frame plays 50 times per second on PAL and 60 on NTSC. A PAL tune is therefore 19 % too fast on NTSC.
- To keep the speed, call play from a CIA timer instead of the raster line. The timer counts how many cycles a frame of the *other* system lasts on this one.
- The pitch is a separate problem. The same number in the SID sounds 3.8 % higher on NTSC. For the right pitch the tune needs another note table: see [../sid/frequency-table.md](../sid/frequency-table.md).
- The calls from a timer move over the screen from frame to frame. Raster effects that need an exact place must not be stopped by them.

## lookup
| tune for | computer | timer | cycles between calls |
|---|---|---:|---:|
| PAL | PAL | `$4CC7` | 19656 |
| PAL | NTSC | `$4FB3` | 20404 |
| NTSC | NTSC | `$42C6` | 17095 |
| NTSC | PAL | `$4054` | 16469 |

In 512 frames of the computer there were 428 or 429 calls for a PAL tune on NTSC, and 611 or 612 for an NTSC tune on PAL.

## examples
The test uses a play routine that only counts.

The whole program: [../examples/music/pal-ntsc-playback.asm](../examples/music/pal-ntsc-playback.asm)

The most important lines:

```kickass excerpt
// Cycles between two calls, minus 1: how long a frame of the tune's own system is, on this one
.function Timer(frame, clock, here) .return round(frame * here / clock) - 1
timer_low:  .byte <Timer(PAL_FRAME, PAL, PAL), <Timer(PAL_FRAME, PAL, NTSC)
            .byte <Timer(NTSC_FRAME, NTSC, PAL), <Timer(NTSC_FRAME, NTSC, NTSC)
timer_high: .byte >Timer(PAL_FRAME, PAL, PAL), >Timer(PAL_FRAME, PAL, NTSC)
            .byte >Timer(NTSC_FRAME, NTSC, PAL), >Timer(NTSC_FRAME, NTSC, NTSC)

// X = 0: a PAL tune. X = 2: an NTSC tune.
start_music: {
    sei
    jsr system                  // carry: this is NTSC
    bcc !+
    inx
!:  lda timer_low,x
    sta $dc04
    lda timer_high,x
    sta $dc05
    lda #%10000001              // CIA 1 timer A makes the interrupt
    sta $dc0d
    lda #%00010001
    sta $dc0e
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    cli
    rts
}
irq:
    jsr play
    lda $dc0d                   // this interrupt is handled
    jmp $ea81

// Carry set: 262 or 263 lines, NTSC. Carry clear: 312 lines, PAL.
system: {
!:  bit $d011                   // wait for line 256
    bpl !-
!:  lda $d012
    bit $d011
    bpl !+                      // line 0
    tay
    jmp !-
!:  cpy #20                     // the last line: 261, 262 or 311
    lda #0
    rol
    eor #1
    lsr
    rts
}
```

## constraints
- The timer value is one less than the number of cycles.
- `system` waits for the end of a frame. It MUST run once at the start, with interrupts off.
- When the tune and the computer use the same system, the raster interrupt is better. It always comes at the same place on the screen.
- With the timer, the time between a raster effect and the music changes. Leave enough free time everywhere.
- The oldest NTSC chips have shorter lines, and other countries had other clocks. They were not measured.

## verification
- Covers: the speed on PAL and NTSC, in VICE. Real hardware has not been run.
- Both kinds of tune were run on both systems. The number of calls in 512 frames is the right one.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the number of calls is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that calculates the ratio the wrong way round fails the test, as it should.

## links
- find out if it is PAL or NTSC: [../vic/variants.md](../vic/variants.md)
- play a tune: [irq-music-player.md](irq-music-player.md)
- CIA timers: [../io/cia1.md](../io/cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: codebase64.net, [Playing music on PAL and NTSC](https://codebase64.net/doku.php?id=base:playing_music_on_pal_and_ntsc), by FTC — CC BY-NC-SA 4.0. Its value for an NTSC tune on PAL is wrong, see [../sources/README.md](../sources/README.md).
