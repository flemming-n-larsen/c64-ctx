---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "PRG, P00, T64, TAP and other files byte by byte, and a program that converts between them."
keywords: [PRG, P00, T64, TAP, G64, file format, tape image, convert]
---

# Files for emulators
What is inside the files that C64 programs come in, and which of them to use. A small Python program makes P00, T64 and TAP from a PRG, and takes the programs out of them again.

## facts
- A PRG is the file as it is on a disk: two bytes with the address, and then the program. Everybody can use it, and every other format here holds one or more of them.
- To give away something that loads more files, use a disk image: D64.
- P00 is a PRG with its C64 name in front of it. The name of the file on the PC can then be another one.
- T64 is a box for programs. It looks like a tape, but nothing in it says how the tape sounds. The KERNAL cannot load it, so an emulator has to help. Use TAP or D64 instead.
- TAP holds the length of every pulse on a tape. The KERNAL and turbo loaders can read it, and a program saved by the KERNAL takes more than 40 bytes for each of its own.
- G64 holds the bits of a disk as the head of the drive sees them. It is for disks that a D64 cannot hold, such as those with copy protection.

## lookup
| file | holds | described |
|---|---|---|
| `.prg` | one program | `$00`: address, low and high. `$02`: the bytes |
| `.p00` | one program with a name | below |
| `.t64` | programs | below |
| `.tap` | a tape | below |
| `.d64`, `.d71`, `.d81` | a disk, sector by sector | [disk-formats.md](disk-formats.md) |
| `.g64` | a disk, bit by bit | below |
| `.crt` | a cartridge | [../concepts/large-cartridges.md](../concepts/large-cartridges.md) |
| `.sid` | music | [../music/sid-file-format.md](../music/sid-file-format.md) |

All numbers below have their low byte first.

### P00
| from | bytes | content |
|---:|---:|---|
| `$00` | 8 | `C64File` and 0 |
| `$08` | 16 | name in PETSCII, filled with 0 |
| `$18` | 1 | 0 |
| `$19` | 1 | length of a record in a REL file, else 0 |
| `$1A` | | the PRG |

`.s00` is a sequential file, `.u00` a USR file and `.r00` a REL file. If two names become the same on the PC, the next file is `.p01`.

### T64
| from | bytes | content |
|---:|---:|---|
| `$00` | 32 | text that begins with `C64`, filled with 0 |
| `$20` | 2 | version, such as `$0101` |
| `$22` | 2 | number of places in the directory |
| `$24` | 2 | number of files |
| `$26` | 2 | 0 |
| `$28` | 24 | name of the tape, filled with spaces |
| `$40` | 32 each | the directory |

One place in the directory:

| from | bytes | content |
|---:|---:|---|
| `$00` | 1 | 1 = a file, 0 = free |
| `$01` | 1 | type as on a disk: `$82` is PRG |
| `$02` | 2 | first address |
| `$04` | 2 | address behind the last byte |
| `$08` | 4 | where in the T64 the bytes begin. They have no address in front |
| `$10` | 16 | name, filled with spaces |

In some old files, the address behind the last byte is always `$C3C6`, which is wrong. A program that reads T64 should compare it with the size of the file.

### TAP
| from | bytes | content |
|---:|---:|---|
| `$00` | 12 | `C64-TAPE-RAW` |
| `$0C` | 1 | version: 0 or 1 |
| `$0D` | 1 | 0 = C64 |
| `$0E` | 1 | 0 = PAL, 1 = NTSC |
| `$0F` | 1 | 0 |
| `$10` | 4 | number of bytes after this header |
| `$14` | | the pulses |

A pulse is one byte: its length in cycles, divided by 8. In version 1, a 0 is followed by three bytes with the length in cycles. In version 0, a 0 only says that the pulse was too long for one byte.

### What the KERNAL writes on a tape
| pulse | byte in the TAP |
|---|---:|
| short | `$30` |
| medium | `$42` |
| long | `$56` |

These are the lengths that the program below writes.

| sign | pulses |
|---|---|
| start of a byte | long, medium |
| bit 0 | short, medium |
| bit 1 | medium, short |
| end of a copy | long, short |

A byte has its lowest bit first. After the eight bits comes one more, chosen so that the number of ones is odd. Each byte takes 20 pulses.

A block is written in this order: many short pulses, the numbers `$89` to `$81`, the data, and the XOR of all data. Then it comes once more, now with `$09` to `$01`. A program is two blocks: a header of 192 bytes, and the program without its address.

| from | bytes | content of the header |
|---:|---:|---|
| `$00` | 1 | 1 = BASIC program, 3 = program for a fixed address |
| `$01` | 2 | first address |
| `$03` | 2 | address behind the last byte |
| `$05` | 16 | name, filled with spaces |
| `$15` | 171 | spaces |

### G64
| from | bytes | content |
|---:|---:|---|
| `$00` | 8 | `GCR-1541` |
| `$08` | 1 | 0 |
| `$09` | 1 | number of tracks, usually 84: half tracks have their own places |
| `$0A` | 2 | room for each track, usually 7928 bytes |
| `$0C` | 4 each | where the track begins in the file; 0 = no track |
| `$15C` | 4 each | speed of the track, 0 to 3, when there are 84 tracks |

Where a track begins, two bytes give its length. The bits follow.

## examples
The whole program: [../examples/io/file-formats.py](../examples/io/file-formats.py)

`python file-formats.py write game.prg` makes `game.p00`, `game.t64` and `game.tap`. `python file-formats.py read game.tap` lists the programs in a file and writes each as a PRG.

```python
def tape_byte(value):
    bits = [value >> i & 1 for i in range(8)]
    bits.append(1 ^ sum(bits) & 1)                              # the number of ones is odd
    return bytes([LONG, MEDIUM]) + b''.join(bytes([MEDIUM, SHORT] if bit else [SHORT, MEDIUM]) for bit in bits)
```

The files were made from this program: [../examples/io/file-formats.asm](../examples/io/file-formats.asm). It is small, and it checks that every byte of it has arrived.

## constraints
- The program reads only what the KERNAL wrote on a tape. Turbo loaders have their own pulses, and each has its own.
- It reads the first copy of each block, and stops if a byte or the sum is wrong. It does not repair a bad tape with the second copy.
- VICE loads a T64 with its own routines in place of the KERNAL's, and it only reads files of type 1.

## verification
- Covers: P00, T64 and TAP as the Python program writes them, in VICE 3.11 x64sc. G64 is from the manual of VICE and is not tested here.
- A program with 256 random bytes checks its own sum and the address of its end. `scripts/test-vice.ps1` starts it from the PRG, the P00, the T64 and the TAP, and it is right each time. The KERNAL loads the TAP, pulse by pulse.
- A T64 with one wrong byte fails the test, as it should.
- The program reads its own three files back, and gets the same PRG each time.

## links
- what is on a disk: [disk-formats.md](disk-formats.md)
- load from a disk: [../kernal/file-io.md](../kernal/file-io.md)
- loaders, with their own way of using the disk: [../tools/irq-loaders.md](../tools/irq-loaders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page
- P00, T64, TAP and G64: [VICE manual, chapter 17](https://vice-emu.sourceforge.io/vice_17.html)
- what the KERNAL writes: c64-wiki.com, [Datassette Encoding](https://www.c64-wiki.com/wiki/Datassette_Encoding)
