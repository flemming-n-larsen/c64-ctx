---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Read the 1351 mouse: choose the port, turn its counter into movement, and its two buttons."
keywords: [1351 mouse, mouse, paddles, POTX, POTY, pointing device]
---

## facts
- The mouse gives its position as a counter from 0 to 63 in the paddle registers of the SID: X in `$D419`, Y in `$D41A`. It is in bits 1 to 6. Bits 0 and 7 mean nothing.
- The program subtracts the last value. The difference is the movement, and it is right as long as the mouse has moved less than 32 steps.
- The SID can measure only one port at a time. Bits 6 and 7 of `$DC00` choose it, the same bits that choose rows of the keyboard.
- The left button is the fire line of the port, and the right button is the line for up.

## lookup
| `$DC00` | the SID measures |
|---:|---|
| `$40` | port 1 |
| `$80` | port 2 |

| part | read | pressed |
|---|---|---|
| left button | fire: bit 4 of `$DC01` (port 1) or `$DC00` (port 2) | 0 |
| right button | up: bit 0 of the same | 0 |
| nothing connected | `$D419` and `$D41A` | `$FF` |

Paddles use the same two registers, one paddle each. Their value is from 0 to 255 and not a counter: use it as it is.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000
//! port1: mouse

* = $0810
// Choose the port that the SID measures: A = $40 for port 1, $80 for port 2
selectport: {
    sta $dc00
    ldx #0                      // the value is only right after 1.6 milliseconds
!:  nop
    dex
    bne !-                      // 1791 cycles
    rts
}

// How far did the mouse move? A = new value of $D419 or $D41A, X = 0 for X and 1 for Y.
// Out: A = movement, -32 to 31
moved: {
    lsr                         // bits 1 to 6 are the position; bits 0 and 7 say nothing
    and #%00111111
    tay
    sec
    sbc last,x
    and #%00111111              // around the end of the counter
    cmp #%00100000
    bcc !+
    ora #%11000000              // more than half a round: backwards
!:  pha
    tya
    sta last,x
    pla
    rts
}
last:   .byte 0, 0

// ---- test ----
start:
    TestInit()
    ldy #0                      // every start with every movement, and any value in bits 0 and 7
all:
    sty from
    lda #-32
    sta by
movements:
    lda from
    sta last
    clc
    adc by
    asl
    and #%01111110
    sta value
    jsr test_random
    and #%10000001
    ora value
    ldx #0
    jsr moved
    cmp by
    Equal()
    inc by
    lda by
    cmp #32
    bne movements
    ldy from
    iny
    cpy #64
    bne all

    lda #$40                    // the mouse is in port 1
    jsr selectport
    lda $d419
    cmp #$ff
    bne !+
    Fail()
!:  lda $d41a
    cmp #$ff
    bne !+
    Fail()
!:  lda #$80                    // there is nothing in port 2
    jsr selectport
    lda $d419
    and $d41a
    cmp #$ff
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
from:   .byte 0
by:     .byte 0
value:  .byte 0

#import "measure.asm"
```

## constraints
- The port MUST be chosen again and again, since the keyboard routine of the KERNAL changes `$DC00`. The manual asks for more than 1.6 milliseconds before the value is right. `selectport` waits 1.8, so choose the port once and keep it, if the KERNAL interrupt is off.
- Read the mouse in every frame. Between two reads it may move at most 31 steps.
- When the right button is held while the C64 is switched on, the 1351 acts as a joystick.
- The direction of Y is the opposite of the screen: the mouse counts up when it moves away from you. Subtract Y.
- The buttons look like keys to the KERNAL when the mouse is in port 1, as a joystick does: see [joystick.md](joystick.md).

## verification
- Covers: the calculation and the choice of the port, in VICE. Real hardware has not been run.
- 4096 cases: every start with every movement from −32 to 31, and any value in bits 0 and 7.
- A mouse that stands still in port 1: both values are there when port 1 is chosen, and `$FF` comes back with port 2.
- No moving mouse was run, and no button. Those facts come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong sign for movement backwards.

## links
- joystick: [joystick.md](joystick.md)
- SID registers: [../sid/registers.md](../sid/registers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- original manual: [Commodore 1351 Mouse User's Manual](https://www.vincenzoscarpa.it/biblioteca/manuali/eng/c64/Commodore64-1351-Mouse-Users-Guide.pdf): counter, bits, buttons, joystick mode
- The code is this repository's own.
