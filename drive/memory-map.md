---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "RAM, zero page and both 6522 chips of the 1541, bit by bit, and how to read them from the C64."
keywords: [1541, memory map, VIA, 6522, "$1800", "$1C00", drive zero page, drive LED]
---

# Memory map of the 1541
Where things are in the disk drive: the RAM that the DOS uses, and the two chips for the cable and the disk. You need it when you write code for the drive. [own-code.md](own-code.md) shows how to send and start such code.

## facts
- The drive has 2 KB of RAM at `$0000`–`$07FF`, two 6522 chips (VIA) and 16 KB of ROM from `$C000`.
- VIA 1 at `$1800` is the cable to the C64. VIA 2 at `$1C00` is the motor, the head and the lamp.
- Each chip repeats every 16 bytes, up to `$1BFF` and `$1FFF`.
- The interrupt of the DOS comes from timer 1 of VIA 2. Its start value is `$3A00`, which is about 15 ms. It does the jobs, such as reading a sector, and it stops the motor after a while.
- The lamp is bit 3 of `$1C00`. A demo can switch it with `M-R` and `M-W`, with no program in the drive.

## lookup
### `$1C00`: the disk
| bit | direction | meaning |
|---:|---|---|
| 0, 1 | out | position of the step motor. One up (0, 1, 2, 3, 0) moves the head half a track inwards, to higher track numbers |
| 2 | out | motor: 1 = on |
| 3 | out | lamp: 1 = on |
| 4 | in | 0 = the disk is write protected |
| 5, 6 | out | speed of the bits: 3 for tracks 1–17, 2 for 18–24, 1 for 25–30, 0 for 31–35 |
| 7 | in | 0 = a sync mark is under the head |

### `$1800`: the cable
The bits are in [own-code.md](own-code.md). Bits 5 and 6 are the device number, less 8.

### Other registers of the chips
| address | after start | meaning |
|---:|---:|---|
| `$1801` | | reading it clears the interrupt from ATN |
| `$1802`, `$1803` | `$1A`, `$FF` | direction of `$1800` and `$1801`: 1 = out |
| `$180D` | | bit 1: ATN has come |
| `$180E` | `$82` | the interrupt from ATN is on |
| `$1C01` | | the byte from the head, or for the head |
| `$1C02` | `$6F` | direction of `$1C00` |
| `$1C03` | `$00` | direction of `$1C01`: `$00` = read, `$FF` = write |
| `$1C05`, `$1C07` | `$3A` | timer 1, high byte: now, and start value |
| `$1C0B` | `$41` | timer 1 runs again and again |
| `$1C0C` | `$EC` | head: `$EC` = read, `$CC` = write. Bit 1 lets each finished byte set the V flag of the CPU |
| `$1C0E` | `$C0` | the interrupt from timer 1 is on |

In `$1C0C`, bits 1 to 3 are 7 when the V flag is in use (`$EE`, `$CE`), and the DOS has them so while it reads or writes.

### Zero page
| address | meaning |
|---:|---|
| `$00`–`$04` | jobs for the five buffers, see [own-code.md](own-code.md) |
| `$06`–`$0F` | track and sector for each buffer |
| `$12`, `$13` | ID of the disk |
| `$16`–`$1A` | last header read: ID, track, sector, sum |
| `$1C` | not 0: the disk may have been changed |
| `$22` | the track where the head is |
| `$30`, `$31` | address of the buffer in use |
| `$43` | number of sectors on this track |
| `$48` | counts down until the motor stops |
| `$69` | distance between two sectors of a file: 10 |
| `$6A` | how often a bad read is tried again: 5 |
| `$80`, `$81` | track and sector of the file command |

### The rest of the RAM
| address | meaning |
|---:|---|
| `$0100`–`$0145` | stack of the DOS. It starts at `$0145`, and not at `$01FF` |
| `$0146`–`$0196` | free, 81 bytes, even while the DOS works |
| `$01BA`–`$01FF` | helps with the GCR code while a sector is read or written |
| `$0200`–`$0229` | the command that came from the C64 |
| `$02D5`–`$02F8` | the message that channel 15 sends |
| `$0300`, `$0400`, `$0500`, `$0600` | buffers 0 to 3 |
| `$0700` | buffer 4: the list of free sectors |

## examples
`peek` and `poke` reach every address in the drive, one byte at a time. `lamp` uses them.

The whole program: [../examples/drive/memory-map.asm](../examples/drive/memory-map.asm)

```kickass excerpt
// The lamp of the drive on (A = 8) or off (A = 0)
lamp: {
    sta wanted
    ldx #<$1c00
    ldy #>$1c00
    jsr peek
    and #%11110111
    ora wanted: #0
    ldx #<$1c00
    ldy #>$1c00
    jmp poke
}
```

## constraints
- The DOS writes to `$1C00` in its interrupt. Code in the drive that changes the motor or the head itself MUST use `SEI`.
- Reading some registers changes them: `$1C04` clears the interrupt of the timer, and `$1801` the one from ATN.
- Do not move the head below track 1 or far beyond 40. The DOS knows its place only from `$22`, so set that as well.
- Code that leaves the DOS for good can use all the RAM. Code that returns to it should stay in the buffers and in the free part of page 1.
- All of this is for the 1541. A 1581 has other chips at other addresses.

## verification
- Covers: the values of the chips after a disk has been read, both mirrors, the device number, `$12`, `$13`, `$22`, `$69` and `$6A`, and the lamp, in VICE with a 1541 and its real ROM. Real hardware has not been run.
- The free part of page 1 was filled and then read again after the commands `I`, `S` and `V`. All 81 bytes were the same. The byte at `$0197` was not: `S` changed it.
- The meaning of the other addresses is from the sources. They were not tested here.
- A copy that expects 9 sectors between two parts of a file fails the test, as it should.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- send and start code: [own-code.md](own-code.md)
- let the drive calculate: [second-cpu.md](second-cpu.md)
- tracks and sectors: [../io/disk-formats.md](../io/disk-formats.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- addresses and bits: [1541 memory map at sta.c64.org](https://sta.c64.org/cbm1541mem.html)
- buffers and zero page: [1541map.txt](https://ist.uwaterloo.ca/~schepers/MJK/ascii/1541map.txt), after *The Anatomy of the 1541* by Lothar Englisch and Norbert Szczepanowski
