---
type: reference
domain: irq
granularity: concept
verified: vice
summary: "Several endless programs at once: each has a part of the stack; switched by IRQ, NMI or JSR."
keywords: [threads, cooperative threads, multitasking, context switch, stack slice, yield]
---

# Run several programs at once
How to let several endless programs (threads) share one CPU by giving each a part of the stack. An interrupt can switch between them, or each program can hand over at a point where it can wait.

## facts
- The state of a program is its registers, its return addresses on the stack, and the stack pointer. Give each program its own part of the stack. To change to another program, change the stack pointer.
- Switched by interrupt: the handler saves the registers on the stack of the running program and changes the stack pointer. `RTI` then returns into the next program.
- Switched by the programs: each one calls `JSR yield` where it can wait, and `RTS` returns into the next program.
- Switched by NMI: a timer of CIA 2 makes the change, and the IRQ stays free for the screen. An NMI can also come while the IRQ is running. The handler then finds the flag I = 1 in the saved flags and returns without a change, so the IRQ is never left half done.
- Before a program runs for the first time, its stack must look as if the program had been stopped before.

## lookup
| | by raster IRQ | by NMI | by `JSR yield` |
|---|---|---|---|
| cycles for one change | 71–72, and the start of the interrupt | 77–78, and the start of the interrupt | 42–43, `JSR` and `RTS` included |
| start of the stack for a new program | address, flags, `A`, `X`, `Y` | the same | address minus 1 |
| when it changes | at any instruction | at any instruction outside an IRQ | only at the call |
| registers | kept | kept | lost |
| a program in an endless loop | the others still run | the others still run | the others stop |

All programs share the 256 bytes of the stack. Three programs with 64 bytes each leave 64 bytes free.

## examples
This version switches by a raster interrupt, once per frame.

The whole program: [../examples/irq/cooperative-threads.asm](../examples/irq/cooperative-threads.asm)

The most important lines:

```kickass excerpt
.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread
.const LINE    = 251
// ...
switch:
    pha
    txa
    pha
    tya
    pha
    asl $d019
    ldy current
    tsx                         // keep the stack pointer of this thread
    txa
    sta pointer,y
    iny
    cpy #THREADS
    bne !+
    ldy #0
!:  sty current
    ldx pointer,y               // take the one of the next thread
    txs
switched:
    pla
    tay
    pla
    tax
    pla
nmi:
    rti
```

In this version the programs switch themselves.

The whole program: [../examples/irq/cooperative-threads-yield.asm](../examples/irq/cooperative-threads-yield.asm)

The most important lines:

```kickass excerpt
.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread
// ...
yield:                          // changes A, X and Y
    ldy current
    tsx
    txa
    sta pointer,y
    iny
    cpy #THREADS
    bne !+
    ldy #0
!:  sty current
    ldx pointer,y
    txs
back:
    rts                         // returns in the next thread
// ...
thread0:
    inc $0400
    jsr yield
    jmp thread0
thread1:
    inc $0402
    jsr yield
    jmp thread1
thread2:
    inc $0404
    jsr yield
    jmp thread2

current: .byte 0
pointer: .fill THREADS, 0
```

In this version a timer switches them with an NMI, and a raster interrupt draws a bar.

The whole program: [../examples/irq/threads-nmi.asm](../examples/irq/threads-nmi.asm)

The most important lines:

```kickass excerpt
switch:
    pha
    txa
    pha
    tya
    pha
    bit $dd0d                   // the next NMI can come
    tsx
    lda $0104,x                 // the flags of what was running
    and #%00000100
    bne during                  // I = 1: inside the raster interrupt, so go back to it
```

## constraints
- The NMI can delay the start of the raster interrupt by the length of its handler. For a stable raster, choose a period that fits in a frame, such as 9,828 cycles on PAL, and start the timer far from the line you use.
- A program that uses `SEI` is not switched while I = 1, just as if it were in the IRQ.
- The RESTORE key also makes an NMI. Here it only changes to the next program a little early.
- A program's part of the stack MUST hold its deepest `JSR` chain, its own pushes and, when it is switched by interrupt, 6 bytes for the saved state.
- Zero page and all other memory are shared. Two programs that use the same routine with fixed work addresses can destroy each other's values when they are switched by interrupt.
- With the switch by interrupt, a second interrupt handler uses the stack part of the program that is running.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The cycles for the change by NMI are counted from the instructions, without the two lines with `busy`, which belong to the test.
- In the version with the NMI, the three programs check `A`, `X`, `Y` and the stack in every round. The timer also came during the raster interrupt, which the test demands. A copy that changes programs there too fails, and so does a copy with one missing `TAY`.
- `scripts/test-vice.ps1` runs the examples in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The first example was also run with programs that check `A`, `X`, `Y` and the stack in every round, two calls deep. There was no error in 864 changes and about 29,000 rounds. A copy with one missing `TAY` gave errors in all three. The test of that example does not repeat this.
- A copy where the switch always picks the first program fails the test, as it should.

## links
- raster interrupt: [raster-interrupt.md](raster-interrupt.md)
- vectors: [overview.md](overview.md)
- game loop: [../tasks/game-loop.md](../tasks/game-loop.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- background: Threads on the 6502, listed on codebase64.net [Interrupts and timing](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0
