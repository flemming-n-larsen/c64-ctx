---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Put a score in the right place in a high score table and move the rest down."
keywords: [high score, score table, insert, ranking]
---

## facts
- A table is sorted already, so the new score is compared from the last place and up, until an old one is not lower.
- BCD scores compare like other numbers: `CMP` the low byte, `SBC` the next ones, and carry clear means lower. Decimal mode is not needed.
- An equal score goes after the old one. The first player to reach it keeps the place.
- X tells the place, so names in the same order can be moved in the same way.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `insert` | put a score in a table of 5 | `score`, three bytes | X = place 0 to 4, or 5 = not good enough | 79 | 39–350 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

## examples
The whole program: [../examples/game/hiscore.asm](../examples/game/hiscore.asm)

The most important lines:

```kickass excerpt
.const PLACES = 5
// ...
// Put score in the table if it is good enough. Out: X = its place, 0 is the best.
// X = PLACES: not good enough. A score that is equal to an old one comes after it.
insert: {
    ldx #PLACES
!:  dex                         // from the last place and up: is the score higher?
    bmi found
    lda low,x                   // carry clear = the old score is lower
    cmp score
    lda middle,x
    sbc score+1
    lda high,x
    sbc score+2
    bcc !-
found:
    inx                         // the place after the first one that is not lower
    cpx #PLACES
    beq done
    ldy #PLACES - 1
    stx place
move:                           // make room: the rest go one down
    cpy place: #0
    beq put
    lda low - 1,y
    sta low,y
    lda middle - 1,y
    sta middle,y
    lda high - 1,y
    sta high,y
    dey
    bpl move
put:
    lda score
    sta low,x
    lda score+1
    sta middle,x
    lda score+2
    sta high,x
done:
    rts
}
insert_end:
```

## constraints
- Decimal mode MUST be off.
- The table is gone when the power is. To keep it, save it as a file; see [../tasks/load-save-file.md](../tasks/load-save-file.md).

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 40 scores in a row, among them 0 and two equal ones. After each, the place and the whole table are compared with a list that the assembler sorted.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with the comparison turned round.

## links
- names, and the table on disk: [hiscore-names.md](hiscore-names.md)
- keeping the score: [scoring.md](scoring.md)
- 16-bit comparison: [../math/compare.md](../math/compare.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
