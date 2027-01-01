// Explained in io/cia1.md: CIA 1: timers, real-time clock, interrupts, keyboard and sticks; stopwatch and clock code.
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
