---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Game logic in every second frame, and movement in every frame: half the work, same smoothness."
keywords: [interpolation, half rate, 25 Hz logic, smooth movement, frame time]
---

# Game logic in every second frame
Calculate the game 25 times per second and still show smooth movement 50 times per second. This page shows how, and how much time it saves.

## facts
- The logic of a game, such as movement, walls and enemies, can run 25 times per second. The player does not notice, as long as the picture still moves 50 times.
- Each object has an old and a new place. One frame shows it at the new place, and the next frame shows it halfway to the next new place.
- To find the place halfway, you need one addition and one `ROR`. The `ROR` shifts the carry of the addition in as the top bit, so values up to 255 work without a second byte.
- Write the speeds for two frames. An odd speed, such as 3, gives steps of 1 and 2 pixels in turn.
- The logic costs half as much, and only the addition is new. So the more the logic does, the more you save.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `logic` | 8 objects, one step, turn at the walls |  |  | — | 505–529 |
| `show_half` | places halfway | `x_old`, `x_new`, `y_old`, `y_new` | sprites 0–7 | — | 256 |
| `show_new` | new places | `x_new`, `y_new` | sprites 0–7 | — | 128 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| cycles for two frames | |
|---|---:|
| logic in every frame | 2 × (529 + 128) = 1314 |
| logic in every second frame | 529 + 128 + 256 = 913 |

| logic every | what it is like |
|---:|---|
| 2nd frame | as smooth as every frame |
| 4th frame | add twice: first halfway, then halfway of that. Objects move in a straight line for 4 frames, and the joystick answers later |

## examples
The whole program: [../examples/game/half-rate.asm](../examples/game/half-rate.asm)

The most important lines:

```kickass excerpt
.const COUNT = 8                // objects
// ...
// Put the objects halfway between the old and the new places
show_half: {
    .for (var i = 0; i < COUNT; i++) {
        lda x_old + i
        clc
        adc x_new + i
        ror                     // (old + new) / 2, with the carry as bit 8
        sta $d000 + i*2
        lda y_old + i
        clc
        adc y_new + i
        ror
        sta $d001 + i*2
    }
    rts
}
// Put the objects at the new places
show_new: {
    .for (var i = 0; i < COUNT; i++) {
        lda x_new + i
        sta $d000 + i*2
        lda y_new + i
        sta $d001 + i*2
    }
    rts
}
// Once per frame, below the picture
frame: {
    lda odd
    eor #1
    sta odd
    beq !+
    jmp show_half
!:  jsr show_new
    jmp logic                   // the places for the next two frames
}
odd:     .byte 0
x_new:   .fill COUNT, X_MIN + 12 + i*24
y_new:   .fill COUNT, Y_MIN + 132 - i*12
x_old:   .fill COUNT, 0
y_old:   .fill COUNT, 0
x_speed: .byte 2, 4, 6, 2, 4, 6, 2, 4       // for each step, which is two frames
y_speed: .byte 6, 4, 2, 4, 6, 2, 2, 6
```

## constraints
- The logic reads the joystick, so the game answers up to two frames later.
- Check collisions in the logic, with the new places. There are 25 checks per second instead of 50, so at high speeds objects can pass through each other.
- An object that jumps, such as a new enemy, MUST get the same old and new place. Otherwise it is shown once in the middle of its jump.
- In this version the logic MUST end within one frame. If yours takes longer, keep a third place for each object, or run the logic like the long work in [../irq/nested.md](../irq/nested.md).
- In the example X is at most 255. To use the whole screen, halve 9 bits.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The program runs 2000 frames. In each one it compares all 16 places with a game that moves the same objects at half the speed in every frame.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that loses the top bit fails the test, as it should.

## links
- the loop around it: [../tasks/game-loop.md](../tasks/game-loop.md)
- positions: [positions.md](positions.md)
- long work in an interrupt: [../irq/nested.md](../irq/nested.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
- idea: codebase64.net, [Rant 9](https://codebase64.net/doku.php?id=base:rant9), by Cadaver — CC BY-NC-SA 4.0
