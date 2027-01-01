---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "A game loop with a frame interrupt that keeps its speed when a frame is lost."
keywords: [game loop, frame sync, frameskip, main loop, joystick]
---

# A game loop
The main loop of a game: wait for a new frame, draw, calculate the next step, and start again. This one keeps the speed of the game even when a frame is lost.

## facts
- An interrupt counts frames. The main loop waits until the number changes, so it runs once per frame and starts just below the picture.
- Draw first. Move sprites and change the screen right after the wait, before the beam comes back to the top. Then calculate the next step.
- When the work takes longer than a frame, frames are lost. A loop that calculates one step per picture then runs in slow motion. This one calculates one step for every frame that has gone. The player only sees fewer pictures.
- Keep the interrupt short. Put music and screen splits in it, but not the game.

## lookup
| order | what | when |
|---:|---|---|
| 1 | wait for a new frame number | |
| 2 | draw what was calculated before | line 252 and on |
| 3 | one step of the game for every frame since last time | |
| 4 | back to 1 | |

| | frames per second | cycles per frame |
|---|---:|---:|
| PAL | 50 | 19656 |
| NTSC | 60 | 17095 |

## examples
The whole program: [../examples/tasks/game-loop.asm](../examples/tasks/game-loop.asm)

The most important lines:

```kickass excerpt
// The game loop
loop:
    lda frames                  // wait for the next frame
!:  cmp frames
    beq !-
draw:
    lda x                       // first the picture, while the beam is below the screen
    sta $d000
    lda y
    sta $d001
    inc draws
catchup:                        // then one step of the game for every frame that has gone
    jsr step
    inc done
    lda done
    cmp frames
    bne catchup
    jsr test
    jmp loop

// One step: 1/50 second of the game on PAL
step: {
    lda $dc00                   // joystick in port 2; 0 = pressed
    lsr
    bcs !+
    dec y
!:  lsr
    bcs !+
    inc y
!:  lsr
    bcs !+
    dec x
!:  lsr
    bcs !+
    inc x
!:  inc steps
    rts
}

irq:                            // once per frame
    asl $d019
    inc frames
    jmp $ea81                   // the KERNAL's way back

x: .byte 0
y: .byte 0
frames: .byte 0                 // counted by the interrupt
done:   .byte 0                 // frames the game has calculated
steps:  .byte 0
```

## constraints
- A step MUST take less than a frame on average, or the game never catches up.
- When the loop calculates two steps for one picture, objects move twice as far. Check collisions in every step, not only when drawing.
- The game runs 20 % faster on NTSC, because there are more frames. Count steps, or skip every sixth one there.
- `$D011` bit 7 is bit 8 of the interrupt line, and MUST be 0 for line 251.

## verification
- Covers: the order and the count of steps and pictures, on PAL in VICE. Real hardware has not been run.
- First the program runs 100 frames with enough time, and the number of steps equals the number of pictures. Then it loses a frame or two after every fourth picture. There are still 100 steps for 100 frames, but fewer than 90 pictures. The drawing starts in line 252 every time.
- No joystick was moved in the test. How to read it: [../io/keyboard-with-joysticks.md](../io/keyboard-with-joysticks.md).
- `scripts/test-vice.ps1` runs the program. `draw:` must come in line 252, and `passed:` is only reached when the counts are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that calculates one step per picture fails the test, as it should.

## links
- logic in every second frame only: [../game/half-rate.md](../game/half-rate.md)
- interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- sprites: [../sprites/display.md](../sprites/display.md)
- score: [../game/scoring.md](../game/scoring.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
