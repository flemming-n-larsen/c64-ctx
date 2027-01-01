---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Pack data in Kick Assembler and unpack it on the C64: RLE and a simple LZ."
keywords: [compression, RLE, LZ77, unpack, decruncher, packed data]
---

## facts
- Pack on the big computer and only unpack on the C64. The two packers here are Kick Assembler functions, so the data is packed when the program is assembled.
- RLE saves bytes that are repeated. It is good for pictures and screens with large empty areas, and useless for text.
- LZ copies from what is unpacked already. A repeated byte is only a special case: copy from one byte back. So it saves everything that RLE saves, and also patterns and words.
- Data can be unpacked over itself. Put the packed data at the end of the place, with a few bytes more. `Margin` calculates how many.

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

The packed data is a row of blocks:

| first byte | then | meaning |
|---|---|---|
| `$00` | | the end |
| `$01`–`$7F` | so many bytes | take them as they are |
| `$83`–`$FF`, RLE | one byte | write it (first byte − `$80`) times |
| `$83`–`$FF`, LZ | how far back, 1–255 | copy (first byte − `$80`) bytes from there |

## examples
The whole program: [../examples/algorithms/compression.asm](../examples/algorithms/compression.asm)

The most important lines:

```kickass excerpt
.const from = $fb               // packed data
.const to = $fd                 // the byte before the place it goes to
.const copy = $f9
.const len = $f8
// ...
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
done:
    rts
}
unlz_end:
```

## constraints
- A copy in LZ MUST take the first byte first: it can read bytes that it has just written.
- The packer looks only 255 bytes back. A picture of 8000 bytes, where the same pattern is one row higher, needs more: a row of a bitmap is 320 bytes.
- The packer takes the longest copy at each place. That is not always the smallest result.
- Data that cannot be packed grows by one byte for each 127, and one for the end.
- `to` MUST point to the byte before the place.
- To unpack over itself, the packed data MUST end at least `Margin` bytes after the unpacked data: 1 to 8 bytes here.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Six blocks are unpacked and compared with the original, and also the place where the unpacking stopped.
- The text is unpacked over itself with exactly the margin that was calculated.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong address to copy from.

## links
- packers as tools: [../tools/crunchers.md](../tools/crunchers.md)
- numbers with fewer than 8 bits: [../tasks/bitstream.md](../tasks/bitstream.md)
- levels from tiles: [../game/tilemaps.md](../game/tilemaps.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [RLE pack/unpack](https://codebase64.net/doku.php?id=base:rle_pack_unpack) — CC BY-NC-SA 4.0. The code is this repository's own.
