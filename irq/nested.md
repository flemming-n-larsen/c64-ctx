---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Long work in an interrupt that other interrupts can break into, with a guard."
keywords: [nested interrupts, re-entrant, CLI in interrupt, guard, long work, priority]
---

# Long work in an interrupt
How to do long work in an interrupt and still let other interrupts come on time. A guard keeps the work from starting again before it has ended.

## facts
- While an interrupt runs, the CPU lets no other IRQ in. Long work below the picture then delays the split in the next picture.
- The handler can let the next one in itself. It [acknowledges](overview.md) the interrupt, sets line and vector for the next one, and then uses `CLI`. From there on the next interrupt can break in and do its short work, and then the long work goes on.
- This gives three levels: short interrupts that must be on time, work for each frame, and a main program that gets the time that is left.
- **The guard:** when the work takes longer than a frame, the same interrupt comes again before the work has ended. A counter shows this, and the new interrupt leaves at once. One round of work is lost, but nothing breaks.
- Put A, X and Y on the stack. An interrupt that saves them in fixed places loses them when another one of the same kind breaks in.

## lookup
| order in the handler | |
|---:|---|
| 1 | save A, X, Y on the stack |
| 2 | what must happen now: colors, scroll |
| 3 | line and vector of the next interrupt, acknowledge |
| 4 | busy? Then leave |
| 5 | mark as busy, `CLI`, the long work, `SEI`, mark as free |
| 6 | restore, `RTI` |

| in the example | |
|---|---:|
| work, three times of four | about 15,400 cycles |
| work, each fourth time | about 30,800 cycles: more than the 19,656 of a PAL frame |
| frames for 200 rounds of work | 250 |
| splits in these 250 frames | 250, all on line 100 |

## examples
The whole program: [../examples/irq/nested.asm](../examples/irq/nested.asm)

The most important lines:

```kickass excerpt
.const SPLIT = 100
.const BELOW = 251
// ...
split:
    pha                         // on the stack, never in fixed places
    lda #BLUE
    sta $d021
    inc splits
    lda #<below
    sta $fffe
    lda #>below
    sta $ffff
    lda #BELOW
    sta $d012
    asl $d019
    pla
    rti

below:
    pha
    txa
    pha
    tya
    pha
    lda #BLACK
    sta $d021
    inc frames
    lda #<split                 // first everything for the next interrupt
    sta $fffe
    lda #>split
    sta $ffff
    lda #SPLIT
    sta $d012
    asl $d019
    lda busy                    // is the work of an earlier frame still going on?
    bne leave
    inc busy
    cli                         // from here the split can come
    jsr work
    sei
    dec busy
leave:
    pla
    tay
    pla
    tax
    pla
    rti
```

## constraints
- The next interrupt MUST be ready before `CLI`: line, vector and `$D019`. Otherwise the old one comes again at once.
- Work in the interrupt and the main program MUST NOT use the same bytes in zero page, unless one of them saves them.
- The long work MUST NOT write the registers that the short interrupts change. Put the values in a table, and let the short ones copy them.
- Each level takes at least 6 bytes of the stack: 3 for the interrupt and 3 for A, X and Y. Each `JSR` takes 2 more.
- With the KERNAL vector `$0314` it works the same way, but A, X and Y are on the stack already.
- An NMI can break in at any time, with or without `CLI`.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- After 200 rounds of work the program checks that 250 frames have passed, that each of them had its split, and that the stack pointer is unchanged.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the counts are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the guard fails the test, as it should.

## links
- a game loop without long interrupts: [../tasks/game-loop.md](../tasks/game-loop.md)
- work in every second frame: [../game/half-rate.md](../game/half-rate.md)
- how interrupts reach the program: [overview.md](overview.md)
- several programs in turn: [cooperative-threads.md](cooperative-threads.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
- idea: codebase64.net, [Rant 9](https://codebase64.net/doku.php?id=base:rant9), by Cadaver — CC BY-NC-SA 4.0
