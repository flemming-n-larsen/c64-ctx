---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Read the 1351 mouse: choose the port, turn its counter into movement, and its two buttons."
keywords: [1351 mouse, mouse, paddles, POTX, POTY, KoalaPad, drawing tablet]
---

# The 1351 mouse
How to read the Commodore 1351 mouse in its normal mode: choose its port, turn its counter into movement, and read the two buttons.

## facts
- You read the mouse through the paddle registers of the SID: X in `$D419` and Y in `$D41A`. Each holds a counter from 0 to 63 in bits 1 to 6. Ignore bits 0 and 7.
- To find out how far the mouse has moved, subtract the last value you read. The answer is right as long as the mouse has moved less than 32 steps.
- The SID can only measure one port at a time. You choose the port with bits 6 and 7 of `$DC00`, which also select rows of the keyboard.
- The left button works like the fire button of a joystick, and the right button like pushing the stick up.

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

Paddles use the same two registers, one paddle each. A paddle gives a position from 0 to 255, so you can use the value as it is.

The KoalaPad, a drawing tablet, works like two paddles: the place of the pen across is in `$D419`, and the place up and down in `$D41A`.

| KoalaPad | read, like a joystick | pressed |
|---|---|---|
| left button | left: bit 2 of `$DC01` (port 1) or `$DC00` (port 2) | 0 |
| right button | right: bit 3 of the same | 0 |

## examples
The whole program: [../examples/io/mouse-1351.asm](../examples/io/mouse-1351.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- An Ultimate 64 with a serial number below about 3000 gives a low value for the KoalaPad, wherever the pen is, unless some resistors on the board are changed.
- While the KERNAL interrupt runs, you MUST choose the port again before each read, because the keyboard routine changes `$DC00`. With the interrupt off, choose it once and leave it.
- After you choose a port, the manual asks you to wait more than 1.6 milliseconds before the value is right. `selectport` waits 1.8.
- Read the mouse in every frame. It may move at most 31 steps between two reads.
- If you hold the right button while you switch the C64 on, the 1351 acts as a joystick.
- Y runs the opposite way from the screen: the count goes up when the mouse moves away from you. Subtract Y instead of adding it.
- In port 1 the buttons look like key presses to the KERNAL, just as a joystick does there. See [joystick.md](joystick.md).

## verification
- Covers: the calculation and the choice of the port, in VICE. Real hardware has not been run.
- The calculation was run in 4096 cases: every start with every movement from −32 to 31, and any value in bits 0 and 7.
- The port was tested with a mouse standing still in port 1. Both values are there when port 1 is chosen, and port 2 gives `$FF`.
- The KoalaPad of VICE was run once in port 1. Both values are there, and no button is pressed. Its buttons come from the source of VICE, and a pen has not been moved.
- A moving mouse and the buttons have not been tested. Those facts come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the wrong sign for backward movement fails the test, as it should.

## links
- joystick: [joystick.md](joystick.md)
- SID registers: [../sid/registers.md](../sid/registers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- original manual: [Commodore 1351 Mouse User's Manual](https://www.vincenzoscarpa.it/biblioteca/manuali/eng/c64/Commodore64-1351-Mouse-Users-Guide.pdf): counter, bits, buttons, joystick mode
- KoalaPad: VICE, [mouse_paddle.c](https://github.com/VICE-Team/svn-mirror/blob/main/vice/src/joyport/mouse_paddle.c). On the Ultimate 64: [Joystick Ports](https://1541u-documentation.readthedocs.io/en/latest/hardware/joyport.html)
- The code is this repository's own.
