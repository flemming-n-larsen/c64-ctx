---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Unpack a file while it loads, and when packing pays: frames, disk blocks, RAM and CPU."
keywords: [unpack while loading, streaming, depack, ZX0, is packing worth it, load time, packed file, trackmo]
---

# Unpack while it loads
A file from disk can be unpacked block by block as it arrives. This page has a loader that does it, and the numbers that tell when it pays to pack a file at all.

## facts
- Packing pays for almost everything you load from disk. The disk is slow: each block that is not there saves about 6.4 frames.
- The C64 waits for the disk most of the time. The unpacker uses that waiting time, so unpacking while loading costs few frames or none beside a light effect. Beside one of 9,500 cycles it costs about 40.
- The packed file is never in memory as a whole. One buffer of 254 bytes at `$0200` is enough.
- The unpacker asks for bytes, and the loader fetches the next block when the buffer is empty. The drive waits until the C64 asks for it.
- An effect in an interrupt goes on as before. It takes the same time from the unpacker as from any other main program.
- While the C64 unpacks a block, the disk turns on. If it takes too long, the next sector has gone by, and the disk must turn once more. So a heavy effect needs sectors further apart than for loading alone.

## lookup
### When does it pay?
| your data | pack it? |
|---|---|
| gets smaller by a fifth or more | yes, with either way |
| gets a little smaller | only if you unpack while it loads |
| does not get smaller: random data, or data that is packed already | no: nothing is gained on the disk or in time |
| is in memory already and needed at once | not for the time: [packers.md](../algorithms/packers.md) has the cycles of each unpacker |

The fifth is calculated for an effect of 1,100 cycles: to unpack the picture with more detail afterwards takes 49 frames, as long as it takes to load 8 of its 41 blocks. With an effect of 9,500 cycles it is a little more than a quarter.

### Space on the disk
| data | bytes | packed | blocks | packed | on one disk of 664 blocks |
|---|---:|---:|---:|---:|---|
| picture of this page | 10,048 | 2,150 | 40 | 9 | 73 instead of 16 |
| picture with more detail | 10,239 | 5,730 | 41 | 23 | 28 instead of 16 |
| program | 4,650 | 1,756 | 19 | 7 | 94 instead of 34 |
| random bytes | 8,000 | 8,026 | 32 | 32 | 20 |

### Frames from the call to the finished data, PAL
50 frames are one second. Each number is the mean of four loads, with the best of the distances 12, 13, 14 and 16.

| data | effect, cycles per frame | not packed | load, then unpack | unpack while it loads |
|---|---:|---:|---:|---:|
| picture of this page | 1,100 | 320 | 146 | 129 |
| | 3,700 | 323 | 149 | 131 |
| | 6,200 | 319 | 156 | 141 |
| | 9,500 | 402 | 184 | 171 |
| picture with more detail | 1,100 | 324 | 260 | 209 |
| | 3,700 | 328 | 267 | 208 |
| | 6,200 | 325 | 278 | 233 |
| | 9,500 | 402 | 344 | 289 |
| program | 1,100 | 189 | 131 | 118 |
| | 6,200 | 185 | 138 | 119 |
| random bytes, distance 12 | 1,100 | 273 | 273 | 269 |
| | 6,200 | 271 | 285 | 271 |

To load the packed picture with more detail without unpacking it takes 211 frames with the smallest effect. Unpacking while loading adds nothing to that. The picture of this page takes 117, so there it adds 12: each packed byte becomes more data, and the unpacker has more to do between two blocks.

Spindle is a finished loader, and it loads and unpacks the same data in less than a third of the time: 38 frames for the picture. Its numbers are in [irq-loaders.md](../tools/irq-loaders.md).

One turn of the disk is 10 frames. Differences smaller than that can come from where the disk was when the load began.

### Best distance between the sectors
| effect, cycles per frame | loading alone | unpacking while loading |
|---:|---:|---:|
| 1,100 | 12 | 12 |
| 3,700 | 12 | 12 |
| 6,200 | 12 | 14 |
| 9,500 | 16 | 14 or 16 |

With 6,200 cycles and distance 12, the picture with more detail took 266 frames, and with 14 it took 233.

### Memory
| what | load, then unpack | unpack while it loads |
|---|---:|---:|
| loader | 262 | 262 |
| unpacker | 207 | 341 |
| buffer | | 254, at `$0200` |
| room for the packed file | all of it | none |
| zero page | `$F5`–`$F9`, `$FB`–`$FE` | the same |

## pictures
![The program after the test: 313 frames not packed, 116 to load the packed file, 146 with unpacking, 127 when it is unpacked while it loads](../images/load-unpack.png)

## examples
| file | what |
|---|---|
| [stream.asm](../examples/drive/stream.asm) | loads and unpacks at the same time, to import in your program |
| [load-unpack.asm](../examples/drive/load-unpack.asm) | makes a disk and loads one picture in all three ways |
| [loader.asm](../examples/drive/loader.asm) | the loader, explained in [irq-loader.md](irq-loader.md) |
| [unzx0.asm](../examples/algorithms/unzx0.asm) | the unpacker, explained in [packers.md](../algorithms/packers.md) |

Call `loader.install` once, as always. Then load a file with the name or [the place on the disk](direct-load.md) at X/Y:

```kickass excerpt
    lda #<OUT
    sta stream.target
    lda #>OUT
    sta stream.target+1
    ldx #<name
    ldy #>name
    jsr stream.load
```

The unpacker gets its bytes here. When the buffer is empty, the next block is fetched:

```kickass excerpt
getbyte:                        // as in unzx0.asm: keeps carry and X
    lda next
    eor last
    beq empty
    ldy next
    lda BUFFER,y
    inc next
    rts
```

An error can come deep inside the unpacker. The stack pointer from the beginning brings the program straight back to your call:

```kickass excerpt
broken:
    ldx stack: #0
    txs
    rts                         // carry set
```

## constraints
- The KERNAL MUST be switched off, or you must move `BUFFER`: BASIC and the KERNAL use `$0200`–`$02FF`.
- The file MUST be a PRG with two address bytes and then only the data from `zx0`, version 2, without options. The two bytes are not used: the data goes to `stream.target`.
- Carry set means: not found, not readable, or the end is missing. Part of the data has then been written. A file with wrong bytes in it is not noticed, and the unpacker may write anywhere.
- Nobody may use the memory the data goes to until the call is back.
- All rules of [the loader](irq-loader.md) apply here too.

## verification
- Covers: PAL in VICE with a 1541. Real hardware has not been run, and a real drive at another speed has not been tested.
- The program loads the picture in all three ways, twice, and compares every byte. It demands that unpacking while loading is faster than unpacking afterwards, and that this is faster than the picture that is not packed.
- It then asks for a file that does not exist and for one whose end is missing: both must come back with an error. The last file has 600 bytes that cannot be packed, which go over two ends of the buffer. Every byte and the end address must be right.
- The tables come from copies of the program with other data, effects and distances, and four loads in place of two. The picture with more detail and the program are those of [packers.md](../algorithms/packers.md), the picture without its last byte. The blocks are calculated with 254 bytes for each, and the files for one disk from that.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all this is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that forgets the high byte of the address in a long piece fails the test, as it should. So does one that does not save the carry while it fetches a block.

## links
- a picture behind a running effect: [load-picture.md](load-picture.md)
- a demo that loads its parts: [../effects/multi-part.md](../effects/multi-part.md)
- how packing works: [../algorithms/compression.md](../algorithms/compression.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- packer: [ZX0](https://github.com/einar-saukas/ZX0) by Einar Saukas, version 2.2
- The code and the picture are this repository's own.
