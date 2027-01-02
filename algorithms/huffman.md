---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Codes of different length for text and other data, with a tree of at most 128 bytes."
keywords: [Huffman, variable length code, prefix code, text packing, tree, game text]
---

# Short codes for what comes often
A Huffman code gives a common letter few bits and a rare one many. The routine on this page gets one character at a time, so a long text can stay packed in memory while the program shows it.

## facts
- The codes form a tree. From the top, each bit of the data leads left or right, until the way ends at a character.
- To build the tree, join the two rarest characters to one entry with the sum of their counts. Do this again with the entries that are left, until there is one. Kick Assembler does it while it assembles.
- No code is the beginning of another one, so no marks are needed between them.
- Every joint is two bytes: where a 0 leads, and where a 1 leads. A value of `$80` or more is a character.
- The number of different characters decides the size of the tree: two bytes for each, minus two.

## lookup
The example is an English text of 728 characters, 30 of them different.

| stored as | bytes |
|---|---:|
| one byte per character | 728 |
| 5 bits per character, which is enough for 32 different ones | 455 |
| Huffman code | 374, and 58 for the tree |

The code for a space is `00`, for `e` it is `100`, and for `x` `11000011`. The longest code has 10 bits, the average is 4.1.

| routine | does | out | bytes | cycles |
|---|---|---|---:|---:|
| `character` | get the next character | A, 0 to 63 | 32 | 43–244, on average 96 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

## examples
The whole program: [../examples/algorithms/huffman.asm](../examples/algorithms/huffman.asm)

```kickass excerpt
// Get the next character. Out: A = 0 to 63. X is changed, Y is kept.
character: {
    ldx #0                      // from the top of the tree
next:
    asl bits
    bne ready
    lda more: $ffff             // only the end mark was left: a new byte
    inc more
    bne !+
    inc more+1
!:  rol                         // carry is 1 here: the new end mark
    sta bits
ready:
    bcc !+
    inx                         // a 1: the second of the two
!:  lda tree,x
    tax
    bpl next                    // below $80: go on from there
    and #$3f                    // a character
    rts
}
```

## constraints
- At most 64 different characters. With more, the tree does not fit in the values below `$80`.
- For a short text with few different characters, 5 bits each are almost as small, and [bitstream.md](../tasks/bitstream.md) reads them. In the example Huffman saves 23 bytes more when the tree is counted.
- You can only read from the start. To begin in the middle, start each text at a whole byte and keep a table of the addresses.
- An LZ packer also finds words that come again. It is the better choice when everything may be unpacked at once: [packers.md](packers.md).
- The routine changes its own code, so it MUST be in RAM.

## verification
- Covers: every one of the 728 characters, the lowest and highest number of cycles, and all sizes, in VICE. Real hardware has not been run.
- The average was calculated from the packed data with a model that gives the same lowest and highest number.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the `INX` fails the test, as it should.

## links
- fields of a fixed width: [../tasks/bitstream.md](../tasks/bitstream.md)
- RLE and LZ: [compression.md](compression.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- method: D. A. Huffman, *A Method for the Construction of Minimum-Redundancy Codes*, Proceedings of the IRE, 1952. The code is this repository's own.
