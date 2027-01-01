---
type: reference
domain: toolchains
granularity: recipe
verified: vice
summary: "How much time a frame has left: colors in the border, or counters that leave the border alone."
keywords: [raster time, free time, border color, profiling, cycle budget, lost frame, debugging, CIA timer]
---

# See how much time is left
How to find out how long your routines take and how much of the frame is free. Colors in the border show it at once. When an effect needs the border itself, the program can measure the time and show numbers.

## facts
- A PAL frame has 312 lines of 63 cycles, which is 19,656 cycles. Bad lines and sprites take some of them: [../vic/timing.md](../vic/timing.md).
- Change the border color when a routine starts, and the height of the stripe is its time. Give each routine its own color, and you see who uses the time.
- An interrupt can come in the middle of another routine. It reads `$D020` first, sets its own color and puts the old one back, so its stripe lies inside the other one.
- The eye misses a stripe that is longer in one frame of 64. A program that keeps the highest number finds it.
- What counts is the worst frame. If that one fits, they all do.
- When an effect uses the border, there are three other places to look: the raster line where the work ends, a CIA timer, and a counter in the main program.

## lookup
| method | tells | costs | needs |
|---|---|---|---|
| border color | lines, for each routine | 6 cycles per change | the border |
| raster line at the end | lines from a known start | 45 to 51 cycles per frame | nothing |
| CIA timer | cycles of one piece of code | 69 to 84 cycles each time | timer B of CIA 2 |
| counter in the main program | free time of the whole frame, in steps of 8 cycles | 35 to 41 cycles per frame | a main program with nothing else to do |
| flag for work that is not ready | lost frames | a few cycles | nothing |
| [stopwatch of VICE](vice.md#time-a-piece-of-code-without-changing-it) | cycles of any piece of code | nothing | VICE |

The costs contain `JSR` and `RTS` and the code that keeps the highest or lowest number.

## examples
### one color for each routine
The whole program: [../examples/toolchains/raster-time.asm](../examples/toolchains/raster-time.asm)

![Stripes in the border: red, green with a yellow one inside it, blue, and red once more below the text](../images/raster-time-colors.png)

Red, green and blue are three routines that run after each other. Yellow is an interrupt that comes while the green one works. The same work is shown in red twice: beside the text it takes 34 lines, and below it only 32, because there are no [bad lines](../concepts/vic-bad-lines.md).

```kickass excerpt
.macro Stripe(color) {          // 6 cycles
    lda #color
    sta $d020
}
```

The interrupt gives the color back:

```kickass excerpt
irq: {                          // a routine that interrupts another one
    pha
    txa
    pha
    lda $d020                   // remember whose color it was
    pha
    Stripe(YELLOW)
    ldx #100
!:  inc $03
    dex
    bne !-
    pla
    sta $d020                   // and give it back
    lda #1
    sta $d019
    pla
    tax
    pla
    rti
}
```

### when an effect uses the border
The whole program: [../examples/toolchains/free-time.asm](../examples/toolchains/free-time.asm). It changes the border every 16 lines. Its work starts in line 251, and one frame in 64 takes longer than the others.

![A border with many colors, and four hexadecimal numbers in the top line of the screen](../images/free-time.png)

The numbers are hexadecimal: `69` = 105 lines and `1934` = 6452 cycles for the longest work, `0545` = 1349 × 8 = 10,792 free cycles in the worst frame, and `00` lost frames.

The raster line where the work ends, counted from the line where it began:

```kickass excerpt
line_end: {
!:  lda $d011                   // bit 7 is bit 8 of the line
    ldx $d012
    cmp $d011                   // it changed between the two: read again
    bne !-
    asl                         // into the carry
    txa
    bcs below                   // line 256 to 311
    cpx #START
    bcs same
    adc #312 - START            // a line of the next frame
    bcc check
    lda #255
    bcs check
below:
    adc #256 - START - 1        // the carry is set
    bcc check
same:
    sbc #START
check:
    cmp most_lines
    bcc !+
    sta most_lines
!:  rts
}
```

The timer. Call `timer_start` before the work and `timer_end` after it:

```kickass excerpt
timer_start:
    lda #$ff
    sta $dd06
    sta $dd07
    lda #%00011001              // load it, start it, count once
    sta $dd0f
    rts
timer_end: {                    // keeps the highest number
    lda #0
    sta $dd0f
    lda #<$ffff - 17            // 17 = the calls of these two routines. JSR and RTS of the work count
    sec
    sbc $dd06
    tax
    lda #>$ffff - 17
    sbc $dd07
    cmp most_cycles+1
    bcc old
    bne new
    cpx most_cycles
    bcc old
new:
    stx most_cycles
    sta most_cycles+1
old:
    rts
}
```

The main program counts while it has nothing to do. Once per frame the interrupt reads the counter, keeps the lowest number and sets it to 0:

```kickass excerpt
idle:                           // 8 cycles each time
    inc free
    bne idle
    inc free+1
    jmp idle
```

To notice a lost frame, the interrupt sets a flag when the work starts and clears it when the work is done. If the flag is still set at the next start, the frame was lost: see `busy` and `lost` in the program.

## constraints
- Stripes need a part of the frame that can be seen. Work in the lines above and below the visible border leaves no stripe there.
- A stripe contains the time of every interrupt that comes meanwhile. So do the line and the timer.
- `line_end` is right for work of up to 255 lines on PAL. NTSC has other numbers of lines.
- The timer counts to 65,535 cycles, more than three frames.
- The counter does not see free time that is spent waiting inside a routine, such as a loop that waits for a line.
- Keep some time free. Music players do not take equally long in every frame: [../music/irq-music-player.md](../music/irq-music-player.md).
- Take the measuring out of the finished program, or keep it behind a `.if`, so it costs nothing.

## verification
- Covers: PAL, in VICE. Real hardware has not been run.
- The lines where the stripes end are measured in `raster-time.asm`.
- `free-time.asm` checks its own numbers after 200 frames: the cycles must be exactly 6452, which is also what the trace of VICE's monitor gave. It then makes the long frame longer than a whole frame, and the lost one must be counted.
- The costs were measured once with the same trace.
- `scripts/test-vice.ps1` runs both programs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that keeps the lowest number of cycles in place of the highest fails the test, as it should.

## links
- cycles per line with bad lines and sprites: [../vic/timing.md](../vic/timing.md)
- programs that test themselves: [self-testing.md](self-testing.md)
- the monitor and its stopwatch: [vice.md](vice.md)
- save cycles: [../optimization/speed.md](../optimization/speed.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the examples of this page.
- The code is this repository's own.
