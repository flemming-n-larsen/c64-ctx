---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Jump to handler number A, four ways, in 11 to 24 cycles, for up to 256 handlers."
keywords: [dispatch, jump table, RTS trick, indirect jump, state machine]
---

## facts
- A table of addresses replaces a row of `CMP` and `BEQ`. The time is the same for every number.
- The fastest way puts the number in the address of `JMP (table)`.
- An address is two bytes, so the number is doubled, and 128 handlers fill a page. For more, the table gets two halves, and the bit that falls out of `ASL` chooses the half.
- The RTS trick pushes the address and lets `RTS` jump. It needs the address minus 1, because `RTS` adds 1. It is the only one here that does not change its own code.

## lookup
| routine | does | in | changes | bytes | cycles |
|---|---|---|---|---:|---:|
| `byindirect` | number in `JMP (table)` | A = 0 to 127 | A | 7 | 11 |
| `bypatch` | address in `JMP` | A = 0 to 127 | A, X | 17 | 23 |
| `bytwohalves` | `JMP (table)` with two tables | A = 0 to 255 | A | 15 | 13–14 |
| `bystack` | RTS trick | A = 0 to 127 | A, X | 11 | 24 |

The cycles are from the first instruction to the first instruction of the handler. The test measures 2 more, for the `LDY #` in its handlers. Tables are not counted in the bytes.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Each routine jumps to handler number A. The caller uses JSR; the handler ends with RTS.

// 1: the address is put in the JMP
bypatch: {
    asl
    tax
    lda addresses,x
    sta to+1
    lda addresses+1,x
    sta to+2
to: jmp $ffff
}
bypatch_end:

// 2: the address is pushed, and RTS jumps to it. Needs address - 1 in the table. No change in code.
bystack: {
    asl
    tax
    lda minus1+1,x
    pha
    lda minus1,x
    pha
    rts
}
bystack_end:

// 3: the number is put in JMP (table). The table must start on a page.
byindirect: {
    asl
    sta to+1
to: jmp (addresses)
}
byindirect_end:

// 4: the same for 256 handlers, with the table in two halves
bytwohalves: {
    asl
    bcs upper
    sta to+1
to: jmp (addresses)
upper:
    sta to2+1
to2: jmp (addresses + 256)
}
bytwohalves_end:

.align $100
addresses: .fillword 256, handlers + i * 3
minus1:    .fillword 128, handlers + i * 3 - 1

// ---- test: handlers that return their own number ----
.errorif bypatch_end - bypatch != 17, "size"
.errorif bystack_end - bystack != 11, "size"
.errorif byindirect_end - byindirect != 7, "size"
.errorif bytwohalves_end - bytwohalves != 15, "size"
handlers:
    .fill 256, [$a0, i, $60]    // LDY #number, RTS

.macro Every(routine, last) {
    lda #0
    sta $02
next:
    lda $02
    Timed(routine)
    cpy $02
    Equal()
    inc $02
    lda $02
    cmp #<(last + 1)
    bne next
}
start:
    TestInit()
    Every(bypatch, 127)
    Cycles(25, 25)
    Every(bystack, 127)
    Cycles(26, 26)
    Every(byindirect, 127)
    Cycles(13, 13)
    Every(bytwohalves, 255)
    Cycles(15, 16)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- For `byindirect` and `bytwohalves` the table MUST start on a page. This also avoids the bug of the 6502, where `JMP ($xxFF)` takes its high byte from the wrong page.
- For `bystack` the table MUST hold the addresses minus 1.
- A MUST be 0 to 127, because it is doubled. Only `bytwohalves` takes 0 to 255.
- `byindirect`, `bytwohalves` and `bypatch` change their own code, so they MUST be in RAM, and an interrupt MUST NOT use the same copy.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- All 128 numbers, and all 256 for `bytwohalves`, with handlers that each return their own number.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the minus 1 for `RTS`.

## links
- code that changes itself: [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md)
- a handler for each kind of data: [bitstream.md](bitstream.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Dispatch on a byte](https://codebase64.net/doku.php?id=base:dispatch_on_a_byte) — CC BY-NC-SA 4.0. The code is this repository's own.
