---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Sort 16-bit numbers with Shell sort: 97 bytes, 4142 cycles for 16, 158634 for 255."
keywords: [sort, 16-bit sort, shell sort, sorted words, sort keys]
---

## facts
- The list stands in two tables: one page with the low bytes, and one with the high bytes. So X reaches both bytes of a number without doubling.
- Shell sort is insertion sort with long steps first. It needs no stack and no more memory.
- The numbers are compared from the low byte up: `CMP` for the low byte, `SBC` for the high byte, and carry clear means lower.
- To sort objects, move their number in a third table in the same two places where `low` and `high` are moved.

## lookup
Cycles without `JSR` and `RTS`, no bad lines. A frame on PAL has 19656.

| numbers | in order | random | backwards |
|---:|---:|---:|---:|
| 16 | 2566 | 4142 | 3548 |
| 64 | 16390 | 26634 | 23094 |
| 255 | 94006 | 158634 | 130006 |

`sort_words` takes 97 bytes with `RTS` and the table of 6 gaps.

## examples
The whole program: [../examples/algorithms/sort-words.asm](../examples/algorithms/sort-words.asm)

The most important lines:

```kickass excerpt
.const count = $f9              // number of words, 1 to 255; 0 is 256
.const gap = $fa
.const pass = $fb
.const place = $fc
.const item = $fd               // two bytes
.const low = $8000              // low bytes and high bytes, each on its own page
.const high = $8100
// ...
// Shell sort of 16-bit numbers without sign
sort_words: {
    lda #gaps_end - gaps - 1
    sta pass
nextpass:
    ldx pass
    lda gaps,x
    sta gap
    tax
    lda count                   // skip gaps that are longer than the list
    beq next
    cmp gap
    bcc skip
    beq skip
next:                           // X = the next number to put in place
    stx place
    lda low,x
    sta item
    lda high,x
    sta item+1
move:
    txa
    sec
    sbc gap
    bcc insert                  // nothing is before this one
    tay
    lda item
    cmp low,y
    lda item+1
    sbc high,y
    bcs insert                  // the one before is not higher
    lda low,y                   // move it up
    sta low,x
    lda high,y
    sta high,x
    tya
    tax
    bcc move                    // always
insert:
    lda item
    sta low,x
    lda item+1
    sta high,x
    ldx place
    inx
    cpx count
    bne next
skip:
    dec pass
    bpl nextpass
    rts
gaps: .byte 1, 4, 10, 23, 57, 132
gaps_end:
}
sort_words_end:
```

## constraints
- `low` and `high` MUST each start on a page for these cycles.
- `count` is 1 to 255, and 0 means 256.
- The numbers have no sign. For numbers with a sign, `EOR #$80` all the high bytes before and after.
- 64 numbers take more than one frame. In a game, sort 16, or spread the work over several frames.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Eleven lists: in order, random and backwards with 16, 64 and 255 numbers, and random ones with 1 and 256. Each is compared with the list the assembler sorted.
- Times over 65535 cycles are measured with two timers after one another.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that compares the high bytes without the low bytes.

## links
- bytes, and other ways to sort: [sort.md](sort.md)
- comparing 16-bit numbers: [../math/compare.md](../math/compare.md)
- sprites sorted by Y: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
