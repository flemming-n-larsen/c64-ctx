---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "What goes in and comes out of every KERNAL call, and which registers it changes."
keywords: [KERNAL registers, clobbered registers, calling convention, inputs, outputs, MEMTOP, VECTOR]
---

# What KERNAL calls take, give and change
For every KERNAL call: what you put in the registers before it, what you get back, and which registers it changes. Check it before you keep a value in A, X or Y across a call.

## facts
- A call changes only the registers in the last column. All the others stay as they were.
- `CHROUT`, `CIOUT`, `SETNAM`, `SETLFS` and `SETTIM` change no register at all. `CHRIN` and `ACPTR` keep X and Y, so you can count bytes in a loop with X or Y.
- For some calls, the Programmer's Reference Guide says that they change more than they do. It says that `CHROUT` changes A, and that `CHRIN` and `ACPTR` change X. The ROM does not.
- C means the carry flag. X/Y means an address, with the low byte in X and the high byte in Y.

## lookup
### Files and channels
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `SETNAM` | `$FFBD` | A = length of the name, X/Y = its address | | — |
| `SETLFS` | `$FFBA` | A = file number, X = device, Y = channel (secondary address) | | — |
| `OPEN` | `$FFC0` | | C = 1: error in A | A X Y |
| `CHKIN` | `$FFC6` | X = file number | C = 1: error in A | A X |
| `CHKOUT` | `$FFC9` | X = file number | C = 1: error in A | A X |
| `CHRIN` | `$FFCF` | | A = byte | A |
| `CHROUT` | `$FFD2` | A = byte | | — |
| `GETIN` | `$FFE4` | | A = key, 0 = none | A, and X Y when there is a key |
| `READST` | `$FFB7` | | A = status | A |
| `CLRCHN` | `$FFCC` | | | A X |
| `CLOSE` | `$FFC3` | A = file number | | A X, and Y when other files stay open |
| `CLALL` | `$FFE7` | | | A X |
| `LOAD` | `$FFD5` | A = 0, X/Y = address | C = 1: error in A; else X/Y = end | A X Y |
| `SAVE` | `$FFD8` | A = zero-page place of the start address, X/Y = end | C = 1: error in A | A X Y |
| `SETMSG` | `$FF90` | A = `$00` no messages, `$C0` all | A = status | A |

### Serial bus
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `LISTEN` | `$FFB1` | A = device | | A |
| `SECOND` | `$FF93` | A = channel + `$60` | | A |
| `CIOUT` | `$FFA8` | A = byte | | — |
| `UNLSN` | `$FFAE` | | | A |
| `TALK` | `$FFB4` | A = device | | A |
| `TKSA` | `$FF96` | A = channel + `$60` | | A |
| `ACPTR` | `$FFA5` | | A = byte | A |
| `UNTLK` | `$FFAB` | | | A |
| `SETTMO` | `$FFA2` | A | | — |

### Screen, keyboard and clock
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `PLOT` | `$FFF0` | C = 1 | X = row, Y = column of the cursor | X Y |
| `PLOT` | `$FFF0` | C = 0, X = row, Y = column | | A |
| `SCREEN` | `$FFED` | | X = 40, Y = 25 | X Y |
| `SCNKEY` | `$FF9F` | | a key goes into the buffer | A X Y |
| `STOP` | `$FFE1` | | Z = 1: STOP is down | A, and X when it is down |
| `SETTIM` | `$FFDB` | A = low byte, X = middle, Y = high | | — |
| `RDTIM` | `$FFDE` | | A = low byte, X = middle, Y = high | A X Y |
| `UDTIM` | `$FFEA` | | the clock goes one step | A X |

### Memory and start
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `MEMTOP` | `$FF99` | C = 1 | X/Y = end of BASIC memory | X Y |
| `MEMTOP` | `$FF99` | C = 0, X/Y = new end | | — |
| `MEMBOT` | `$FF9C` | C = 1 | X/Y = start of BASIC memory | X Y |
| `MEMBOT` | `$FF9C` | C = 0, X/Y = new start | | — |
| `VECTOR` | `$FF8D` | C = 1, X/Y = 32 bytes of yours | the vectors `$0314`–`$0333` go there | A Y |
| `VECTOR` | `$FF8D` | C = 0, X/Y = 32 bytes of yours | they become the vectors | A Y |
| `RESTOR` | `$FF8A` | | the vectors are as after power on | A X Y |
| `IOINIT` | `$FF84` | | CIAs, SID volume 0, `$01`; starts the interrupt | A X |
| `CINT` | `$FF81` | | VIC-II, screen cleared, PAL or NTSC in `$02A6` | A X Y |
| `RAMTAS` | `$FF87` | | clears `$0002`–`$0101` and `$0200`–`$03FF` | A X Y |
| `IOBASE` | `$FFF3` | | X/Y = `$DC00` | X Y |

## examples
This is a test of the tables, not a routine to copy. The columns `A` to `C` hold the values that are given to the call.

The whole program: [../examples/kernal/registers.asm](../examples/kernal/registers.asm)

## constraints
- The tables do not show what happens to the flags. The carry only means something where the table says so.
- `CHRIN` from the keyboard waits until the user presses RETURN. `GETIN` does not wait.
- `RAMTAS` also clears the vectors. You MUST call `RESTOR` after it, before an interrupt comes.
- `SETTMO` is only useful with an IEEE-488 cartridge.
- `OPEN`, `LOAD` and `SAVE` can also use RS-232 or tape. That has not been tested.
- The interrupts of the KERNAL keep all registers. Your own interrupt must do that too, or you cannot trust these tables.

## verification
- Covers: which registers each of the 39 calls changes, in VICE. Real hardware has not been run.
- The test makes every call twice, with other values in the registers that are not inputs. Exactly the registers in the table must be the same afterwards.
- It runs with an empty disk in a 1541: a file is written, read, saved and loaded. `STOP` is not pressed here. That case is in [time-irq.md](time-irq.md).
- `scripts/test-sources.ps1` compares every address with c64ref.
- The case of `CLOSE` with more files was read in the KERNAL listing at `$F2F2`.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every row is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the claim of the manual that `CHROUT` changes A fails the test, as it should.

## links
- all calls by address: [jump-table.md](jump-table.md)
- files: [file-io.md](file-io.md)
- serial bus: [serial-bus.md](serial-bus.md)
- screen and keyboard: [keyboard-screen.md](keyboard-screen.md)
- clock and STOP key: [time-irq.md](time-irq.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): meaning of inputs and outputs
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): `CLOSE`, `RAMTAS`, `IOINIT` and `CINT`
- The code is this repository's own.
