---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Double-IRQ stable raster for PAL, complete program; measured jitter-free in VICE."
keywords: [stable raster, jitter, double IRQ, cycle exact, raster sync]
---

## facts
Every number below is a VICE monitor measurement of the program in `## examples`; see `## verification`.

| point | raster line | cycle | meaning |
|---|---:|---:|---|
| `irq1` entry | 100 | 9–15 | A plain raster IRQ starts at one of 7 different cycles. |
| `irq2` entry | 101 | 9–10 | A second IRQ that interrupts only `NOP` leaves 2 possible cycles. |
| `stable` | 102 | 3 | After the `$D012` compare the code is at one cycle, every frame. |

- `irq1` sets up `irq2` on the next line, then runs `NOP`s with interrupts enabled, so `irq2` always interrupts a 2-cycle instruction.
- `irq2` waits until the end of its line and reads `$D012` twice. `BEQ` to the next instruction then takes one cycle more when both reads saw the same line, which removes the last cycle of jitter.
- `irq2` returns through the stack frame of `irq1`: `TSX` in `irq1`, `TXS` in `irq2`.
- A main loop of fixed length can hide jitter: with a regular 35-cycle loop, `irq1` entered at the same cycle on every frame after the first. A test needs irregular load, which is what `main` in the example is for.

## examples
```kickass
BasicUpstart2(start)

.const LINE = $64               // irq1 line; LINE and LINE+1 MUST NOT be bad lines

start:
    sei
    lda #$35                    // IRQ and NMI vectors are read from RAM at $FFFA-$FFFF
    sta $01
    lda #$7f                    // CIA interrupt sources off
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    lda $d011                   // raster compare bit 8 = 0
    and #$7f
    sta $d011
    lda #$01                    // raster IRQ on
    sta $d01a
    asl $d019                   // acknowledge anything pending
    lda #$01
    sta $fb
    cli

// Test load only: instructions of 2-7 cycles in an irregular order,
// so the IRQ arrives at every possible point. Replace with the real main program.
main:
    lda $fb
    asl
    bcc !+
    eor #$1d
!:  sta $fb
    and #$03
    tax
!:  dex
    bpl !-
    inc $0400,x
    lda ($fc),y
    pha
    pla
    lsr $fd
    jmp main

nmi:
    rti

    .align $100                 // keeps the branches below inside one page
irq1:                           //! pal: line=100 cycle=9-15 hits>=1000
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
irq2:                           //! pal: line=101 cycle=9-10 hits>=1000
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=102 cycle=3 hits>=1000
                                //! ntsc: line=102 cycle=1-2
    inc $d020                   // cycle-exact effect code goes here
    dec $d020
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

- The delay in `irq2` MUST be exact. `LDX #$07` gave line 101, cycle 61–62; `LDX #$09` gave line 102, cycle 8–9. Both keep the 1-cycle jitter.
- The routine as written MUST NOT be used on NTSC: `stable` lands on cycle 1–2. The test asserts this, so a change in that behaviour is noticed.
- The CIA interrupt sources MUST be switched off. With the four `$DC0D`/`$DD0D` instructions removed, `irq1` ran about 217,000 times in 40,000,000 cycles instead of about 1,880, on every line of the frame.
- Code that changes the instruction count between `irq2` and `stable` MUST be measured again; do not adjust the delay by calculation.

## verification
- `scripts/test-vice.ps1` assembles the example, runs it in x64sc with a tracepoint on each `//!` label, and fails unless the measured line and cycle equal the stated ones.
- `//! pal: line=102 cycle=3 hits>=1000` reads: on PAL, every one of at least 1000 hits was on line 102, cycle 3. A range such as `cycle=9-15` gives the lowest and highest cycle seen.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25, 40,000,000 cycles per run.
- Lines and cycles are the numbers the VICE monitor prints for the first cycle of the instruction at the label.
- The `LINE`, `LDX` and CIA results in `## constraints` come from one-off runs of modified copies with the same method (VICE 3.11; 12,000,000 cycles for `LINE`, 40,000,000 for the others). The test does not repeat them.
- The test was seen to fail on the `LDX #$07` copy, so it can detect a broken routine.

## unverified
- Real hardware. Nothing here has run on a C64 or a C64 Ultimate.
- How the VICE monitor's cycle number maps to the VIC-II's own cycle numbering.
- Sprites enabled on `LINE` or `LINE+1`, main-program instructions longer than 7 cycles, and a branch in `irq2` that crosses a page boundary: none tested.
- An NTSC version of the delay, and the 64-cycle `6567R56A`.
- Whether fewer than 12 `NOP`s are enough.

## links
- interrupt hub: [INDEX.md](INDEX.md)
- raster IRQ setup: [raster-interrupt.md](raster-interrupt.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- VIC timing: [../vic/timing.md](../vic/timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- codebase64.net: [Interrupts](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0; background on the double-IRQ technique. The routine and all numbers on this page are this repository's own.
