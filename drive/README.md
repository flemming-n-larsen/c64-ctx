---
type: index
domain: drive
source: cross-domain
---

# The disk drive as a computer
A 1541 has its own 6502 processor, 2 KB of RAM and two I/O chips. It is a small computer on the other end of the serial cable, and you can send it programs.

These pages go from a first program in the drive to a loader that fetches files while your effect and music keep running. Begin with [own-code.md](own-code.md). If you only want to load a file and nothing else has to happen meanwhile, the KERNAL is enough: see [../tasks/load-save-file.md](../tasks/load-save-file.md).

## pages
| topic | page | what you get |
|---|---|---|
| Run your own program in the drive | [own-code.md](own-code.md) | Send it, start it, read a sector, fetch the result; the drive's memory |
| Memory map of the 1541 | [memory-map.md](memory-map.md) | RAM, zero page and both chips bit by bit; switch the lamp |
| Read and decode sectors yourself | [gcr.md](gcr.md) | The code on the disk, and a loop that keeps up with it |
| Send data fast | [fast-transfer.md](fast-transfer.md) | Two bits at a time, 15 times as fast as the KERNAL |
| Calculate in the drive | [second-cpu.md](second-cpu.md) | A fractal made by both CPUs in little more than half the time |
| Choose how to send | [transfer-methods.md](transfer-methods.md) | Three ways measured, and which allow sprites or a second drive |
| Load while the demo runs | [irq-loader.md](irq-loader.md) | A complete loader: 262 bytes in the C64, 417 in the drive |
| Load without the directory | [direct-load.md](direct-load.md) | Track and sector in place of a name; up to 72 frames less for each file |
| PETSCII art in the directory | [directory-art.md](directory-art.md) | A drawing on every disk, with a mark like `[2/3]`; from Petmate to Kick Assembler |
| Load a picture behind a running effect | [load-picture.md](load-picture.md) | Packed Koala picture, shown on one frame; how to lay the file on the disk |
| Unpack while it loads | [load-unpack.md](load-unpack.md) | When packing pays: frames, blocks, RAM and CPU on the same data |
| Make the normal `LOAD` fast | [fast-load.md](fast-load.md) | `LOAD"GAME",8,1` in less than half the time, through `$0330` |

## related
- [Serial bus with the KERNAL](../kernal/serial-bus.md): find a drive, send commands, read answers.
- [Disk formats](../io/disk-formats.md): tracks, sectors, directory and files.
- [Finished loaders](../tools/irq-loaders.md): Sparkle, Spindle, Bitfire and others.
- [Crunchers](../tools/crunchers.md): less data to load.
