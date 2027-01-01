---
type: index
domain: kernal
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| All calls by address | [jump-table.md](jump-table.md) | |
| Files byte by byte, drive status, error numbers | [file-io.md](file-io.md) | Whole files: [../tasks/load-save-file.md](../tasks/load-save-file.md). |
| Find a drive, send commands, drive memory | [serial-bus.md](serial-bus.md) | `LISTEN`, `TALK`, `ACPTR`, `CIOUT`, `M-W`, `M-R`. |
| Screen and keyboard calls with cycles | [keyboard-screen.md](keyboard-screen.md) | `GETIN`, `CHRIN`, `CHROUT`, `PLOT`. |
| Inputs, outputs and changed registers of every call | [registers.md](registers.md) | Measured. Look here before every call. |
| Clock, waiting, STOP key, cost of the interrupt | [time-irq.md](time-irq.md) | The same speed on PAL and NTSC. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Memory | [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | KERNAL ROM and vectors. |
| ROM routines that are not in the jump table | [../optimization/sizecoding.md](../optimization/sizecoding.md) | Tested calls into BASIC and KERNAL. |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Practical KERNAL call sequences. |
| CPU | [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md) | Register and flag effects. |
