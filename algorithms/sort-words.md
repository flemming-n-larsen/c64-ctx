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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const count = $f9              // number of words, 1 to 255; 0 is 256
.const gap = $fa
.const pass = $fb
.const place = $fc
.const item = $fd               // two bytes
.const low = $8000              // low bytes and high bytes, each on its own page
.const high = $8100

* = $0810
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

// ---- test: three kinds of lists with three lengths, compared with the assembler's own sort ----
.errorif sort_words_end - sort_words != 97, "size"
.macro Try(numbers, cycles) {
    .const sorted = List().addAll(numbers).sort()
    .const long = cycles > 65000
    jmp go
.align $100
a:  .fill numbers.size(), <numbers.get(i)
.align $100
b:  .fill numbers.size(), >numbers.get(i)
.align $100
c:  .fill numbers.size(), <sorted.get(i)
.align $100
d:  .fill numbers.size(), >sorted.get(i)
go: ldx #0
!:  lda a,x
    sta low,x
    lda b,x
    sta high,x
    inx
    bne !-
    lda #<numbers.size()
    sta count
    .if (long) {                // more than 65535 cycles: two timers
        ldx #$ff
        stx $dd04
        stx $dd05
        stx $dd06
        stx $dd07
        lda #%01010001          // timer B counts how often timer A runs out
        sta $dd0f
        lda #%00010001
        sta $dd0e
        jsr sort_words
        lda #0
        sta $dd0e
        lda $dd04
        sta left
        lda $dd05
        sta left+1
        lda $dd06
        sta left+2
    } else {
        Timed(sort_words)
    }
    ldx #0
!:  lda c,x
    cmp low,x
    Equal()
    lda d,x
    cmp high,x
    Equal()
    inx
    cpx #<numbers.size()
    bne !-
    .if (long) {
        .for (var b = 0; b < 3; b++) {
            lda left + b
            cmp #mod(floor(($ffffff - cycles - OVER) / pow(256, b)), 256)
            Equal()
        }
    } else {
        Cycles(cycles, cycles)
    }
}
.const OVER = 17                // measured with a routine of known length
left: .byte 0, 0, 0
.function up(n) {
    .var l = List()
    .for (var i = 0; i < n; i++) .eval l.add(i * 250 + 7)
    .return l
}
.function down(n) {
    .return up(n).reverse()
}
.function random(n) {
    .var l = List()
    .var r = 4711
    .for (var i = 0; i < n; i++) {
        .eval r = mod(r * 69069 + 12345, 4294967296)
        .eval l.add(floor(r / 65536))
    }
    .return l
}
start:
    TestInit()
    Try(up(16), 2566)
    Try(random(16), 4142)
    Try(down(16), 3548)
    Try(up(64), 16390)
    Try(random(64), 26634)
    Try(down(64), 23094)
    Try(up(255), 94006)
    Try(random(255), 158634)
    Try(down(255), 130006)
    Try(random(1), 192)
    Try(random(256), 158648)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
