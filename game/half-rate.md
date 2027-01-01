---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Game logic in every second frame, and movement in every frame: half the work, same smoothness."
keywords: [interpolation, half rate, 25 Hz logic, smooth movement, frame time]
---

## facts
- The logic of a game, such as movement, walls and enemies, can run 25 times per second. The player does not see it when the picture still moves 50 times.
- Each object has an old and a new place. In one frame it is shown at the new place, and in the next one halfway to the next new place.
- Halfway is one addition and one `ROR`: the carry of the addition goes in as the top bit. So bytes up to 255 work without a second byte.
- Speeds are written for two frames. An odd speed, such as 3, gives steps of 1 and 2 pixels in turn.
- The more the logic does, the more this saves: the logic costs half, and only the addition is new.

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
| 4th frame | add twice: first halfway, then halfway of that. Movement is straight for 4 frames, and the joystick answers later |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000

.const COUNT = 8                // objects
// The walls. Each way between them must be a whole number of steps
.const X_MIN = 24
.const X_MAX = 24 + 216
.const Y_MIN = 50
.const Y_MAX = 50 + 144

* = $0810
// One step of the game, every second frame: new places, and the old ones are kept.
logic: {
    ldx #COUNT-1
next:
    lda x_new,x
    sta x_old,x
    clc
    adc x_speed,x
    sta x_new,x
    cmp #X_MIN
    beq turn_x
    cmp #X_MAX
    bne !+
turn_x:
    lda #0                      // at a wall: the other way
    sec
    sbc x_speed,x
    sta x_speed,x
!:  lda y_new,x
    sta y_old,x
    clc
    adc y_speed,x
    sta y_new,x
    cmp #Y_MIN
    beq turn_y
    cmp #Y_MAX
    bne !+
turn_y:
    lda #0
    sec
    sbc y_speed,x
    sta y_speed,x
!:  dex
    bpl next
    rts
}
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

// ---- test: 2000 frames. The places must be those of a game that runs its logic in every frame ----
.const left = $02
start:
    TestInit()
    jsr logic
    lda #0
    sta left
    sta left+1
all:
    jsr frame
    ldx #COUNT*2 - 1            // the plain way: half the speed, in every frame
each:
    lda want,x
    clc
    adc speed,x
    sta want,x
    cmp low_wall,x
    beq turn
    cmp high_wall,x
    bne !+
turn:
    lda #0
    sec
    sbc speed,x
    sta speed,x
!:  lda want,x                  // x and y of each sprite in turn, as in the VIC-II
    cmp $d000,x
    Equal()
    dex
    bpl each
    inc left
    bne !+
    inc left+1
!:  lda left+1
    cmp #>2000
    bne again
    lda left
    cmp #<2000
    beq timing
again:
    jmp all
timing:
    jsr test_reset
    Timed(show_half)
    Cycles(256, 256)
    Timed(show_new)
    Cycles(128, 128)
    ldy #200
!:  Timed(logic)
    dey
    bne !-
    Cycles(505, 529)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
want:      .for (var i = 0; i < COUNT; i++) .byte X_MIN + 12 + i*24, Y_MIN + 132 - i*12
speed:     .byte 1,3, 2,2, 3,1, 1,2, 2,3, 3,1, 1,1, 2,3
low_wall:  .fill COUNT*2, (i & 1) == 0 ? X_MIN : Y_MIN
high_wall: .fill COUNT*2, (i & 1) == 0 ? X_MAX : Y_MAX
#import "measure.asm"
```

## constraints
- The joystick is read by the logic, so the answer comes up to two frames later.
- Check collisions in the logic, with the new places. With high speeds objects can pass through each other: 25 checks per second instead of 50.
- An object that jumps, such as a new enemy, MUST get the same old and new place. Otherwise it is shown once in the middle of its jump.
- Here the logic MUST end within one frame. For longer logic, keep a third place, or let it run as the long work in [../irq/nested.md](../irq/nested.md).
- X is at most 255 in the example. For the whole screen, halve 9 bits.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- In 2000 frames, all 16 places are compared in each frame with a game that moves the same objects at half the speed in every frame.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that loses the top bit.

## links
- the loop around it: [../tasks/game-loop.md](../tasks/game-loop.md)
- positions: [positions.md](positions.md)
- long work in an interrupt: [../irq/nested.md](../irq/nested.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.- idea: codebase64.net, [Rant 9](https://codebase64.net/doku.php?id=base:base:rant9) — CC BY-NC-SA 4.0
