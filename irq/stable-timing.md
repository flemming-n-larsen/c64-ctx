---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Double-IRQ stable raster for PAL and NTSC, complete program; measured jitter-free in VICE."
keywords: [stable raster, jitter, double IRQ, cycle exact, raster sync]
---

# Stable raster
An ordinary raster interrupt starts at one of 7 different cycles, which is called jitter. This page shows how to remove the jitter with a second interrupt, so that your code runs at the same cycle in every frame, on PAL and NTSC.

## facts
Every number below was measured with the VICE monitor on the program in `## examples`; see `## verification`.

| point | raster line | cycle | meaning |
|---|---:|---:|---|
| `irq1` entry | 100 | 9–15 | A plain raster IRQ starts at one of 7 different cycles. |
| `irq2` entry | 101 | 9–10 | A second IRQ that interrupts only `NOP` leaves 2 possible cycles. |
| `stable` | 102 | 3 | After the `$D012` compare the code is at one cycle, every frame. |

- `irq1` sets up `irq2` on the next line, then runs `NOP`s with interrupts enabled. `irq2` therefore always interrupts a 2-cycle instruction.
- `irq2` waits until the end of its line and reads `$D012` twice. The `BEQ` that follows goes to the next instruction in any case, but it takes one cycle more when both reads saw the same line. This removes the last cycle of jitter.
- `irq2` returns through the stack frame of `irq1`, which is what the CPU saved on the stack when `irq1` began. For this, `irq1` uses `TSX` and `irq2` uses `TXS`.
- A main loop of fixed length can hide jitter: with a regular 35-cycle loop, `irq1` started at the same cycle on every frame after the first. A test needs irregular load, and `main` in the example gives it.

## examples
The whole program: [../examples/irq/stable-timing.asm](../examples/irq/stable-timing.asm)

The most important lines:

```kickass excerpt
irq1:
    sta savea+1
    stx savex+1
    sty savey+1
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012                   // irq2 on the next line
    asl $d019
    tsx
    cli
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:
// ...
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
savea:
    lda #$00
savex:
    ldx #$00
savey:
    ldy #$00
    rti
```

## constraints
- `LINE` and `LINE+1` MUST NOT be bad lines. Measured with the default `$D011` (`YSCROLL` 3, first bad line `$33`):

| value of the constant | result at `stable` |
|---|---|
| `$31` | line 51, cycle 3: stable, and `stable` itself is on the bad line. |
| `$32` (`irq2` on a bad line) | line 52, cycle 46–47: not stable. |
| `$33` (`irq1` on a bad line) | IRQs fire on scattered lines all over the frame: broken. |

- The delay in `irq2` MUST be exact. `LDX #$07` gave line 101, cycle 61–62, and `LDX #$09` gave line 102, cycle 8–9. Both keep the 1-cycle jitter.
- NTSC lines have 65 cycles and need one more `NOP` after `BIT $00`. With it, `stable` was on line 102, cycle 3 in all 981 frames of an NTSC run. Without it, `stable` is on cycle 1–2; the test checks this.
- The CIA interrupt sources MUST be switched off. Without the four `$DC0D`/`$DD0D` instructions, `irq1` ran about 217,000 times in 40,000,000 cycles instead of about 1,880, and it ran on every line of the frame.
- If you change the number of instructions between `irq2` and `stable`, you MUST measure again. Do not adjust the delay by calculation.

## verification
- Covers: PAL in VICE, and NTSC runs with and without the extra `NOP`. Main-program instructions take up to 7 cycles, and no sprites are on `LINE` or `LINE+1`. Real hardware has not been run.
- `scripts/test-vice.ps1` assembles the example and runs it in x64sc with a tracepoint on each `//!` label. It fails unless the measured line and cycle equal the stated ones.
- `//! pal: line=102 cycle=3 hits>=1000` means: on PAL, every one of at least 1000 hits was on line 102, cycle 3. A range such as `cycle=9-15` gives the lowest and highest cycle seen.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25, 40,000,000 cycles per run.
- Lines and cycles are the numbers the VICE monitor prints for the first cycle of the instruction at the label.
- The `LINE`, `LDX`, CIA and NTSC `NOP` results in `## constraints` come from changed copies, each run once with the same method in VICE 3.11. The runs took 12,000,000 cycles for `LINE`, 20,000,000 for the NTSC `NOP` and 40,000,000 for the others. The test does not repeat them.
- The `LDX #$07` copy fails the test, as it should, so the test can detect a broken routine.

## links
- interrupt hub: [README.md](README.md)
- raster IRQ setup: [raster-interrupt.md](raster-interrupt.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- VIC timing: [../vic/timing.md](../vic/timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- codebase64.net: [Interrupts](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0; background on the double-IRQ technique. The routine and all numbers on this page are this repository's own.
