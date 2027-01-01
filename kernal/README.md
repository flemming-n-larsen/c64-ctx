---
type: index
domain: kernal
source: c64ref
---

# The KERNAL
The KERNAL is the operating system in ROM. It prints text, reads the keyboard and talks to disk drives, and you call it through a table of fixed addresses from `$FF81` to `$FFF3`.

Before you use a call, look up [which registers it changes](registers.md). Forgotten registers are a common source of bugs.

## pages
### All calls
| topic | page | what you get |
|---|---|---|
| Every call with its address | [jump-table.md](jump-table.md) | The list to start from |
| What goes in, what comes out, and which registers change | [registers.md](registers.md) | Measured for every call |

### Tasks
| topic | page | what you get |
|---|---|---|
| Screen and keyboard calls with cycles | [keyboard-screen.md](keyboard-screen.md) | `GETIN`, `CHRIN`, `CHROUT`, `PLOT` |
| Files byte by byte, drive status, error numbers | [file-io.md](file-io.md) | Whole files: [../tasks/load-save-file.md](../tasks/load-save-file.md) |
| Find a drive, send commands, drive memory | [serial-bus.md](serial-bus.md) | `LISTEN`, `TALK`, `ACPTR`, `CIOUT`, `M-W`, `M-R` |
| Clock, waiting, STOP key, cost of the interrupt | [time-irq.md](time-irq.md) | The same speed on PAL and NTSC |

## related
- [Memory](../tasks/bank-switch-rom-ram.md): KERNAL ROM and vectors.
- [ROM routines that are not in the jump table](../optimization/sizecoding.md): Tested calls into BASIC and KERNAL.
- [Tasks](../tasks/README.md): Practical KERNAL call sequences.
- [CPU](../cpu/6502/registers-flags.md): Register and flag effects.
