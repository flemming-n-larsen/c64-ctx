---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Read fields of 1 to 8 bits from packed data, with one byte of state."
keywords: [bitstream, bit reader, getbit, variable length, end mark]
---

# Read packed bits
A small routine that reads fields of 1 to 8 bits, one after another, from packed data.

## facts
- Data packed in fields of a few bits is what most unpackers are built on. Small tables use it too.
- The byte `bits` holds the bits that are left, followed by a single 1 and zeros. When a shift leaves zero, only the 1 was left, and the routine gets the next byte. This way it needs no counter.
- You tell the routine how many bits to read in the same way, with a single 1 in A. That 1 is shifted out when the field is complete.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `getbits` | read 1 to 8 bits, highest first | A = `$80` for 1 bit, `$40` for 2 … `$01` for 8 | A | 24 | 12–132 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

Reading one bit that is ready takes the fewest cycles. Reading eight bits takes the most, when the routine has to get a new byte on the way.

## examples
The whole program: [../examples/tasks/bitstream.asm](../examples/tasks/bitstream.asm)

The most important lines:

```kickass excerpt
.const bits = $fb               // bits not used yet, then a 1, then zeros
// ...
// Set `getbits.next` to the data, and call this first
openbits: {
    lda #$80
    sta bits
    rts
}

// Read the next bits, highest first. In: A = a single 1 bit that says how many:
// $80 = 1, $40 = 2, $20 = 3, $10 = 4, $08 = 5, $04 = 6, $02 = 7, $01 = 8. Out: A. X and Y are kept.
getbits: {
!:  asl bits
    bne ready
    pha                         // only the 1 was left: get a new byte
    lda next: $ffff
    inc next
    bne !+
    inc next+1
!:  rol                         // carry is 1 here: it becomes the new end mark
    sta bits
    pla
ready:
    rol
    bcc !--
    rts
}
getbits_end:
```

## constraints
- Before you read the first field, you MUST set `getbits.next` to the address of the data and call `openbits`.
- The routine changes its own code, so it MUST be in RAM.
- `bits` MUST be in zero page for these cycle numbers.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The program reads 200 fields of random width and value, packed by Kick Assembler.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong start value fails the test, as it should.

## links
- jump on the value: [dispatch.md](dispatch.md)
- codes of different length: [../algorithms/huffman.md](../algorithms/huffman.md)
- packing: [../algorithms/compression.md](../algorithms/compression.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [Decoding bitstreams](https://codebase64.net/doku.php?id=base:decoding_bitstreams), by lft (Linus Åkesson) — CC BY-NC-SA 4.0. The code is this repository's own.
