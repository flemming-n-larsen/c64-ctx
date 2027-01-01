---
type: reference
domain: kernal
granularity: lookup
verified: source
summary: "Every KERNAL jump table entry with address and category; a route table, not contracts."
keywords: [jump table, KERNAL API, entry points, call addresses]
---

# All KERNAL calls
Every call of the KERNAL with its address and a few words on what it does. Use it to find the call you need, or to see what a `JSR` to one of these addresses does.

## lookup
| address | symbol | category | compact purpose |
|---:|---|---|---|
| `$FF81` | `CINT` | `EDITOR` | Initialize screen editor and video chip. |
| `$FF84` | `IOINIT` | `SYS` | Initialize I/O devices. |
| `$FF87` | `RAMTAS` | `MEM` | Initialize RAM and buffers. |
| `$FF8A` | `RESTOR` | `SYS` | Restore default vectors. |
| `$FF8D` | `VECTOR` | `SYS` | Read/set RAM vectors. |
| `$FF90` | `SETMSG` | `IO` | Control KERNAL messages. |
| `$FF93` | `SECOND` | `IEEE` | Send secondary address after `LISTEN`. |
| `$FF96` | `TKSA` | `IEEE` | Send secondary address after `TALK`. |
| `$FF99` | `MEMTOP` | `MEM` | Read/set top of memory. |
| `$FF9C` | `MEMBOT` | `MEM` | Read/set bottom of memory. |
| `$FF9F` | `SCNKEY` | `KBD` | Scan keyboard. |
| `$FFA2` | `SETTMO` | `IEEE` | Set the timeout flag of an IEEE bus card. |
| `$FFA5` | `ACPTR` | `IEEE` | Get data from serial bus. |
| `$FFA8` | `CIOUT` | `IEEE` | Send data to serial bus. |
| `$FFAB` | `UNTLK` | `IEEE` | Send untalk. |
| `$FFAE` | `UNLSN` | `IEEE` | Send unlisten. |
| `$FFB1` | `LISTEN` | `IEEE` | Command device to listen. |
| `$FFB4` | `TALK` | `IEEE` | Command device to talk. |
| `$FFB7` | `READST` | `IO` | Read status word. |
| `$FFBA` | `SETLFS` | `IO` | Set logical file, device, secondary address. |
| `$FFBD` | `SETNAM` | `IO` | Set filename. |
| `$FFC0` | `OPEN` | `IO` | Open logical file. |
| `$FFC3` | `CLOSE` | `IO` | Close logical file. |
| `$FFC6` | `CHKIN` | `IO` | Open channel for input. |
| `$FFC9` | `CHKOUT` | `IO` | Open channel for output. |
| `$FFCC` | `CLRCHN` | `IO` | Restore default I/O channels. |
| `$FFCF` | `CHRIN` | `IO` | Input character. |
| `$FFD2` | `CHROUT` | `IO` | Output character. |
| `$FFD5` | `LOAD` | `IO` | Load RAM from device. |
| `$FFD8` | `SAVE` | `IO` | Save memory to device. |
| `$FFDB` | `SETTIM` | `TIME` | Set jiffy clock. |
| `$FFDE` | `RDTIM` | `TIME` | Read jiffy clock. |
| `$FFE1` | `STOP` | `KBD` | Test stop key. |
| `$FFE4` | `GETIN` | `KBD` | Get input byte. |
| `$FFE7` | `CLALL` | `IO` | Close all files/channels. |
| `$FFEA` | `UDTIM` | `TIME` | Update clock. |
| `$FFED` | `SCREEN` | `EDITOR` | Return screen size. |
| `$FFF0` | `PLOT` | `EDITOR` | Read/set cursor position. |
| `$FFF3` | `IOBASE` | `MEM` | Return I/O base address. |

## constraints
- This table does not tell you what goes in and comes out. For that, see [registers.md](registers.md).
- `IEEE` in the category column covers the serial bus calls.

## verification
- `scripts/test-sources.ps1` compares the address and symbol of all 39 calls with mist64/c64ref at commit `d9e288a9`.

## links

- file I/O: [file-io.md](file-io.md)
- serial bus: [serial-bus.md](serial-bus.md)
- keyboard/screen: [keyboard-screen.md](keyboard-screen.md)
- inputs, outputs, changed registers: [registers.md](registers.md)
- time/IRQ: [time-irq.md](time-irq.md)

## sources

- KERNAL index: [README.md](README.md)
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt)
- The same script compares `category` with `kernal/generate.py`. The purpose column was read against the headings in `kernal_prg.txt` (Programmer's Reference Guide).
