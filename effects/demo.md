---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A demo from start to end: two parts with fades, and music and scroller that never stop."
keywords: [demo, demo structure, parts, script, fade, transition, intro, sequencer]
---

## facts
- **The script** is the main program, and reads like one: start part 1, fade in, wait 256 frames, fade out, start part 2. It has nothing else to do, so it can wait.
- **The interrupts** are the same in all parts: one below the picture for everything that moves, and one for the scroller. They never stop, so the music does not either.
- **A part** is three routines: a start, one for every frame, and an end. The interrupt calls the middle one through an address that the script changes.
- **The fade** is one table of 16 colors, calculated for each frame. Parts read all colors from it and need no code for the fade.
- **Between parts** everything is black and no part is called. Here the next one is loaded or unpacked, while music and scroller go on.
- Order inside a frame: music first, so that it always comes at the same time. Then the part, from the top of the picture and down. Last, what has no hurry.

## lookup
| raster line (PAL) | what |
|---:|---|
| 251 | music, part, fade, scroller |
| 301, or 181 in the next frame | finished: part 1, part 2 |
| 242 | `$D016` for the scroller |

| to add | where |
|---|---|
| a part | three routines, one place in `part_low` and `part_high`, and some lines in the script |
| a split or open border in one part | its own lines and vectors: let the start of the part put them in the chain |
| a larger tune | `music`, and its start in `setup`: [../music/player.md](../music/player.md) |
| parts from disk | after `part1_exit`, with a loader that works while interrupts run: [../tools/irq-loaders.md](../tools/irq-loaders.md) |

## pictures
| part 1 | part 2 |
|---|---|
| ![A title with a light running over it, and eight balls on a wave](../images/demo-1.png) | ![Plasma in large blocks, with the scroller below](../images/demo-2.png) |

## examples
The whole program: [../examples/effects/demo.asm](../examples/effects/demo.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
.const SCROLL_ROW = 24
.const TITLE_ROW = 8
.const PLASMA_ROW = 3
.const PLASMA_ROWS = 16
.const BOTTOM = 251             // the main interrupt: below the picture
.const SPLIT = 242              // the last line above the scroller
.const STEPS = 5                // brightness 0 to 4; 4 is all black
// ...
// ---- the script: the whole demo, read from top to bottom ----
start:
    jsr setup
    jsr part1_init              // while everything is black
    ldx #1
    jsr use_part
    jsr fade_in
    lda #4                      // 4 * 64 frames: 5 seconds
    jsr wait
    jsr fade_out
    ldx #0                      // no part: only music and scroller, and the main program has time.
    jsr use_part                // Here the next part is loaded or unpacked
    jsr part1_exit
part2_start:
    jsr part2_init
    ldx #2
    jsr use_part
    jsr fade_in
    lda #4
    jsr wait
    jsr fade_out
    ldx #0
    jsr use_part
    jsr part2_exit
the_end:
    jsr test
    jmp *                       // or from the beginning again, or a reset

// ---- help for the script ----
wait: {                         // A * 64 frames
    asl
    asl
    sta left
next:
    lda #16
    jsr frames
    dec left
    bne next
    rts
left: .byte 0
}
frames: {                       // A frames
    clc
    adc frame
!:  cmp frame
    bne !-
    rts
}
use_part: {                     // X = part. Both bytes change between two interrupts
    sei
    lda part_low,x
    sta part_call
    lda part_high,x
    sta part_call+1
    cli
    lda #1                      // it has been called once when this returns
    jmp frames
}
fade_in: {
    ldx #STEPS
!:  dex
    stx level
    lda #4
    jsr frames
    ldx level
    bne !-
    rts
}
fade_out: {
!:  inc level
    lda #4
    jsr frames
    lda level
    cmp #STEPS - 1
    bne !-
    lda #2                      // until the black colors are on the screen
    jmp frames
}
```

## constraints
- All work in the interrupt MUST end before line 242. Otherwise the scroller comes a frame late and the music loses a beat.
- A new part MUST NOT be seen before it is ready. Start it while `level` is at its darkest.
- Each part MUST clean up: sprites, modes, and the screen. The next one begins with what the last one left.
- Memory: two parts are in memory at the same time during a change, unless the first one ends before the next is loaded.
- The KERNAL is off, and RESTORE only runs an `RTI`. So the `LOAD` of the KERNAL cannot be used here without switching it on.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- At the end, the number of calls to the music is compared with the number of frames that a CIA timer has counted: no frame was lost, also not during the change.
- The pictures are not compared, because they change all the time.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when no frame was lost. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that waits in the interrupt until line 249.

## links
- interrupts in a chain: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- fade table: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- text at the bottom: [scrolltext.md](scrolltext.md), and the end: [credits.md](credits.md)
- plasma with more colors: [plasma.md](plasma.md), [line-plasma.md](line-plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
