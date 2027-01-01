---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A demo from start to end: two parts with fades, and music and scroller that never stop."
keywords: [demo, demo structure, parts, script, fade, transition, intro, sequencer]
---

# A small demo from start to end
Two parts with fades between them, while the music and a scroller run all the time. Use it as a starting point to see how the pieces of a demo fit together and where to add your own.

## facts
- **The script** is the main program, and you can read it from top to bottom: start part 1, fade in, wait 256 frames, fade out, start part 2. The main program has nothing else to do, so it can simply wait.
- **The interrupts** are the same in all parts. One comes below the picture and handles everything that moves. The other is for the scroller. They never stop, so the music does not stop either.
- **A part** is three routines: one to start it, one to run in every frame, and one to end it. The interrupt calls the middle one through an address that the script changes.
- **The fade** is one table of 16 colors, calculated again in each frame. Parts read all their colors from this table, so they need no code of their own for the fade.
- **Between parts** everything is black and no part is called. This is the time to load or unpack the next part, while music and scroller go on.
- Inside a frame, the music comes first, so that it always plays at the same time. Then comes the part, working from the top of the picture downwards. Anything that is not urgent comes last.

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
| parts from disk | after `part1_exit`, with a loader that works while interrupts run: [../drive/load-picture.md](../drive/load-picture.md) |

## pictures
| part 1 | part 2 |
|---|---|
| ![A title with a light running over it, and eight balls on a wave](../images/demo-1.png) | ![Plasma in large blocks, with the scroller below](../images/demo-2.png) |

## examples
The whole program: [../examples/effects/demo.asm](../examples/effects/demo.asm)

The most important lines:

```kickass excerpt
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
// ...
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
```

## constraints
- All work in the interrupt MUST end before line 242. Otherwise the scroller is a frame late and the music misses a beat.
- A new part MUST NOT be seen before it is ready. Start it while `level` is at its darkest.
- Each part MUST clean up after itself: sprites, modes, and the screen. The next part starts with whatever the last one left behind.
- During a change, two parts are in memory at the same time, unless the first one ends before the next is loaded.
- The KERNAL is switched off, and RESTORE only runs an `RTI`. To use the KERNAL's `LOAD` here, you must switch the KERNAL on first.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- At the end, the program compares the number of calls to the music with the number of frames that a CIA timer has counted. No frame was lost, not even during the change of part.
- The pictures are not compared, because they change all the time.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when no frame was lost. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits in the interrupt until line 249 fails the test, as it should.

## links
- interrupts in a chain: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- fade table: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- the scroller at the bottom: [scrolltext.md](scrolltext.md), and text for the end: [credits.md](credits.md)
- plasma with more colors: [plasma.md](plasma.md), [line-plasma.md](line-plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
