---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Pack data in Kick Assembler and unpack it on the C64: RLE and a simple LZ."
keywords: [compression, RLE, LZ77, unpack, decruncher, packed data]
---

# Pack and unpack data
Two ways to make data smaller: RLE, which shortens runs of the same byte, and a simple LZ, which copies from data it has already unpacked. Kick Assembler packs the data while it assembles, and a short routine unpacks it on the C64.

## facts
- Pack the data on your PC and only unpack it on the C64. The two packers here are Kick Assembler functions, so the packing happens when the program is assembled.
- RLE saves space where a byte is repeated. It is good for pictures and screens with large empty areas, and useless for text.
- LZ copies from what is already unpacked. A repeated byte is just a special case: copy from one byte back. LZ therefore saves everything that RLE saves, and also finds patterns and words.
- You can unpack data over itself. Put the packed data at the end of the area it will fill, plus a few bytes more. `Margin` calculates how many.

## lookup
| data | bytes | RLE | cycles to unpack | LZ | cycles to unpack |
|---|---:|---:|---:|---:|---:|
| level map, 40 × 25 tiles | 1000 | 185 | 13119 | 66 | 21235 |
| English text | 690 | 697 | 11467 | 498 | 21250 |
| random bytes | 1000 | 1009 | 16886 | 1009 | 19482 |

| routine | bytes | cycles per byte, inner loop |
|---|---:|---:|
| `unrle` | 70 | repeated 11, others 16 |
| `unlz` | 84 | 19 |

The packed data is a series of blocks:

| first byte | then | meaning |
|---|---|---|
| `$00` | | the end |
| `$01`–`$7F` | that many bytes | copy them as they are |
| `$83`–`$FF`, RLE | one byte | write it (first byte − `$80`) times |
| `$83`–`$FF`, LZ | how far back, 1–255 | copy (first byte − `$80`) bytes from there |

## examples
The whole program: [../examples/algorithms/compression.asm](../examples/algorithms/compression.asm)

The most important lines:

```kickass excerpt
unlz: {
    ldy #0
    lda (from),y
    beq done
    bmi match
    sta len
!:  iny                         // copy len bytes, the first one first
    lda (from),y
    sta (to),y
    cpy len
    bne !-
    tya
    sec                         // from = from + len + 1
    adc from
    sta from
    bcc forward
    inc from+1
    bcs forward
match:
    and #$7f
    sta len
    iny
    lda to                      // copy = to - the next byte
    sec
    sbc (from),y
    sta copy
    lda to+1
    sbc #0
    sta copy+1
    dey
!:  iny                         // must be the first one first
    lda (copy),y
    sta (to),y
    cpy len
    bne !-
    clc
    lda from
    adc #2
    sta from
    bcc forward
    inc from+1
forward:
    clc
    lda to
    adc len
    sta to
    bcc unlz
    inc to+1
    bcs unlz
// ...
```

## constraints
- A copy in LZ MUST start with the first byte, because it can read bytes that it has just written.
- The packer looks only 255 bytes back. That is too short for a picture of 8000 bytes where the same pattern is one row higher: a row of a bitmap is 320 bytes.
- At each place the packer takes the longest copy it can find. That does not always give the smallest result.
- Data that cannot be packed grows by one byte for every 127 bytes, plus one for the end.
- `to` MUST point to the byte before the place where the data goes.
- To unpack data over itself, the packed data MUST end at least `Margin` bytes after the unpacked data: 1 to 8 bytes here.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Six blocks of data are unpacked and compared with the original. The test also checks where the unpacking stopped.
- The text is also unpacked over itself, with exactly the margin that was calculated.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong address to copy from fails the test, as it should.

## links
- stronger packers, measured: [packers.md](packers.md)
- packers as tools: [../tools/crunchers.md](../tools/crunchers.md)
- short codes for what comes often: [huffman.md](huffman.md)
- numbers with fewer than 8 bits: [../tasks/bitstream.md](../tasks/bitstream.md)
- levels from tiles: [../game/tilemaps.md](../game/tilemaps.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [RLE pack/unpack](https://codebase64.net/doku.php?id=base:rle_pack_unpack), by MagerValp — CC BY-NC-SA 4.0. The code is this repository's own.
