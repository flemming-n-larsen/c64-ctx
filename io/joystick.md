---
type: reference
domain: io
granularity: atomic
summary: "Reading joysticks as direct CIA1 port reads, including the keyboard-conflict problem."
keywords: [joystick, control port, direction bits, fire button, port conflict]
---

## facts
- Standard C64 joystick reads are direct CIA1 port reads, not KERNAL character-input calls.
- Joystick port 2 is read through CIA1 Port A at `$DC00`; joystick port 1 is read through CIA1 Port B at `$DC01`.
- The direction and fire inputs are active low on bits `0-4`, so a cleared bit means the corresponding direction or button is pressed.
- Port 1 shares `$DC01` with the keyboard: the KERNAL scan cannot tell the stick from a key. Many games use port 2 to avoid this.
- Port 2 shares `$DC00`, where the keyboard scan selects a row. Write `$FF` to `$DC00` before reading it, or the selected row looks like a direction.

## lookup — keys the KERNAL reports for a joystick in port 1
| joystick | `$DC01` | `$CB` | key |
|---|---:|---:|---|
| up | `$FE` | `$40` | none |
| down | `$FD` | `$39` | `←` |
| left | `$FB` | `$32` | `CTRL` + `;` |
| right | `$F7` | `$3B` | `2` |
| fire | `$EF` | `$3C` | `SPACE`, with SHIFT set |

Up gives no key because the scan loop runs one step too far, to index 64, which is also its value for "no key". A program that scans the matrix itself still sees the line low.

## lookup
| need | read | notes |
|---|---|---|
| Port and bit layout | [cia1.md](cia1.md) | CIA1 documents the active-low joystick mapping on `$DC00/$DC01`. |
| Keyboard-sharing caveats | [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md) | Matrix positions behind the table above. |
| Keyboard and joysticks in the same game | [keyboard-with-joysticks.md](keyboard-with-joysticks.md) | Safe keys, measured conflicts, tested routine for three players. |
| Polling patterns that coexist with keyboard input | [../tasks/read-keyboard.md](../tasks/read-keyboard.md) | Practical input recipes route to KERNAL or direct CIA scans depending on intent. |
| Upstream topic provenance | [../sources/INDEX.md](../sources/INDEX.md) | Use when Codebase64 topic routing matters more than a single local implementation page. |

## constraints
- Do not treat joystick input as `PETSCII` or `GETIN` data; it is a hardware bitfield read from CIA1.
- With the KERNAL interrupt running, disable interrupts around `$DC00` writes and reads.
- Keep port 1 and port 2 separate in reasoning: they live on different CIA1 ports even though the bit layout matches.

## sources

- CIA1 registers: [cia1.md](cia1.md)
- Keyboard matrix: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)
- Read keyboard task: [../tasks/read-keyboard.md](../tasks/read-keyboard.md)
- I/O programming hub: [io-programming.md](io-programming.md)
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt) (Mapping the C64): port assignment and the use of port 2 in games
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): the scan loop at `$EA87`
- measurement: the key table was read in VICE 3.11 by holding each `$DC01` line low and calling `SCNKEY`
