---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "The code on a 1541 disk, and a loop that decodes a sector while it passes under the head."
keywords: [GCR, 1541, sync mark, sector header, decode on the fly, drive code, disk read]
---

# GCR: read and decode a sector while the disk turns
A 1541 stores 4 bits of data as 5 bits on the disk. The DOS first reads a whole sector and decodes it afterwards, while the next sectors pass by. The loop here decodes as fast as the disk delivers, so the data is ready as soon as the sector has passed. Linus Åkesson (lft) found the method.

## facts
- The head can only see changes, and it loses its place in a long row of zeros. So each 4 bits become a pattern of 5 bits, chosen so that there are never more than two zeros in a row.
- A longer row of ones than data can have is a sync mark. Data never has more than eight, so the mark shows where a header or a sector begins. Bit 7 of `$1C00` is 0 while it passes.
- After the mark, the drive sets the V flag of its CPU for each new byte at `$1C01`, if bit 1 of `$1C0C` is on. `BVC *` waits for it.
- Four bytes of data are five bytes on the disk, and the groups of five bits lie across the borders of the bytes. The usual way is to shift them into place, which takes too long.
- The trick is not to shift. The bits of a group are used as an index where they stand. One table has the odd groups and another the even ones, and no two patterns then meet at the same place.
- The sector goes to the stack with `PHA`, which takes 3 cycles and needs no index register.

## lookup
| data | on the disk | data | on the disk |
|---:|---|---:|---|
| 0 | `01010` | 8 | `01001` |
| 1 | `01011` | 9 | `11001` |
| 2 | `10010` | A | `11010` |
| 3 | `10011` | B | `11011` |
| 4 | `01110` | C | `01101` |
| 5 | `01111` | D | `11101` |
| 6 | `10110` | E | `11110` |
| 7 | `10111` | F | `10101` |

### Time
| tracks | sectors | cycles for each byte from the head | for five |
|---|---:|---:|---:|
| 1–17 | 21 | 26 | 130 |
| 18–24 | 19 | 28 | 140 |
| 25–30 | 18 | 30 | 150 |
| 31–35 | 17 | 32 | 160 |

The loop needs 128 cycles for five bytes, and 130 with the extra `NOP` for the slow tracks.

### A sector on the disk
| part | bytes of data, decoded |
|---|---|
| sync mark | |
| header | `$08`, sum, sector, track, second character of the ID, first character, `$0F`, `$0F` |
| gap | 9 bytes, not decoded |
| sync mark | |
| data | `$07`, 256 bytes, sum, 0, 0 |
| gap | |

The sum of the header is sector EOR track EOR both characters of the ID. The sum of the data is the EOR of all 256 bytes. The first byte on the disk is `$52` for a header and `$55` for data.

### The index for each group
The five bytes are B1 to B5. Each group gives an index into one of the two tables.

| group | bits | table | value |
|---|---|---|---|
| 1 | B1 AND `$F8` | odd | high half of byte 1 |
| 2 | B1 AND `$07`, B2 AND `$C0` | even | low half |
| 3 | B2 AND `$3E` | odd | high half of byte 2 |
| 4 | B3 AND `$F0`, and bit 0 of B2 | even | low half |
| 5 | B3 AND `$0F`, B4 AND `$80` | odd | high half of byte 3 |
| 6 | B4 AND `$7C` | even | low half |
| 7 | B5 AND `$E0`, B4 AND `$03` | odd | high half of byte 4 |
| 8 | B5 AND `$1F` | even | low half |

## examples
The program writes all sectors of five tracks with changing bytes. Then it reads each track again with the loop, compares every byte, and checks the sum. The sectors are taken in the order in which they come.

The whole program: [../examples/drive/gcr.asm](../examples/drive/gcr.asm)

The loop runs in the zero page, and writes half of each index into its own `LDA` instructions:

```kickass excerpt
    nop                         // only on tracks 25 to 35: B3 comes later there
    lax HEAD                    // B3, in A and X
    and #%11110000
    adc #0                      // the bit in the carry, and V is clear again
    tay
q3: lda odd
    ora even,y                  // q4
    bvc *                       // B4 is ready
    pha
    lda #%00001111
    sax.zp q5 + 1               // A AND X, and both stay as they are
    lax HEAD                    // B4
    and #%10000000
    tay
    lda #%00000011
    sax.zp q7 + 1
    lda #%01111100
    sbx #0                      // X = A AND X
q5: lda odd,y
    ora even,x                  // q6
    pha
```

`LAX`, `SAX` and `SBX` are undocumented opcodes: see [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).

## constraints
- The program must have the drive to itself while it reads: `SEI`, and no `JSR`, because the stack is full of data. The example saves the zero page and the stack of the DOS and puts them back.
- The first byte of data lies at `$0100`, the next at `$01FF`, and the others below it.
- On tracks 1 to 17 there are 2 cycles to spare in 130. With the extra `NOP` there are none, and the loop fails there.
- The loop cannot add up the sum as it goes. Do it afterwards, in the drive or in the C64.
- Checking a sector takes longer than the gap, so the example misses the next sector. It reads a track in about two turns.
- The example waits for ever if there is no disk or no such sector. A loader needs a way out.

## verification
- Covers: reading 92 sectors on tracks 1, 19, 25, 31 and 35 in VICE, with a 1541 and its real ROM. Every byte was right. Real hardware has not been run, where the speed of the disk varies.
- The sectors were written by the DOS. The fields of the header were read from the disk and decoded by a program in Python.
- The program counts the turns of the disk, and demands fewer than four for each track.
- A copy with the extra `NOP` on all tracks fails the test, as it should. A copy without it on any track passed in VICE. lft writes that the slowest tracks need it.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- the chips of the drive: [memory-map.md](memory-map.md)
- tracks and sectors: [../io/disk-formats.md](../io/disk-formats.md)
- send the data: [fast-transfer.md](fast-transfer.md)
- a complete loader, which lets the DOS read: [irq-loader.md](irq-loader.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- the method, the tables and the order in the loop: Linus Åkesson, [GCR decoding on the fly](https://www.linusakesson.net/programming/gcr-decoding/index.php)
