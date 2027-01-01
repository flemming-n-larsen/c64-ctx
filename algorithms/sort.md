---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Sort bytes: insertion, Shell and counting sort compared, 298 to 816750 cycles."
keywords: [sort, insertion sort, shell sort, counting sort, sorted list]
---

# Sort bytes
Three ways to sort a list of bytes, with their time for short and long lists. Use the tables to pick the one that fits your list.

## facts
- Insertion sort is best for a list that is nearly in order, such as sprites sorted by Y in every frame, because nearly nothing has to move. With 16 random bytes it is nearly as fast as Shell sort.
- Shell sort is insertion sort that first moves bytes in long steps. It is much faster for long lists in bad order.
- Counting sort does not compare. It counts how often each value occurs, and then writes the list again. Its time hardly depends on the order. It needs 256 bytes more.
- Counting sort only gives you the values. To sort objects, sort a list of their numbers and compare the values they point to: see [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md).

## lookup
The cycles are without `JSR` and `RTS`, and without bad lines. A frame on PAL has 19656 cycles.

| routine | bytes | list | 16 bytes | 64 bytes | 255 bytes |
|---|---:|---|---:|---:|---:|
| `sort_insert` | 50 | in order | 298 | 1210 | 4839 |
|  |  | random | 2196 | 23724 | 398294 |
|  |  | backwards | 3433 | 52177 | 816750 |
| `sort_shell` | 85 | in order | 1393 | 7929 | 44585 |
|  |  | random | 1960 | 13902 | 85376 |
|  |  | backwards | 2038 | 12261 | 67940 |
| `sort_count` | 48 | in order | 6280 | 8200 | 15840 |
|  |  | random | 6277 | 8179 | 15549 |
|  |  | backwards | 6280 | 8200 | 15840 |

## examples
The whole program: [../examples/algorithms/sort.asm](../examples/algorithms/sort.asm)

The most important lines:

```kickass excerpt
.const count = $fb              // number of bytes, 1 to 255; 0 is 256
.const item = $fc
.const place = $fd
.const list = $2000             // the bytes; each table on its own page
.const bins = $2100             // only for sort_count
// ...
// Insertion sort: short lists, and lists that are nearly in order
sort_insert: {
    ldx #0
    beq next
insert:
    sta list,x
    ldx place
next:
    inx
    cpx count
    beq done
    lda list,x
    cmp list-1,x
    bcs next                    // is in order already
    sta item
    stx place
move:
    lda list-1,x
    sta list,x
    dex
    beq first
    lda item
    cmp list-1,x
    bcc move
    bcs insert
first:
    lda item
    jmp insert
done:
    rts
}
sort_insert_end:
```

## constraints
- `list` and `bins` MUST start on a page for these cycles. `list` MUST NOT be in page zero, because the routine also uses the address `list-1,x`.
- `sort_count` MUST have the table `bins`, 256 bytes. It fails if the list is 256 bytes long and all of them are the same, because a counter is one byte.
- The routines sort bytes without sign. For signed bytes, `EOR #$80` all of them before you sort and again after.
- The time of `sort_insert` grows with the square of the length: a backwards list that is 4 times as long takes 15 times as long.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The test sorts lists of 1 to 256 random bytes, in 52 lengths, and 27 lists where it also checks the cycles. A slow and simple sort gives the right answer to compare with.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy where the last pass has steps of 2 fails the test, as it should.

## links
- 16-bit numbers: [sort-words.md](sort-words.md)
- sprites sorted by Y: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)
- comparisons: [../math/compare.md](../math/compare.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
