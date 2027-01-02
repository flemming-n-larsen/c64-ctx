---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Jump to handler number A, seven ways, in 6 to 24 cycles."
keywords: [dispatch, jump table, RTS trick, indirect jump, state machine]
---

# Jump to one of many routines
When a byte says what to do next, a table of addresses can send the CPU to the right routine. Here are seven ways to do it, with their size and speed.

## facts
- A handler is the routine that belongs to one number. A table with the addresses of all handlers replaces a row of `CMP` and `BEQ`, and the time is the same for every number.
- The fastest way with a table writes the number into the address of `JMP (table)`.
- Without a table it is faster still, because only one byte of a normal `JMP` changes. Either each handler starts at its own page, and the number is the high byte, or all handlers start in the same page, and the data holds the low byte of the address instead of a number.
- When the order is known before, write the addresses minus 1 into the stack and point the stack pointer at them. The `RTS` of each handler then starts the next one, and the way from one handler to the next is only that `RTS`, 6 cycles.
- An address is two bytes, so the routine doubles the number, and 128 handlers fill a page. For more handlers, split the table into two halves. The bit that falls out of `ASL` then chooses the half.
- The RTS trick pushes the address on the stack and lets `RTS` jump to it. The table must hold the address minus 1, because `RTS` adds 1. It is the only way here for a single number that does not change its own code.

## lookup
| routine | does | in | changes | bytes | cycles |
|---|---|---|---|---:|---:|
| `byindirect` | number in `JMP (table)` | A = 0 to 127 | A | 7 | 11 |
| `bypatch` | address in `JMP` | A = 0 to 127 | A, X | 17 | 23 |
| `bytwohalves` | `JMP (table)` with two tables | A = 0 to 255 | A | 15 | 13–14 |
| `bystack` | RTS trick | A = 0 to 127 | A, X | 11 | 24 |
| `bypage` | number as the high byte in `JMP` | A = 0 to 15 here | A | 8 | 9 |
| `bylow` | low byte in `JMP` | A = low byte of the address | nothing | 6 | 7 |
| `bylist` | list of addresses in the stack | list at `$0120` | X | 12 | 6 for each handler, and 20 once |

The cycles go from the first instruction of the routine to the first instruction of the handler. The test measures 2 more, for the `LDY #` in its handlers. The bytes do not include the tables.

## examples
The whole program: [../examples/tasks/dispatch.asm](../examples/tasks/dispatch.asm)

The most important lines:

```kickass excerpt
// Each routine jumps to handler number A. The caller uses JSR; the handler ends with RTS.

// ...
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

// 5: handler n starts at the page first_page + n. The lowest bits of first_page must be 0.
.const first_page = $40
bypage: {
    ora #first_page
    sta to+2
to: jmp $ff00
}
```

The list in the stack:

```kickass excerpt
// 7: a whole list of addresses - 1 in the stack. The RTS of each handler starts the next one.
.const list = $0120
bylist: {
    tsx
    stx list_done+1
    ldx #<(list - 1)
    txs
    rts
}
list_done:                      // the last address in the list
    ldx #0                      // the stack pointer from before
    txs
    rts
```

## constraints
- For `byindirect` and `bytwohalves` the table MUST start on a page. This also avoids the bug of the 6502, where `JMP ($xxFF)` takes its high byte from the wrong page.
- For `bystack` and `bylist` the table MUST hold the addresses minus 1.
- For the three ways with a doubled number (`byindirect`, `bypatch`, `bystack`), A MUST be 0 to 127.
- For `bypage`, the bits of the number MUST be 0 in `first_page`, and each handler fills the start of a page. Put data in the rest of the page.
- A handler called by `bylist` MAY use `JSR`. That overwrites addresses in the list that have been used already, so the list MUST be written again before the next round. The same happens when an interrupt comes.
- `bylist` needs free room in the stack below the list, for `JSR` and interrupts in the first handler.
- All ways except `bystack` change their own code, so they MUST be in RAM, and an interrupt MUST NOT use the same copy.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The program tests all 128 numbers, all 256 for `bytwohalves`, 16 pages for `bypage` and 64 handlers for `bylow`. Each handler returns its own number.
- `bylist` runs 16 handlers, and each one fails when it is not its turn. A second list has a handler with `JSR`: the others still run, and the address it was called by is overwritten. Interrupts were off, and that they do the same is concluded from how the CPU uses the stack.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the minus 1 for `RTS` fails the test, as it should. So does one where `bypage` jumps one page too far.

## links
- code that changes itself: [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md)
- a handler for each kind of data: [bitstream.md](bitstream.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [Dispatch on a byte](https://codebase64.net/doku.php?id=base:dispatch_on_a_byte), by White Flame and Krill — CC BY-NC-SA 4.0. The code is this repository's own.
