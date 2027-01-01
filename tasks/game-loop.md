---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "A game loop with a frame interrupt that keeps its speed when a frame is lost."
keywords: [game loop, frame sync, frameskip, main loop, joystick]
---

## facts
- An interrupt counts frames. The main loop waits until the number changes, so it runs once per frame and starts just below the picture.
- Draw first: move sprites and change the screen right after the wait, before the beam comes back to the top. Then calculate the next step.
- When a frame takes too long, frames are lost. A loop that calculates one step per picture then runs in slow motion. This one calculates one step for every frame that has gone, and only shows fewer pictures.
- Keep the interrupt short. Music and splits belong there; the game does not.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=20000000

.const LINE = 251               // first line below the screen

* = $0810
start:
    sei
    lda #$7f                    // only the raster interrupt
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda $d011
    and #$7f
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    ldx #62                     // a square sprite, in the middle
    lda #$ff
!:  sta $0340,x
    dex
    bpl !-
    lda #$0340 / 64
    sta $07f8
    lda #1
    sta $d015
    sta $d027
    lda #172
    sta x
    lda #140
    sta y
    lda frames
    sta done
    cli

// The game loop
loop:
    lda frames                  // wait for the next frame
!:  cmp frames
    beq !-
draw:                           //! pal: line=252 hits>=100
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
draws:  .byte 0

// ---- test: 100 frames with time enough, then 100 where every fourth picture takes two frames ----
test: {
    lda heavy
    bne late
    lda steps                   // time enough: one step for each picture
    cmp draws
    bne bad
    cmp #100
    bcc ok
    inc heavy
    lda #0
    sta steps
    sta draws
    rts
late:
    lda draws
    and #3
    bne !+
    lda #2                      // lose one frame
    clc
    adc done
wait:
    cmp frames
    bne wait
!:  lda steps
    cmp #100
    bcc ok
    lda draws                   // fewer pictures, but still a step for each frame
    cmp #90
    bcs bad
    lda #0
    sta steps
    sta draws
passed:                         //! pal: line=252-254 hits>=3
    lda #5                      // green border
    sta $d020
ok: rts
bad:
    lda #2
    sta $d020
    jmp bad
heavy: .byte 0
}
```

## constraints
- A step MUST take less than a frame on average, or the game never catches up.
- A step that is calculated twice for one picture moves an object twice as far. Check collisions in every step, not only when drawing.
- The game runs 20 % faster on NTSC, because there are more frames. Count steps, or skip every sixth one there.
- `$D011` bit 7 is bit 8 of the interrupt line, and MUST be 0 for line 251.

## verification
- Covers: the order and the count of steps and pictures, on PAL in VICE. Real hardware has not been run.
- 100 frames with time enough: the number of steps equals the number of pictures. Then a frame or two are lost after every fourth picture: still 100 steps for 100 frames, but fewer than 90 pictures. The drawing starts in line 252 every time.
- No joystick was moved in the test. Reading it: [../io/keyboard-with-joysticks.md](../io/keyboard-with-joysticks.md).
- `scripts/test-vice.ps1` runs the program. `draw:` must come in line 252, and `passed:` is only reached when the counts are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that calculates one step per picture.

## links
- logic in every second frame only: [../game/half-rate.md](../game/half-rate.md)
- interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- sprites: [../sprites/display.md](../sprites/display.md)
- score: [../game/scoring.md](../game/scoring.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
