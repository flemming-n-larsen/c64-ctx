---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Play a PAL tune at the right speed on NTSC, and the other way round."
keywords: [PAL, NTSC, tempo, CIA timer, music speed]
---

## facts
- A tune that is called once per frame plays 50 times per second on PAL and 60 on NTSC: a PAL tune is 19 % too fast on NTSC.
- To keep the speed, call play from a CIA timer instead of the raster line. The timer counts how many cycles a frame of the *other* system lasts on this one.
- The pitch is another matter. The same number in the SID is 3.8 % higher on NTSC. For the right pitch the tune needs another note table: see [../sid/frequency-table.md](../sid/frequency-table.md).
- A timer call moves over the screen from frame to frame. Raster effects that need an exact place must not be stopped by it.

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

```kickass
BasicUpstart2(start)
//! run: cycles=25000000

.const PAL = 985248             // cycles per second
.const NTSC = 1022727
.const PAL_FRAME = 312 * 63
.const NTSC_FRAME = 263 * 65

* = $0810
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

// ---- test: count the calls in 512 frames ----
.const mode = $02
play:
    inc calls
    bne !+
    inc calls+1
!:  rts
calls: .word 0

start:
    lda #0
    sta mode
both:
    ldx mode
    jsr start_music
    jsr line
    sei
    lda #0
    sta calls
    sta calls+1
    cli
    ldx #0
!:  jsr line
    jsr line
    dex
    bne !-
    sei
    jsr system
    lda mode
    adc #0
    tax
    lda calls
    sec
    sbc right_low,x
    tay
    lda calls+1
    sbc right_high,x
    bne wrong
    cpy #2                      // the right number, or one more
    bcs wrong
    lda mode
    eor #2
    sta mode
    bne both
    lda #GREEN
    sta $d020
!:  jsr line
passed:                         //! pal: line=101 hits>=1
                                //! ntsc: line=101 hits>=1
    jmp !-
wrong:
    lda #RED
    sta $d020
    jmp *-3
line: {
    lda #100
!:  cmp $d012
    bne !-
!:  cmp $d012
    beq !-
    rts
}
// 512 frames of this system, in frames of the tune's system
right_low:  .byte <512, <428, <611, <512
right_high: .byte >512, >428, >611, >512
```

## constraints
- The timer value is one less than the number of cycles.
- `system` waits for the end of a frame. It MUST run once at the start, with interrupts off.
- On the same system, the raster interrupt is better: it always comes at the same place on the screen.
- With the timer, the time between a raster effect and the music changes. Leave enough free time everywhere.
- The oldest NTSC chips have shorter lines, and other countries had other clocks. They were not measured.

## verification
- Covers: the speed on PAL and NTSC, in VICE. Real hardware has not been run.
- Both kinds of tune on both systems: the number of calls in 512 frames is the right one.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the number of calls is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that calculates the ratio the wrong way round.

## links
- find the system: [../vic/variants.md](../vic/variants.md)
- play a tune: [irq-music-player.md](irq-music-player.md)
- CIA timers: [../io/cia1.md](../io/cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- idea: codebase64.net, [Playing music on PAL and NTSC](https://codebase64.net/doku.php?id=base:playing_music_on_pal_and_ntsc) — CC BY-NC-SA 4.0. Its value for an NTSC tune on PAL is wrong, see [../sources/INDEX.md](../sources/INDEX.md).
