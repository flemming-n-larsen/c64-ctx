---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "CIA 1: timers, real-time clock, interrupts, keyboard and sticks; stopwatch and clock code."
keywords: [CIA1, 6526, timer, stopwatch, time of day clock, alarm, interrupt, ICR]
---

## facts
- CIA 1 has two timers, a real-time clock, two ports for keyboard and joysticks, and the IRQ of the KERNAL. CIA 2 is the same chip: see [cia2.md](cia2.md).
- A timer counts down with every cycle. With the number n it ends every **n + 1** cycles, and then begins again.
- Timer B can count how often timer A ends. Together they count up to 71 minutes, exact to the cycle.
- The time of day clock (TOD) follows the mains, 50 or 60 Hz. It goes on while the drive loads and while interrupts are off.
- Reading `$DC0D` gives the events and clears them all at once.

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

`$7F` switches everything off. `$81` lets timer A interrupt.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=11000000

* = $0810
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

// Real time. Set the clock to A hours, X minutes, Y seconds. All in BCD: $12 is twelve.
setclock: {
    pha
    lda $dc0e
    ora #$80                    // 50 Hz mains (Europe). Clear this bit for 60 Hz.
    sta $dc0e
    lda $dc0f
    and #$7f                    // the clock, not the alarm
    sta $dc0f
    pla
    sta $dc0b                   // hours: the clock stops
    stx $dc0a
    sty $dc09
    lda #0
    sta $dc08                   // tenths: the clock starts
    rts
}
// Read the clock: A hours (bit 7 = PM), X minutes, Y seconds
readclock: {
    lda $dc0b                   // hours first: the four values are held
    ldx $dc0a
    ldy $dc09
    bit $dc08                   // tenths last: they go on
    rts
}

// ---- test ----
.macro Time(cycles) {
    ldx #3
!:  lda time,x
    cmp expect,x
    Equal()
    dex
    bpl !-
    jmp over
expect: .dword cycles
over:
}
start:
    TestInit()
    jsr startwatch              // nothing in between: 0
    jsr stopwatch
    Time(0)
    jsr startwatch              // 2 + 2, then 256 loops of 256 * 5 - 1 + 5 cycles, - 1
    ldx #0
    ldy #0
!:  dey
    bne !-
    dex
    bne !-
    jsr stopwatch
    Time(4 + 256 * (256 * 5 - 1 + 5) - 1)

    // a timer with the number n ends every n + 1 cycles
    lda #0
    sta $dd0e
    sta $dd05
    lda #99
    sta $dd04
    lda #$11
    sta $dd0e
    ldx $dd04                   // the same point again 100 cycles later
    stx now
    jsr wait
    ldy $dd04
    cpy now
    Equal()

    // once: bit 3. The timer stops, and bit 0 goes back to 0
    lda $dd0d
    lda #$19
    sta $dd0e
    jsr wait
    jsr wait
    lda $dd0e
    and #1
    Equal()
    lda $dd04                   // the number is loaded again
    cmp #99
    Equal()
    lda $dd0d                   // the flag comes without an interrupt too
    cmp #1
    Equal()
    lda $dd0d                   // and the first read has cleared it
    Equal()

    // bits 1 and 2: the timer moves bit 6 of port B
    lda #$1f                    // once, turn the bit over
    sta $dd0e
    lda $dd01
    and #$40
    sta now
    jsr wait
    jsr wait
    lda $dd01
    and #$40
    cmp now
    bne !+
    Fail()
!:
    // the clock: 11:59:59 in the morning, and a second later it is noon
    lda #$11
    ldx #$59
    ldy #$59
    jsr setclock
    jsr readclock
    cmp #$11
    Equal()
    cpx #$59
    Equal()
    lda $dc0b                   // held: the value does not change now
    lda #60
    jsr frames
    lda $dc09
    cmp #$59
    Equal()
    lda $dc08
    jsr readclock
    cmp #$92                    // 12 + bit 7 = PM
    Equal()
    cpx #0
    Equal()
    cpy #0
    Equal()

    // the alarm
    lda $dc0d
    lda $dc0f
    ora #$80
    sta $dc0f
    lda #$92
    sta $dc0b
    lda #0
    sta $dc0a
    lda #$02
    sta $dc09
    lda #0
    sta $dc08
    lda $dc0d
    and #4
    Equal()                     // not yet
    lda #120
    jsr frames
    lda $dc0d
    and #4
    cmp #4
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
frames: {
    sta count
!:  jsr test_line
    dec count
    bne !-
    rts
count: .byte 0
}
wait:                           // 92 cycles with the JSR
    .fill 40, NOP
    rts
now:    .byte 0

#import "measure.asm"
```

## constraints
- The KERNAL uses timer A of CIA 1 for its interrupt. The stopwatch takes CIA 2, so that both can run.
- The high and low byte of a running timer cannot be read at the same moment. Stop it first, or use only one byte.
- Hours MUST be read first and tenths last. After reading the hours, the clock looks as if it stands still until the tenths are read.
- After a reset the clock is set for 60 Hz. In Europe set bit 7 of `$DC0E`, or it runs too slowly.
- Write the time with 12 hours and PM, not with 24.
- `IOINIT`, and so RUN/STOP with RESTORE, sets the clock back to 60 Hz.
- The two ports have their own pages: [joystick.md](joystick.md) and [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md).

## verification
- Covers: timers, clock, alarm and events, in VICE. Real hardware has not been run.
- The stopwatch with nothing and with 328,707 cycles. Period, run once, the flag without an interrupt, the move of port B. The clock from 11:59:59 to noon, holding it, and the alarm.
- The serial port, the CNT line and the tape line were not run.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with 100 instead of 99 in the timer.

## links
- interrupts: [../irq/overview.md](../irq/overview.md)
- the interrupt of the KERNAL: [../kernal/time-irq.md](../kernal/time-irq.md)
- cycle-exact code: [../irq/stable-timing.md](../irq/stable-timing.md)
- joystick: [joystick.md](joystick.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt): names of the registers. Its text has two bits turned around, see [../sources/INDEX.md](../sources/INDEX.md).
- The code is this repository's own.
