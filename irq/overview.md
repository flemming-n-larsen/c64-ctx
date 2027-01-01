---
type: reference
domain: irq
granularity: concept
verified: vice
summary: "How IRQ, BRK and NMI reach a handler, with the KERNAL on and off; tested vectors."
keywords: [interrupts, NMI, IRQ vectors, BRK, I flag, page 3 vectors]
---

## facts
- An IRQ waits while the CPU flag `I` is set. An NMI does not wait. In the example both timers start under `SEI`: the NMI handler runs at once, and the IRQ handler runs after `CLI`.
- The CPU saves the return address and the flags, nothing more. The handler has to save `A`, `X` and `Y`.
- The CPU reads its vectors at `$FFFA`-`$FFFF`. While the KERNAL is on, these are ROM, and the ROM jumps on through RAM vectors at `$0314`-`$0319`.
- IRQ and `BRK` use the same CPU vector. Bit 4 of the saved flags is set after `BRK`. The KERNAL tests it and has a RAM vector for each.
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
```kickass
// The six ways into a handler: IRQ, BRK and NMI, with the KERNAL switched on and off.
BasicUpstart2(start)

* = $0810
start:
    sei
    lda #$7f                    // all CIA interrupts off, waiting ones cleared
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    ldx #5
!:  lda ramTable,x              // $0314 IRQ, $0316 BRK, $0318 NMI: used by the KERNAL
    sta $0314,x
    lda cpuTable,x              // $FFFA NMI, $FFFC reset, $FFFE IRQ and BRK: used by the CPU
    sta $fffa,x                 // the write goes to the RAM under the ROM
    dex
    bpl !-
    lda #$81                    // timer A of both CIAs may interrupt
    sta $dc0d
    sta $dd0d
    ldx #0
    stx $dc05
    stx $dd05
    ldx #20
    stx $dc04
    stx $dd04

round:
    lda #$37                    // KERNAL on
    sta $01
    jsr events
    lda #$35                    // KERNAL off
    sta $01
    jsr events
    jmp round

events:
    sei
    lda #$19                    // start both timers, once
    sta $dd0e                   // CIA 2: NMI, arrives although I is set
    sta $dc0e                   // CIA 1: IRQ, has to wait
    ldx #20
!:  dex
    bne !-
waited:
    cli                         // now the IRQ is taken
    nop
    nop
    brk
    .byte 0                     // BRK returns to the byte after this one
    rts

ramIrq:                         // the KERNAL has already saved A, X and Y//! run: cycles=12000000
                                //! pal: line=0-311 hits>=1000
    lda $dc0d                   // acknowledge CIA 1
    jmp $ea81
ramBrk:                         //! pal: line=0-311 hits>=1000
    jmp $ea81
ramNmi:                         // the KERNAL has saved nothing//! pal: line=0-311 hits>=1000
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
directBrk:                      //! pal: line=0-311 hits>=1000
    jmp leave
directIrq:                      //! pal: line=0-311 hits>=1000
    lda $dc0d
leave:
    pla
    tax
    pla
    rti
cpuNmi:                         //! pal: line=0-311 hits>=1000
    pha
    lda $dd0d
    pla
    rti

ramTable: .word ramIrq, ramBrk, ramNmi
cpuTable: .word cpuNmi, start, cpuIrq
```

## constraints
- Code MUST use `SEI` before it changes an IRQ vector, so that no interrupt sees half an address.
- `SEI` does not protect the NMI vector. Switch the NMI sources off first.
- A handler MUST acknowledge its source. Otherwise an IRQ comes again right after `RTI`, and an NMI from the CIA never comes again.
- Code that switches the KERNAL off MUST set both `$FFFE` and `$FFFA` first, because the RESTORE key can come at any time.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The labels show that each of the six handlers is reached. The order was read from one trace: NMI, `CLI`, IRQ, `BRK` with the KERNAL on, then the same with it off.
- The 29 cycles are measured from `$FF48` to the handler in the example of [raster-interrupt.md](raster-interrupt.md).
- The test was seen to fail on a copy without the write to `$0316` and up.

## links
- an interrupt inside an interrupt: [nested.md](nested.md)
- raster interrupt: [raster-interrupt.md](raster-interrupt.md)
- CPU flags: [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md)
- VIC-II: [../io/vic-ii.md](../io/vic-ii.md)
- CIA 1: [../io/cia1.md](../io/cia1.md)
- CIA 2: [../io/cia2.md](../io/cia2.md)
- KERNAL clock and stop key: [../kernal/time-irq.md](../kernal/time-irq.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [KERNAL disassembly](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt), addresses `$FF48`, `$EA31`, `$EA81` and `$FE43`.
