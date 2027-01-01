---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Sort 16-bit numbers with Shell sort: 97 bytes, 4142 cycles for 16, 158634 for 255."
keywords: [sort, 16-bit sort, shell sort, sorted words, sort keys]
---

# Sort 16-bit numbers
A short routine that sorts up to 256 numbers of 16 bits, with its time for lists of 16, 64 and 255 numbers. It can also sort objects by such a number.

## facts
- The list is kept in two tables: one page with the low bytes, and one with the high bytes. One index in X then reaches both bytes of a number, and you do not have to double it.
- Shell sort is insertion sort that first moves numbers in long steps. It needs no stack and no more memory.
- Two numbers are compared from the low byte up: `CMP` for the low byte, then `SBC` for the high byte. Carry clear means lower.
- To sort objects, keep their numbers in a third table. Move them in the same two places where the routine moves `low` and `high`.

## lookup
The cycles are without `JSR` and `RTS`, and without bad lines. A frame on PAL has 19656 cycles.

| numbers | in order | random | backwards |
|---:|---:|---:|---:|
| 16 | 2566 | 4142 | 3548 |
| 64 | 16390 | 26634 | 23094 |
| 255 | 94006 | 158634 | 130006 |

`sort_words` takes 97 bytes, with `RTS` and the table of 6 step lengths (gaps).

## examples
The whole program: [../examples/algorithms/sort-words.asm](../examples/algorithms/sort-words.asm)

The most important lines:

```kickass excerpt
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
// ...
```

## constraints
- `low` and `high` MUST each start on a page for these cycles.
- `count` is 1 to 255, and 0 means 256.
- The numbers have no sign. For numbers with a sign, `EOR #$80` all the high bytes before you sort and again after.
- 64 numbers that are not in order take more than one frame. In a game, sort 16, or spread the work over several frames.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Eleven lists were sorted: in order, random and backwards with 16, 64 and 255 numbers, and random ones with 1 and 256. Each is compared with the list the assembler sorted.
- Times over 65535 cycles are measured with two timers that work together as one long counter.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that compares the high bytes without the low bytes fails the test, as it should.

## links
- bytes, and other ways to sort: [sort.md](sort.md)
- comparing 16-bit numbers: [../math/compare.md](../math/compare.md)
- sprites sorted by Y: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
