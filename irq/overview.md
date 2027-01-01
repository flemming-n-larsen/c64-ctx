---
type: reference
domain: irq
granularity: concept
verified: vice
summary: "How IRQ, BRK and NMI reach a handler, with the KERNAL on and off; tested vectors."
keywords: [interrupts, NMI, IRQ vectors, BRK, I flag, page 3 vectors]
---

# How interrupts reach your program
An interrupt makes the CPU leave the program and run a handler. Look up which vector to set for IRQ, `BRK` and NMI, with the KERNAL on or off, and how the handler must end.

## facts
- An IRQ waits while the CPU flag `I` is set. An NMI does not wait. In the example both timers start under `SEI`: the NMI handler runs at once, but the IRQ handler only runs after `CLI`.
- The CPU only saves the return address and the flags. The handler has to save `A`, `X` and `Y`.
- The CPU reads its vectors at `$FFFA`-`$FFFF`. While the KERNAL is on, this is ROM, and the ROM jumps on through vectors in RAM at `$0314`-`$0319`.
- IRQ and `BRK` use the same CPU vector. To tell them apart, look at bit 4 of the saved flags: it is set after `BRK`. The KERNAL tests it and has a RAM vector for each.
- `BRK` returns to the second byte after its opcode. One byte in between is skipped.

## lookup — vectors
| event | KERNAL on: RAM vector | already saved when the handler starts | KERNAL off: CPU vector |
|---|---|---|---|
| IRQ | `$0314` | flags, `A`, `X`, `Y` | `$FFFE` |
| `BRK` | `$0316` | flags, `A`, `X`, `Y` | `$FFFE` |
| NMI | `$0318` | flags | `$FFFA` |

The KERNAL needs 29 cycles from `$FFFE` to the handler at `$0314`.

## lookup — sources
| source | line | enable | acknowledge |
|---|---|---|---|
| VIC-II: raster line, sprite collisions, light pen | IRQ | `$D01A` | write the bit to `$D019` |
| CIA 1: timers, clock, serial port | IRQ | `$DC0D` | read `$DC0D` |
| CIA 2: timers, clock, serial port | NMI | `$DD0D` | read `$DD0D` |
| RESTORE key | NMI | always on | none; see [nmi.md](nmi.md) |

## lookup — leaving a handler
| KERNAL on, IRQ | does |
|---|---|
| `JMP $EA81` | restores `Y`, `X`, `A`, then `RTI` |
| `JMP $EA31` | clock, cursor, tape motor and keyboard, reads `$DC0D`, then the same as `$EA81` |

## examples
The whole program: [../examples/irq/overview.asm](../examples/irq/overview.asm)

The most important lines:

```kickass excerpt
ramIrq:                         // the KERNAL has already saved A, X and Y
    lda $dc0d                   // acknowledge CIA 1
    jmp $ea81
ramBrk:
    jmp $ea81
ramNmi:                         // the KERNAL has saved nothing
    pha
    lda $dd0d                   // acknowledge CIA 2
    pla
    rti

cpuIrq:
    pha
    txa
    pha
    tsx
    lda $0103,x                 // the saved flags: B is set after BRK
    and #$10
    beq directIrq
directBrk:
    jmp leave
directIrq:
    lda $dc0d
leave:
    pla
    tax
    pla
    rti
cpuNmi:
    pha
    lda $dd0d
    pla
    rti

ramTable: .word ramIrq, ramBrk, ramNmi
cpuTable: .word cpuNmi, start, cpuIrq
```

## constraints
- You MUST use `SEI` before you change an IRQ vector, so that no interrupt sees half an address.
- `SEI` does not protect the NMI vector. Switch the NMI sources off first.
- A handler MUST acknowledge its source. Otherwise an IRQ comes again right after `RTI`, and an NMI from the CIA never comes again.
- Before you switch the KERNAL off, you MUST set both `$FFFE` and `$FFFA`, because the RESTORE key can come at any time.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The labels show that each of the six handlers is reached. The order was read from one trace: NMI, `CLI`, IRQ, `BRK` with the KERNAL on, then the same with it off.
- The 29 cycles are measured from `$FF48` to the handler in the example of [raster-interrupt.md](raster-interrupt.md).
- A copy without the write to `$0316` and up fails the test, as it should.

## links
- an interrupt inside an interrupt: [nested.md](nested.md)
- raster interrupt: [raster-interrupt.md](raster-interrupt.md)
- CPU flags: [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md)
- VIC-II: [../io/vic-ii.md](../io/vic-ii.md)
- CIA 1: [../io/cia1.md](../io/cia1.md)
- CIA 2: [../io/cia2.md](../io/cia2.md)
- KERNAL clock and stop key: [../kernal/time-irq.md](../kernal/time-irq.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [KERNAL disassembly](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt), addresses `$FF48`, `$EA31`, `$EA81` and `$FE43`.
