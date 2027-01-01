---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "CIA 2: VIC bank, serial bus lines, user port and NMI, with two ways to change the bank."
keywords: [CIA2, 6526, VIC bank, serial bus, user port, NMI, DD00, DD02]
---

## facts
- CIA 2 is the same chip as CIA 1, so timers, clock and control bits are in [cia1.md](cia1.md). Its interrupts are NMI, which `SEI` does not stop.
- Port A holds the VIC bank and the lines of the serial bus in the same byte. Changing one MUST NOT change the other.
- A `1` in an output of the serial bus pulls the line down. The inputs then read `0`.
- The VIC bank can also be changed through `$DD02`. Then a loader can use `$DD00` alone, and the bank stays.

## lookup
| address | name | does |
|---:|---|---|
| `$DD00` | port A | VIC bank and serial bus |
| `$DD01` | port B | user port, 8 bits |
| `$DD02` | directions of A | 1 = output. Normal: `$3F` |
| `$DD03` | directions of B | 1 = output. Normal: `$00` |
| `$DD04`–`$DD0F` | timers, clock, interrupts | as `$DC04`–`$DC0F` |

### `$DD00`
| bit | direction | signal | 1 | 0 |
|---:|---|---|---|---|
| 0–1 | out | VIC bank | `%11` bank 0, `%10` bank 1 | `%01` bank 2, `%00` bank 3 |
| 2 | out | user port, pin M | | |
| 3 | out | ATN | line down | line free |
| 4 | out | CLOCK | line down | line free |
| 5 | out | DATA | line down | line free |
| 6 | in | CLOCK | line is high | line is down |
| 7 | in | DATA | line is high | line is down |

### The VIC bank
| bank | addresses | bits in `$DD00` | `$DD02`, when bits 0–1 of `$DD00` are 0 |
|---:|---|:---:|---:|
| 0 | `$0000`–`$3FFF` | `%11` | `$3C` |
| 1 | `$4000`–`$7FFF` | `%10` | `$3D` |
| 2 | `$8000`–`$BFFF` | `%01` | `$3E` |
| 3 | `$C000`–`$FFFF` | `%00` | `$3F` |

## examples
The whole program: [../examples/io/cia2.asm](../examples/io/cia2.asm)

The most important lines:

```kickass excerpt
// VIC bank A (0 to 3) through port A. The lines of the serial bus are kept.
setbank: {
    eor #3                      // the two bits count backwards
    sta bits
    lda $dd00
    and #%00111100
    ora bits: #0
    sta $dd00
    rts
}

// The same through the direction register: nothing is read or turned around, and $DD00 is free
// for a loader. Once before: bits 0 and 1 of $DD00 = 0.
setbank2: {
    ora #%00111100
    sta $dd02                   // an input gives 1, an output gives 0
    rts
}
```

## constraints
- After loading, `$DD00` is `$97`: bank 0, and the C64 holds CLOCK down. So do not write a fixed number such as `$03` while the KERNAL still uses the drive.
- `setbank` reads and writes. If an interrupt also changes `$DD00`, one of the two can get lost. Use `setbank2` then.
- With `setbank2` the bank stays while the KERNAL uses the serial bus. But the KERNAL reads bits 0 and 1 as 1 and writes them back. Clear them in `$DD00` again before the next `setbank2`.
- `IOINIT`, and so RUN/STOP with RESTORE, sets `$DD00` and `$DD02` back.
- Writing `$81` to `$DD0D` starts NMIs, and the program needs its own handler first: see [../irq/nmi.md](../irq/nmi.md).
- RS-232 of the KERNAL uses the user port and the timers of CIA 2.

## verification
- Covers: VIC bank and serial lines, in VICE. Real hardware has not been run.
- All four banks in both ways: the byte that the VIC-II reads shows the bank. CLOCK and DATA pulled down and free, with no drive connected.
- ATN, the user port and RS-232 were not run.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that writes to the wrong register.

## links
- what lies in a bank: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- serial bus with the KERNAL: [../kernal/serial-bus.md](../kernal/serial-bus.md)
- NMI: [../irq/nmi.md](../irq/nmi.md)
- timers and clock: [cia1.md](cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt): names of the registers
- The code is this repository's own.
