---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Send a program to the 1541, run it there while the C64 goes on, and fetch the result."
keywords: [1541, drive code, M-W, M-E, M-R, job queue, drive memory, VIA]
---

# Your own program in the disk drive
The 1541 can run a program that you send to it, and the C64 is free meanwhile. The example sends one that reads a sector and adds up the ROM of the drive, and then fetches the answer. Every fast loader begins this way.

## facts
- `M-W` writes to the memory of the drive, `M-E` starts a program there, and `M-R` reads the result. They are sent to channel 15, as in [../kernal/serial-bus.md](../kernal/serial-bus.md).
- After `M-E` the C64 goes on at once. The drive works alone, and with `RTS` it goes back to its own system, the DOS.
- The drive can show that it is done by letting go of a line of the serial bus. The C64 sees it in `$DD00`.
- To read a sector, put track and sector in `$06` and `$07` and the job number `$80` in `$00`. The interrupt of the DOS reads the sector to `$0300` and then writes the answer in `$00`: 1 means no error.
- The first thing to send is the command `I`, or load a file. Otherwise the DOS does not know the ID of the disk, and the read job ends with error 11.

## lookup
The whole map, with the bits of `$1C00` and the zero page, is in [memory-map.md](memory-map.md).

### Memory of the 1541
| address | what |
|---:|---|
| `$0000`–`$07FF` | RAM |
| `$0100`–`$01FF` | stack |
| `$0300`, `$0400`, `$0500`, `$0600`, `$0700` | the five buffers, numbers 0 to 4, 256 bytes each |
| `$1800` | VIA 1: the serial bus |
| `$1C00` | VIA 2: motor, head, light |
| `$C000`–`$FFFF` | ROM |

### Jobs
| address | what |
|---:|---|
| `$00`–`$04` | job for buffer 0 to 4. Bit 7 is set until the job is done |
| `$06`, `$07` | track and sector for buffer 0; `$08`, `$09` for buffer 1, and so on |
| `$12`, `$13` | ID of the disk |

### `$1800`, seen from the drive
| bit | direction | signal |
|---:|---|---|
| 0 | in | DATA |
| 1 | out | DATA |
| 2 | in | CLOCK |
| 3 | out | CLOCK |
| 4 | out | ATNA: answer to ATN, see [fast-transfer.md](fast-transfer.md) |
| 7 | in | ATN |

Here 1 means that the line is pulled down, for inputs too. In `$DD00` the inputs are the other way around: a line that is down reads 0.

## examples
The whole program: [../examples/drive/own-code.asm](../examples/drive/own-code.asm)

The part that runs in the drive:

```kickass excerpt
.pseudopc DRIVE {
    lda VIA1                    // pull DATA down: "busy"
    ora #DATA_OUT
    sta VIA1
    lda #18                     // read track 18, sector 0 into buffer 0, $0300
    sta $06
    lda #0
    sta $07
    lda #$80                    // job "read": the interrupt of the drive does it
    sta $00
    cli
!:  lda $00
    bmi !-                      // 1 = done without error
    sta result + 2
// ...
    lda VIA1                    // let DATA go: "ready"
    and #255 - DATA_OUT
    sta VIA1
    rts                         // back to the DOS
```

## constraints
- One `M-W` carries at most 35 bytes of data. With 36 nothing is written, and you get no error on the C64. The example sends 32 at a time.
- The DOS uses the buffers itself. Your program in `$0500` is only safe until the next command or file.
- The stack and the zero page belong to the DOS as well. Change only what you need.
- The job needs the interrupt of the drive, so the program must not have `SEI` in force while it waits.
- The addresses are those of the 1541. Other drives have other memory.

## verification
- Covers: sending, starting and answering, in VICE with a 1541 and its real ROM. Real hardware has not been run.
- The sum of the 16,384 bytes of ROM must be `$641F`, as calculated from the ROM file. From the sector the program must get the ID of the disk, `01`, and the track of the directory, 18.
- The C64 counts frames while the drive works. The answer came after 25 to 60 frames, because the disk has to start turning.
- The limit of `M-W` was found by sending 32 to 40 bytes and reading them back.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that reads sector 1 fails the test, as it should.

## links
- next step: [fast-transfer.md](fast-transfer.md)
- the calls of the KERNAL: [../kernal/serial-bus.md](../kernal/serial-bus.md)
- what is in a sector: [../io/disk-formats.md](../io/disk-formats.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: [Cadaver: IRQ-loader dissected](https://cadaver.github.io/rants/irqload.html)
- The code is this repository's own.
