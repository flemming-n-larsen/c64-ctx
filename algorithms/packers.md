---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "ZX0, Exomizer, ByteBoozer, TSCrunch, LZSA and RLE on the same files: size and cycles."
keywords: [packer comparison, ZX0, Dali, Exomizer, TSCrunch, LZSA, ByteBoozer, unpack speed]
---

# Which packer to choose
Eight ways to pack a picture, a program and a tune, compared on the same three files: how small they get, and how long the C64 needs to unpack them. The page also has a short unpacker for ZX0 that you can use in your own program.

## facts
- ZX0 and Dali are the best choice for most data that comes from disk. Only Exomizer packs smaller, by less than 3 %, and it takes about twice as long to unpack.
- TSCrunch unpacks fastest of those that pack well. Choose it for data that is already in memory, such as levels or the parts of an animation.
- When you load from disk, the size counts more than the time to unpack. A picture that is 750 bytes smaller saves half a second with a fast loader, and almost two seconds with the KERNAL.
- RLE only helps where the same byte is repeated. On the program it saves 21 %, the others save 42 to 63 %.
- Dali packs in the ZX0 way but stores the bits differently, so that the unpacker is faster. You cannot use the unpacker of one with data from the other.

## lookup
### Size in bytes
| packer | picture | program | tune |
|---|---:|---:|---:|
| not packed | 10,240 | 4,650 | 3,335 |
| Exomizer 3.1.3b0 | 5,647 | 1,710 | 980 |
| ZX0 2.2, Dali 0.3.6 | 5,730 | 1,756 | 986 |
| ByteBoozer 2 | 5,813 | 2,005 | 1,042 |
| LZSA2 1.4.1 | 6,049 | 1,817 | 1,039 |
| TSCrunch 1.4 | 6,474 | 2,407 | 1,136 |
| LZSA1 1.4.1 | 6,534 | 2,266 | 1,138 |
| LZ of [compression.md](compression.md) | 7,104 | 2,717 | 1,202 |
| RLE of [compression.md](compression.md) | 7,276 | 3,695 | 1,267 |

### Cycles to unpack, display off
| unpacker | its bytes | picture | program | tune |
|---|---:|---:|---:|---:|
| RLE | 70 | 181,160 | 80,716 | 45,261 |
| TSCrunch, `decrunch.asm` | 199 | 219,212 | 112,262 | 47,012 |
| TSCrunch, `decrunch_small.asm` | 177 | 225,197 | 115,171 | 48,174 |
| TSCrunch, `decrunch_extreme.asm` | 243 | 218,489 | 111,539 | 41,951 |
| LZ | 84 | 256,029 | 130,675 | 71,312 |
| LZSA1, `decompress_faster_v1.asm` | 191 | 337,551 | 150,045 | 79,772 |
| LZSA2, `decompress_faster_v2.asm` | 256 | 438,810 | 175,296 | 97,612 |
| Dali, `dzx0_dali.asm` | 262 | 483,108 | 182,982 | 98,044 |
| ZX0, `dzx0_orig_zx0_v2.asm` | 237 | 527,656 | 201,931 | 103,000 |
| ByteBoozer 2, `Decruncher.inc` | 245 | 569,004 | 246,876 | 116,013 |
| ZX0, the unpacker on this page | 207 | 850,771 | 325,544 | 152,426 |
| Exomizer, `exodecrunch.asm` | 464 | 1,038,908 | 390,234 | 207,730 |

A PAL frame has 19,656 cycles. Exomizer's 464 bytes include a table of 156 bytes and the routine that fetches a byte.

### The picture from disk to memory, in seconds
Calculated from the two tables, with 1,500 bytes per second for [the loader in this repository](../drive/irq-loader.md) and 400 for the KERNAL.

| packer | own loader | KERNAL |
|---|---:|---:|
| not packed | 6.8 | 25.6 |
| Dali | 4.3 | 14.8 |
| ByteBoozer 2 | 4.5 | 15.1 |
| LZSA2 | 4.5 | 15.6 |
| TSCrunch | 4.5 | 16.4 |
| ZX0, the unpacker on this page | 4.7 | 15.2 |
| LZSA1 | 4.7 | 16.7 |
| Exomizer | 4.8 | 15.2 |
| RLE | 5.0 | 18.4 |

## examples
The unpacker alone, to import in your program: [../examples/algorithms/unzx0.asm](../examples/algorithms/unzx0.asm). Its test: [../examples/algorithms/zx0.asm](../examples/algorithms/zx0.asm). Write the addresses to `zx0.from` and `zx0.to` and call `zx0.unzx0`.

Pack the file on your PC with `zx0 level.bin level.zx0`, and include it with `.import binary`. The main loop of the unpacker:

```kickass excerpt
literals:
    jsr number
// ...
    lda from
    ldx from+1
    jsr move
    sty from                    // Y and A: the place after the last byte read
    sta from+1
// ...
    jsr getbit
    bcs newback
    jsr number                  // once more the same distance
copy:
    lda to                      // from = to - distance
    clc
    adc back
    pha
    lda to+1
    adc back+1
    tax
    pla
    jsr move
    jsr getbit
    bcc literals
```

## constraints
- The unpacker on this page is for ZX0 version 2. Do not use the options `-c` (the older format) or `-b` (backwards).
- It is written to be short and easy to read. Use the one from Bitfire when speed matters: it takes almost 40 % less time.
- The unpacked data MUST NOT overwrite packed data that has not been read yet. Here the two were kept apart. Unpacking over itself was not tested.
- Other data gives other numbers. Try two or three packers on your own files.
- Some packers write an address in front of the data. Dali and ByteBoozer write four bytes, which are not counted above.

## verification
- Covers: the sizes, cycles and results of all unpackers in the tables, in VICE. Real hardware has not been run.
- Every packer was built from its official source on 2027-01-01. Every unpacked file was compared with the original, byte by byte. The timer of CIA 2 counted the cycles, with the display off and no interrupts; the call itself adds about 30.
- The picture is `Pic.prg` from the source of ByteBoozer 2. The program is [../examples/game/scrolling.asm](../examples/game/scrolling.asm) and the tune is [../examples/music/player.asm](../examples/music/player.asm), each assembled and without its first two bytes.
- Versions: ZX0 `ecde3a2`, Bitfire with Dali `e22bbde`, TSCrunch `1954ff1`, LZSA `15ee2df`, ByteBoozer 2 `2fb40ff`, Exomizer `ba91318`. Options: `lzsa -r -f1` or `-f2`, `exomizer mem -l none`, `dali --no-inplace`; the others without options. ByteBoozer's unpacker was rewritten for Kick Assembler, line by line.
- `scripts/test-vice.ps1` runs the example of this page: a level map of 1,000 bytes, packed to 55, unpacks in 28,135 cycles. It only reaches `passed:` when every byte, both end addresses and the cycle number are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that forgets the high byte of a length fails the test, as it should.

## links
- how RLE and LZ work: [compression.md](compression.md)
- where to get the packers: [../tools/crunchers.md](../tools/crunchers.md)
- load the packed file: [../drive/irq-loader.md](../drive/irq-loader.md)
- unpack while it loads, and when packing pays: [../drive/load-unpack.md](../drive/load-unpack.md)
- load and show a packed picture: [../drive/load-picture.md](../drive/load-picture.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- format and packer: [ZX0](https://github.com/einar-saukas/ZX0)
- packer and unpackers: [Bitfire](https://github.com/bboxy/bitfire), [TSCrunch](https://github.com/tonysavon/TSCrunch), [LZSA](https://github.com/emmanuel-marty/lzsa), [ByteBoozer 2](https://github.com/luigidifraia/ByteBoozer2), [Exomizer](https://bitbucket.org/magli143/exomizer)
- The code is this repository's own.
