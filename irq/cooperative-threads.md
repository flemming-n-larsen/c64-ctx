---
type: reference
domain: irq
granularity: concept
verified: vice
summary: "Several endless programs at once: each has a part of the stack; switched by interrupt or by JSR."
keywords: [threads, cooperative threads, multitasking, context switch, stack slice, yield]
---

## facts
- The state of a program is its registers, its return addresses on the stack, and the stack pointer. Give each program its own part of the stack, and a change of the stack pointer changes the program.
- Switched by interrupt: the handler saves the registers on the stack of the running program, changes the stack pointer, and `RTI` returns into the next program.
- Switched by the programs: each one calls `JSR yield` where it can wait. `RTS` returns into the next program.
- A new program needs a stack that looks as if it had been stopped before.

## lookup
| | by interrupt | by `JSR yield` |
|---|---|---|
| cycles for one change | 71–72, and the start of the interrupt | 42–43, `JSR` and `RTS` included |
| start of the stack for a new program | address, flags, `A`, `X`, `Y` | address minus 1 |
| when it changes | at any instruction | only at the call |
| registers | kept | lost |
| a program in an endless loop | the others still run | the others stop |

All programs share the 256 bytes of the stack. Three programs with 64 bytes each leave 64 bytes free.

## examples
Switched by a raster interrupt, once per frame:

```kickass
// Three endless programs share the CPU. A raster interrupt changes to the next one every frame.
BasicUpstart2(start)

.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread
.const LINE    = 251

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<switch
    sta $fffe
    lda #>switch
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    .for (var t = 1; t < THREADS; t++) {
        .var top = $1ff - t*SLICE
        lda #>thread(t)         // the frame that an interrupt would have left
        sta top
        lda #<thread(t)
        sta top - 1
        lda #0                  // flags, A, X, Y
        .for (var i = 2; i < 6; i++) sta top - i
        lda #<(top - 6)
        sta pointer + t
    }
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    ldx #$ff                    // thread 0 starts here, with the top slice
    txs
    cli
    jmp thread0

switch:                         //! pal: line=251 cycle=9-15 hits>=1000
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

.function thread(n) { .return List().add(thread0, thread1, thread2).get(n) }

thread0:                        // three counters on the screen
    inc $0400
    bne thread0
round0:                         //! pal: line=0-311 hits>=1000
    inc $0401
    jmp thread0
thread1:
    inc $0428
    bne thread1
round1:                         //! pal: line=0-311 hits>=1000
    inc $0429
    jmp thread1
thread2:
    inc $0450
    bne thread2
round2:                         //! pal: line=0-311 hits>=1000
    inc $0451
    jmp thread2

current: .byte 0
pointer: .fill THREADS, 0
```

Switched by the programs:

```kickass
// Three endless programs share the CPU. Each one gives it away with JSR YIELD.
BasicUpstart2(start)

.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread

* = $0810
start:
    sei
    .for (var t = 1; t < THREADS; t++) {
        .var top = $1ff - t*SLICE
        lda #>(thread(t) - 1)   // the return address that JSR would have left
        sta top
        lda #<(thread(t) - 1)
        sta top - 1
        lda #<(top - 2)
        sta pointer + t
    }
    ldx #$ff
    txs
    jmp thread0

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

.function thread(n) { .return List().add(thread0, thread1, thread2).get(n) }

thread0:                        //! run: cycles=10000000
                                //! pal: line=0-311 hits>=1000
    inc $0400
    jsr yield
    jmp thread0
thread1:                        //! pal: line=0-311 hits>=1000
    inc $0402
    jsr yield
    jmp thread1
thread2:                        //! pal: line=0-311 hits>=1000
    inc $0404
    jsr yield
    jmp thread2

current: .byte 0
pointer: .fill THREADS, 0
```

## constraints
- A program's part of the stack MUST hold its deepest `JSR` chain, its own pushes and, when it is switched by interrupt, 6 bytes for the saved state.
- Zero page and all other memory are shared. Two programs that use the same routine with fixed work addresses can destroy each other's values when they are switched by interrupt.
- With the switch by interrupt, a second interrupt handler uses the stack part of the program that is running.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs both examples in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The first example was also run with programs that check `A`, `X`, `Y` and the stack in every round, two calls deep: no error in 864 changes and about 29,000 rounds. A copy with one missing `TAY` gave errors in all three. The test does not repeat this.
- The test was seen to fail on a copy where the switch always picks the first program.

## links
- raster interrupt: [raster-interrupt.md](raster-interrupt.md)
- vectors: [overview.md](overview.md)
- game loop: [../tasks/game-loop.md](../tasks/game-loop.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples on this page.
- background: Threads on the 6502, listed on codebase64.net [Interrupts and timing](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0
