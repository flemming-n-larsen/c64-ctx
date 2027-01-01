---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Long work in an interrupt that other interrupts can break into, with a guard."
keywords: [nested interrupts, re-entrant, CLI in interrupt, guard, long work, priority]
---

## facts
- While an interrupt runs, the CPU lets no other IRQ in. Long work below the picture then delays the split in the next picture.
- The handler can open the door itself: acknowledge the interrupt, set line and vector for the next one, and then `CLI`. From there on, the next interrupt breaks in, does its short work, and the long work goes on.
- This gives three levels: short interrupts that must be on time, work for each frame, and a main program with the time that is left.
- **The guard:** when the work takes longer than a frame, the same interrupt comes again before it has ended. A counter tells this, and the new one leaves at once. One round of work is lost, but nothing breaks.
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
The program is complete.

```kickass
// Long work in an interrupt that other interrupts can break into. A color split stays in its place.
BasicUpstart2(start)
//! run: cycles=14000000

.const SPLIT = 100
.const BELOW = 251

* = $0810
start:
    sei
    lda #$35                    // no KERNAL
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<split
    sta $fffe
    lda #>split
    sta $ffff
    lda #SPLIT
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // the lowest level: whatever has time
    inc idle
    bne main
    inc idle+1
    jmp main

split:                          //! pal: line=100 hits>=500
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

below:                          //! pal: line=251 hits>=500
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

work:                           // about 15000 cycles, and each fourth time about 30000
    inc works
    ldy #12
    lda works
    and #3
    bne !+
    ldy #24
!:  ldx #0
wait:
    dex
    bne wait
    dey
    bne wait
    jsr test
    rts

busy:   .byte 0
frames: .byte 0
splits: .byte 0
works:  .byte 0
idle:   .word 0

// ---- test: after 200 times of work, 250 frames have gone, and each had its split ----
test: {
    lda works
    cmp #200
    bne ok
    lda frames
    cmp #250
    bne bad
    lda splits                  // equal, or one more: the next split has come too
    sec
    sbc frames
    cmp #2
    bcs bad
    tsx                         // and the stack is as it was
    cpx stack
    bne bad
    lda #0
    sta works
    sta frames
    sta splits
passed:                         //! pal: line=147 hits>=2
    rts
ok: tsx
    stx stack
    rts
bad:
    lda #RED
    sta $d020
    jmp bad
stack: .byte 0
}
```

## constraints
- The next interrupt MUST be ready before `CLI`: line, vector and `$D019`. Otherwise the old one comes again at once.
- Work in the interrupt and the main program MUST NOT use the same bytes in page zero, unless one of them saves them.
- The long work MUST NOT write the registers that the short interrupts change. Put the values in a table, and let the short ones copy them.
- Each level takes at least 6 bytes of the stack: 3 for the interrupt and 3 for A, X and Y, and 2 for each `JSR`.
- With the KERNAL vector `$0314` it works the same way: A, X and Y are on the stack already.
- An NMI can break in at any time, with or without `CLI`.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- After 200 rounds of work the program checks that 250 frames have gone, that each of them had its split, and that the stack pointer is unchanged.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the counts are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the guard.

## links
- a game loop without long interrupts: [../tasks/game-loop.md](../tasks/game-loop.md)
- work in every second frame: [../game/half-rate.md](../game/half-rate.md)
- how interrupts reach the program: [overview.md](overview.md)
- several programs in turn: [cooperative-threads.md](cooperative-threads.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.- idea: codebase64.net, [Rant 9](https://codebase64.net/doku.php?id=base:base:rant9) — CC BY-NC-SA 4.0
