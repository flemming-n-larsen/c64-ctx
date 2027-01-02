---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Let the 1541 calculate together with the C64: a fractal picture in little more than half the time."
keywords: [1541, second CPU, drive calculates, parallel, co-processor, Mandelbrot, drive code]
---

# The disk drive as a second CPU
The 1541 has its own 6502 with 1 MHz and 2 KB of RAM, and it has nothing to do while no file is loaded. Here it calculates half of a picture. The C64 begins with the top row, the drive with the bottom row, and they meet where they meet.

## facts
- Both run the same code. In the example it is one macro, assembled once for each.
- The drive is a little faster than a C64 with the picture on, since no VIC-II takes cycles from it.
- The gain depends on how much the drive has to send. One row takes the drive about half a second to calculate and has 40 values of 4 bits, so the transfer hardly counts.
- Nobody has to plan who does what. Each side takes the next row from its own end, so a hard row on one side is made up for on the other.
- The drive pulls DATA down when a row is ready, and waits. The C64 looks at DATA between two points, which costs 13 cycles.
- The simple transfer is enough here: each time the C64 changes CLOCK, the drive puts one bit on DATA. The C64 can be late by any time, so bad lines do no harm.

## lookup
| who calculates | frames, PAL |
|---|---:|
| the C64 | 539 |
| the C64 and the drive | 282 |

The screen was on both times. Each side made 11 of the 22 rows.

### What the drive can do for you
| good work for the drive | why |
|---|---|
| long calculations with a short answer: paths, tables, fractals, the next level | little to send |
| unpacking or sorting data that is on the disk | it has the data already |
| bad: anything needed in every frame with many bytes | the cable is slower than the CPU, see [fast-transfer.md](fast-transfer.md) |

## pictures
![The Mandelbrot set in large colored squares](../images/second-cpu.png)

The finished picture, 40×22 points. One half was made in the drive.

## examples
The whole program: [../examples/drive/second-cpu.asm](../examples/drive/second-cpu.asm)

The drive calculates a row, and sends it bit by bit:

```kickass excerpt
send:
    lda line,x
    sta value
    ldy #2
bits:
    lda #%00000100
!:  bit $1800                   // until CLOCK goes down
    beq !-
    lda #0
    lsr value
    rol
    asl
    sta $1800
    lda #%00000100
!:  bit $1800                   // until it goes up
    bne !-
    lda #0
    lsr value
    rol
    asl
    sta $1800
    dey
    bne bits
    inx
    cpx #COLUMNS
    bne send
```

After each row, the C64 tells the drive whether it is done. It holds DATA down while it lets CLOCK go up, and the drive then returns to the DOS.

```kickass excerpt
    dec row
    lda $1800                   // is DATA down now? Then the C64 has all it needs
    lsr
    bcc nextrow
    rts                         // back to the DOS
```

## constraints
- The drive has 2 KB of RAM, and the DOS needs the first part. This program uses `$0300` upwards, where the DOS keeps its buffers. Load no file while it runs.
- While the C64 waits for the drive to answer, it must give it time: 58 cycles for each bit here. Less than the drive needs gives wrong bits.
- The C64 MUST leave ATN alone while the drive calculates. Otherwise the drive answers by itself on DATA, and the C64 takes it for a finished row.
- Other drives on the bus hear the commands too. They should be off.
- It only works with a real 1541 or an exact copy of it, such as VICE with true drive emulation.

## verification
- Covers: the picture with and without the drive, on PAL in VICE with a 1541. Real hardware has not been run.
- The program compares both pictures point by point, and the time must be less than 5/8. The frames were read from the program's own counter.
- A program in Python calculated the same picture with the same rounding: no differences in the 880 points. `image:` locks the result.
- A copy in which the C64 waits only 18 cycles for the drive fails the test, and so does a copy in which the drive's rows are never fetched.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- how to start a program in the drive: [own-code.md](own-code.md)
- a much faster transfer: [fast-transfer.md](fast-transfer.md)
- the fractal in detail: [../effects/fractals.md](../effects/fractals.md)
- multiply faster, with tables: [../math/multiply.md](../math/multiply.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
