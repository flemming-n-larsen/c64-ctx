---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Read fields of 1 to 8 bits from packed data, with one byte of state."
keywords: [bitstream, bit reader, getbit, variable length, end mark]
---

## facts
- Data packed in fields of a few bits is the base of most unpackers, and of small tables.
- `bits` holds the bits that are left, followed by a single 1 and zeros. When a shift leaves zero, only the 1 was left, and the next byte is fetched. So no counter is needed.
- The number of bits is given the same way: the 1 in A is shifted out when the field is complete.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `getbits` | read 1 to 8 bits, highest first | A = `$80` for 1 bit, `$40` for 2 … `$01` for 8 | A | 24 | 12–132 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The fewest cycles are for one bit that is ready; the most for eight bits with a new byte on the way.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const bits = $fb               // bits not used yet, then a 1, then zeros

* = $0810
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

// ---- test: 200 fields of 1 to 8 random bits, packed by the assembler ----
.errorif getbits_end - getbits != 24, "size"
.var stream = ""
.var random = 12345
.const COUNT = 200
.const widths = List()
.const values = List()
.for (var i = 0; i < COUNT; i++) {
    .eval random = mod(random * 1103 + 12345, 65536)
    .var width = 1 + mod(floor(random / 256), 8)
    .eval random = mod(random * 1103 + 12345, 65536)
    .var value = mod(floor(random / 256), pow(2, width))
    .eval widths.add(width)
    .eval values.add(value)
    .for (var b = width - 1; b >= 0; b--) .eval stream = stream + mod(floor(value / pow(2, b)), 2)
}
.while (mod(stream.size(), 8) != 0) .eval stream = stream + "0"

* = $0fe0
data:   .fill stream.size() / 8, stream.substring(i * 8, i * 8 + 8).asNumber(2)
masks:  .fill COUNT, pow(2, 8 - widths.get(i))
wanted: .fill COUNT, values.get(i)

start:
    TestInit()
    lda #<data
    sta getbits.next
    lda #>data
    sta getbits.next+1
    jsr openbits
    ldy #0
!:  lda masks,y
    Timed(getbits)
    cmp wanted,y
    Equal()
    iny
    cpy #COUNT
    bne !-
    Cycles(12, 132)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- `getbits.next` MUST be set to the data, and `openbits` called, before the first field.
- The routine changes its own code, so it MUST be in RAM.
- `bits` MUST be in zero page for these cycle numbers.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 200 fields of random width and value, packed by Kick Assembler.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong start value.

## links
- jump on the value: [dispatch.md](dispatch.md)
- packing: [../algorithms/compression.md](../algorithms/compression.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Decoding bitstreams](https://codebase64.net/doku.php?id=base:decoding_bitstreams) — CC BY-NC-SA 4.0. The code is this repository's own.
