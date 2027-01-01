---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "CIA 1: timers, real-time clock, interrupts, keyboard and sticks; stopwatch and clock code."
keywords: [CIA1, 6526, timer, stopwatch, time of day clock, alarm, interrupt, ICR]
---

# CIA 1: timers, clock and interrupts
CIA 1 is a chip with two timers and a real-time clock. The keyboard and the joysticks are connected to it too. Here you can look up its registers and find code for a stopwatch and for the clock.

## facts
- CIA 1 has two timers, a real-time clock, and two ports for keyboard and joysticks. The IRQ of the KERNAL comes from it too. CIA 2 is the same chip: see [cia2.md](cia2.md).
- A timer counts down by one in every cycle. If it starts at the number n, it ends every **n + 1** cycles and then begins again.
- Timer B can count how often timer A ends. Together they can measure up to 71 minutes, exact to the cycle.
- The time of day clock (TOD) gets its beat from the mains, 50 or 60 Hz. It keeps running while the drive loads and while interrupts are off.
- When you read `$DC0D`, you see which events have happened. Reading also clears them all at once.

## lookup
| address | name | read | write |
|---:|---|---|---|
| `$DC00` | port A | joystick 2 | row of the keyboard |
| `$DC01` | port B | keyboard, joystick 1 | |
| `$DC02`, `$DC03` | directions of A and B | | 1 = output. Normal: `$FF` and `$00` |
| `$DC04`, `$DC05` | timer A, low and high | what is left | start value |
| `$DC06`, `$DC07` | timer B, low and high | what is left | start value |
| `$DC08` | tenths | the clock goes on | the clock starts |
| `$DC09` | seconds | BCD | BCD |
| `$DC0A` | minutes | BCD | BCD |
| `$DC0B` | hours, bit 7 = PM | the values are held | the clock stops |
| `$DC0C` | serial port | byte | byte |
| `$DC0D` | interrupts | what has happened | what may interrupt |
| `$DC0E` | control of timer A | | |
| `$DC0F` | control of timer B | | |

### `$DC0D`
| bit | event |
|---:|---|
| 0 | timer A has ended |
| 1 | timer B has ended |
| 2 | alarm of the clock |
| 3 | serial port has sent or received a byte |
| 4 | FLAG line: here the signal from the tape recorder |
| 7 | read: one of them made an interrupt. Write: 1 = switch the given bits on, 0 = switch them off |

Write `$7F` to switch all interrupts off. Write `$81` to let timer A interrupt.

### `$DC0E` and `$DC0F`
| bit | 1 | 0 |
|---:|---|---|
| 0 | timer runs | timer stands |
| 1 | the timer moves bit 6 (A) or 7 (B) of port B | port B is normal |
| 2 | turn that bit over | a pulse of one cycle |
| 3 | once, then stop | again and again |
| 4 | load the start value now | |
| 5 | A: count the CNT line | count cycles |
| 6 | A: serial port sends | receives |
| 7 | A: clock for 50 Hz | 60 Hz |
| 5–6 | B: `%00` cycles, `%01` CNT, `%10` ends of timer A, `%11` the same while CNT is high | |
| 7 | B: `$DC08`–`$DC0B` set the alarm | they set the clock |

| `$DC0E` | meaning |
|---:|---|
| `$11` | load, run again and again |
| `$19` | load, run once |

## examples
The whole program: [../examples/io/cia1.asm](../examples/io/cia1.asm)

The most important lines:

```kickass excerpt
// Stopwatch: timer A counts cycles, timer B counts the ends of timer A. Up to 71 minutes.
startwatch: {
    lda #0
    sta $dd0e                   // stop both
    sta $dd0f
    lda #$ff
    sta $dd04
    sta $dd05
    sta $dd06
    sta $dd07
    lda #%01010001              // B: count A, load, start
    sta $dd0f
    lda #%00010001              // A: count cycles, load, start
    sta $dd0e
    rts
}
// The cycles since startwatch go to time, low byte first
.const OWN = 17                 // what the two calls take themselves
stopwatch: {
    lda #0
    sta $dd0e
    sec
    lda #<$ffff - OWN
    sbc $dd04
    sta time
    lda #>$ffff - OWN
    sbc $dd05
    sta time+1
    lda #$ff
    sbc $dd06
    sta time+2
    lda #$ff
    sbc $dd07
    sta time+3
    rts
}
time: .dword 0
```

## constraints
- The KERNAL uses timer A of CIA 1 for its interrupt. The stopwatch uses CIA 2 instead, so that both can run.
- You cannot read the high and low byte of a running timer at the same moment. Stop the timer first, or use only one byte.
- You MUST read the hours first and the tenths last. After you read the hours, the clock seems to stand still until you read the tenths.
- After a reset the clock is set for 60 Hz. In Europe, set bit 7 of `$DC0E`, or the clock runs too slowly.
- Write the time as 12 hours with PM, not as 24 hours.
- `IOINIT` sets the clock back to 60 Hz, and so does RUN/STOP with RESTORE.
- The two ports have their own pages: [joystick.md](joystick.md) and [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md).

## verification
- Covers: timers, clock, alarm and events, in VICE. Real hardware has not been run.
- The stopwatch was run with nothing to measure and with 328,707 cycles.
- For the timers, the test checks the period, running once, the flag without an interrupt, and how the timer moves port B.
- The clock was run from 11:59:59 to noon. Holding the time and the alarm were tested too.
- The serial port, the CNT line and the tape line have not been tested.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with 100 instead of 99 in the timer fails the test, as it should.

## links
- interrupts: [../irq/overview.md](../irq/overview.md)
- the interrupt of the KERNAL: [../kernal/time-irq.md](../kernal/time-irq.md)
- cycle-exact code: [../irq/stable-timing.md](../irq/stable-timing.md)
- joystick: [joystick.md](joystick.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt): names of the registers. Its text has two bits turned around, see [../sources/README.md](../sources/README.md).
- The code is this repository's own.
