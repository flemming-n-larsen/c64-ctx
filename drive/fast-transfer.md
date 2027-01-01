---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Two bits at a time from the 1541 to the C64 with ATN as clock: 134 cycles per byte."
keywords: [fast loader, two bit transfer, 2-bit, ATN, serial bus, DD00, fastload]
---

# Send data fast from the drive
The KERNAL needs about 2,075 cycles to fetch one byte from a 1541. The routine here needs 134. It works while the picture is on and while interrupts run, because the C64 decides when each pair of bits is sent.

## facts
- The serial bus has two lines that the drive can use for data, CLOCK and DATA. So two bits can be sent at once, and a byte takes four steps.
- The C64 changes ATN each time it is ready for the next two bits. The drive waits for that change, so it does not matter if the C64 is late.
- Bad lines, sprites and interrupts on the C64 make the transfer slower, but they cause no errors. Each side only needs a shortest time.
- The drive has `SEI` in force while it sends, because there the time does matter.
- Each byte is put together with `EOR` and `LSR`. At the end one `EOR` removes what the other bits of `$DD00` have put in.

## lookup
### Cycles per byte, average of a page, PAL
| how | cycles | bytes per second |
|---|---:|---:|
| KERNAL `ACPTR`, picture on | 2,075 | 475 |
| this routine, picture off, no interrupts | 126 | 7,800 |
| picture on and the interrupt of the KERNAL | 134 | 7,350 |
| the same and eight sprites over each other | 141 | 7,000 |

This is only the way over the cable. Reading from the disk takes longer: see [irq-loader.md](irq-loader.md).

### Shortest waits before each of the four readings
| | first | second | third | fourth |
|---|---:|---:|---:|---:|
| PAL | 18 | 4 | 4 | 6 |
| PAL and NTSC | 18 | 6 | 6 | 8 |
| in the example | 24 | 8 | 8 | 10 |

The C64 is about 4 % faster in NTSC, but the drive is not. Waits that are just long enough on PAL give wrong bytes there.

## examples
The whole program: [../examples/drive/fast-transfer.asm](../examples/drive/fast-transfer.asm)

The C64 fetches a byte:

```kickass excerpt
getbyte:
    ldx #ON
    stx $dd00                   // first two bits, please
    ldx #OFF
    Wait(24)
    lda $dd00                   // bits 7 and 6: DATA and CLOCK
    stx $dd00                   // next two
    lsr
    lsr
    ldx #ON
    Wait(8)
    eor $dd00
    stx $dd00
    lsr
    lsr
    ldx #OFF
    Wait(8)
    eor $dd00
    stx $dd00
    lsr
    lsr
    Wait(10)
    eor $dd00
    eor #BANK ^ %10             // take away what bits 0 to 3 of $DD00 have put in
    rts
```

The drive sends the first four bits. The other four go the same way:

```kickass excerpt
    lda first,x
!:  bit BUS                     // wait until ATN goes down
    bpl !-
    sta BUS
    lda second,x
!:  bit BUS                     // and up
    bmi !-
    sta BUS
```

## constraints
- Only one drive may be on the bus. When ATN goes down, every other drive answers too.
- Each byte written to `$1800` MUST have bit 4, ATNA, equal to the state of ATN. Otherwise a chip in the drive pulls DATA down by itself, and the bit is lost.
- Leave at least 10 cycles in your own code between the end of `getbyte` and the next call. `sta $4000,y`, `iny` and `bne` take exactly that.
- When the drive says that a block is ready, wait a moment before the first `getbyte`. The drive has to look up the first byte. `waitblock` does this.
- While you fetch data, no interrupt may write to `$DD00` or change the VIC bank, because the bits of the bank are read together with the data. The [loader](irq-loader.md) takes them out, so there you can change the bank with `$DD02`.
- The waits were found in VICE. On real machines the lines take time to rise, so test there before you make them shorter.

## verification
- Covers: the transfer from drive to C64, in VICE with a 1541, on PAL and NTSC. Real hardware has not been run.
- The test sends 8 KB, 32 different pages, with the picture on and the interrupt of the KERNAL running. Every byte is compared.
- The shortest waits were found by running copies in which the waits were changed in steps of 2 cycles.
- The time of the KERNAL was measured with 256 bytes from the memory of the drive, so the disk is not part of it.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte is right and the time is below 150 cycles per byte. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits 8 cycles before the first reading fails the test, as it should.

## links
- how the program gets into the drive: [own-code.md](own-code.md)
- a loader that uses it: [irq-loader.md](irq-loader.md)
- the bits of `$DD00`: [../io/cia2.md](../io/cia2.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: [C64-Wiki: Comparison of IRQ loaders](https://www.c64-wiki.com/wiki/Comparison_of_IRQ_loaders)
- background: [Cadaver: IRQ-loader dissected](https://cadaver.github.io/rants/irqload.html)
- The code is this repository's own.
