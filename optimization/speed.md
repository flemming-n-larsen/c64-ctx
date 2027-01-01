---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "The same job in several ways, from 37,547 cycles to 4,014, with a guard against slow loops; tested."
keywords: [speed optimization, rastertime, loop unrolling, unrolled loop, screen clear, KERNAL, page crossing, errorif]
---

# Fill and copy memory faster
The same two jobs, filling and copying 1000 bytes, done in eleven ways and measured. Use the tables to choose between speed and size, and the steps below them to speed up your own code.

## lookup — fill 1000 bytes
| method | cycles | PAL frames | code |
|---|---:|---:|---|
| KERNAL `$E544` (also sets the colors) | 37,547 | 1.91 | 3 bytes |
| pointer: `STA ($FB),Y`, 1024 bytes | 11,315 | 0.58 | small |
| self-modifying: `STA $xxxx,X`, 1024 bytes | 10,291 | 0.52 | small |
| one loop, 4 stores | 6,253 | 0.32 | small |
| one loop, 25 stores | 5,203 | 0.26 | 82 bytes |
| no loop, 1000 stores | 4,014 | 0.20 | 3,003 bytes |

## lookup — copy 1000 bytes
| method | cycles | code |
|---|---:|---|
| two pointers, 1024 bytes | 16,463 | small |
| self-modifying, 1024 bytes | 14,415 | small |
| one loop, 4 bytes in each round | 11,215 | small |
| the same, but 1,024 bytes in whole pages | 10,497 | small |
| no loop | 8,012 | 6,001 bytes |

A PAL frame has 19,656 cycles. All numbers are measured without bad lines and sprites.

## facts
- The first step saves the most: put more stores in one loop. With 25 stores, a loop is only 1,189 cycles slower than no loop, and it needs 82 bytes instead of 3,003.
- `STA` takes 5 cycles with an index and 4 without. Writing out the loop completely (unrolling) removes only that extra cycle and the `DEX` + `BNE`.
- If you know the address only while the program runs, write it into the instruction. That saves 1 cycle for each byte filled and 2 for each byte copied. See [self-modifying-code.md](self-modifying-code.md).
- **Copying more bytes can be faster.** The loop for 1000 bytes reads across pages (blocks of 256 bytes), and each `LDA` that does so costs 1 cycle more. Copying four whole pages avoids this.
- **A loop can get slower because code above it changed.** If the branch now jumps to another page, every round costs 1 cycle more. The macro `SamePage` in the program stops the assembler when that happens.

## sequence
1. If the result can be a table, calculate it once, outside the frame.
2. Take KERNAL calls out of code that runs in every frame.
3. Put more work in each round of the loop.
4. Count down to 0: [advanced.md](advanced.md).
5. Unroll completely, or let a generator do it: [speedcode.md](speedcode.md).

## lookup — what the assembler does for you
| assembler | help |
|---|---|
| Kick Assembler | Removes and changes nothing: what you write is what you get. It takes the short zero-page form only when the label is defined *before* the line. `.errorif` stops on a slow loop, and macros can write unrolled code. |
| 64tass | `.page` and `.endp` stop on a page crossing. `-Wbranch-page` warns of such branches, and `-Woptimize` of code that could be shorter. |

## examples
The program measures all eleven methods and reaches `passed` only when every number is right.

The whole program: [../examples/optimization/speed.asm](../examples/optimization/speed.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
// ...
    Begin()
    lda #>SCREEN                // self-modifying: the address is in the code
    sta fill + 2
    ldx #0
    ldy #4
    lda #32
fill:
    sta SCREEN,x
    inx
    bne fill
    inc fill + 2
    dey
    bne fill
    SamePage(fill)
    End(10291)
// ...
    Begin()
    lda #>$4000                 // self-modifying: both addresses are in the code
    sta from + 2
    lda #>SCREEN
    sta to + 2
    ldx #0
    ldy #4
from:
    lda $4000,x
to:
    sta SCREEN,x
    inx
    bne from
    inc from + 2
    inc to + 2
    dey
    bne from
    SamePage(from)
    End(14415)
```

## constraints
- If the code runs over bad lines, you MUST measure its cycles with the display on. See [../vic/timing.md](../vic/timing.md).
- To measure without bad lines, switch the display off **and wait for the next frame**. Otherwise the rest of this frame still has bad lines: `$E544` then took 38,619 cycles.
- `$E544` SHOULD only be used where nothing moves: it takes almost two frames.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects 6,503 cycles for the loop with four stores fails the test, as it should.
- Kick Assembler: two equal `LDA #0`, two `CLC` and a `JMP` to the next line came out unchanged.
- The page guard was seen to stop the assembler with the program at `$0810`.

## links
- small tricks: [advanced.md](advanced.md)
- cycles of all opcodes: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)
- a frame without bad lines: [../effects/no-bad-lines.md](../effects/no-bad-lines.md)
- interrupts without the KERNAL: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Speeding up and optimising demo routines](https://codebase64.net/doku.php?id=base:speeding_up_and_optimising_demo_routines), by Conrad — CC BY-NC-SA 4.0
- 64tass options: [64tass manual](https://tass64.sourceforge.net/)
