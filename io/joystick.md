---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Read a joystick with new presses only, move an object, and keep the keyboard out of it."
keywords: [joystick, fire button, control port, newly pressed, edge detection, move with joystick]
---

## facts
- Port 2 is at `$DC00` and port 1 at `$DC01`. Five bits, and a `0` means pressed.
- Port 1 uses the lines where the keyboard is read. The KERNAL takes a stick in port 1 for keys. Use port 2 for one player.
- Port 2 uses the lines that choose a row of the keyboard. Write `$FF` to `$DC00` first, or the chosen row looks like a direction.
- A menu or a jump needs the moment when fire is pressed, not that it is held. The routine gives both.

## lookup
| bit | pressed when 0 |
|---:|---|
| 0 | up |
| 1 | down |
| 2 | left |
| 3 | right |
| 4 | fire |

### What the KERNAL sees when a stick is in port 1
| stick | `$DC01` | `$CB` | key |
|---|---:|---:|---|
| up | `$FE` | `$40` | none |
| down | `$FD` | `$39` | `←` |
| left | `$FB` | `$32` | `CTRL` + `;` |
| right | `$F7` | `$3B` | `2` |
| fire | `$EF` | `$3C` | `SPACE` |

## examples
The whole program: [../examples/io/joystick.asm](../examples/io/joystick.asm)

The most important lines:

```kickass excerpt
// Read the stick in port 2, once per frame.
// Out: now = what is held, new = what was just pressed. Here a 1 means pressed:
// bit 0 up, 1 down, 2 left, 3 right, 4 fire
readstick: {
    lda #$ff                    // no row of the keyboard, or it looks like the stick
    sta $dc00
    lda port: $dc00
    eor #$ff
    and #%00011111
    tax
    eor now                     // what is different ...
    stx now
    and now                     // ... and held now
    sta new
    rts
}
now:    .byte 0
new:    .byte 0

// Move an object with the stick: one pixel in X and Y, up to the edges
move: {
    lda now
    lsr
    bcc !+
    dec y
!:  lsr
    bcc !+
    inc y
!:  lsr
    bcc !+
    dec x
!:  lsr
    bcc !+
    inc x
!:  rts
}
x:      .byte 100
y:      .byte 100
```

## constraints
- Read once per frame. If the routine runs more often, `new` is gone before the game has seen it.
- When the interrupt of the KERNAL runs, it also writes `$DC00`. Read the stick inside your own interrupt, or with `SEI`.
- Two opposite directions can come at the same time from a broken stick or from keys. `move` then stands still.
- Keys and sticks together need care: see [keyboard-with-joysticks.md](keyboard-with-joysticks.md).

## verification
- Covers: the routines and the key table, in VICE. Real hardware has not been run.
- Six frames with a stick that the test moves: held, new, and the place of the object. Then the five lines of port 1, each pulled down while the KERNAL reads the keyboard.
- The sticks are simulated by the test.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that reports a held button again and again.

## links
- with keyboard: [keyboard-with-joysticks.md](keyboard-with-joysticks.md)
- mouse and paddles: [mouse-1351.md](mouse-1351.md)
- game loop: [../tasks/game-loop.md](../tasks/game-loop.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt): names of the registers
- The code is this repository's own.
