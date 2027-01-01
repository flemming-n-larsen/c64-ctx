---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Mix a list in random order: every number is there once, and all orders are equally likely."
keywords: [shuffle, random order, permutation, cards, unique random, dissolve]
---

## facts
- Use it for a pack of cards, levels in random order, or characters that appear one after the other until the screen is full.
- From the last place down: change it with a random place that is not above it. Then go one down. This is the method of Fisher and Yates.
- It is done after one round. Taking random numbers and throwing away those that came before gets slower and slower.
- The random place must be fair: a number that is too large is thrown away, and a new one taken. A smaller mask, when it is enough, keeps this rare.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `fill` | the numbers 0 to `COUNT` − 1 in order |  | `table` | 12 | 897 |
| `shuffle` | mix them | `table` | `table` | 51 | 7132–9509 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The cycles are for 64 numbers.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=32000000

.const COUNT = 64               // 2 to 256 things
.const mask = $fd
.const limit = $fe
.const FIRST_MASK = pow(2, ceil(log(COUNT)/log(2))) - 1   // 63 for 33 to 64 things

* = $0810
// Put the numbers 0 to COUNT-1 in table, in order
fill: {
    ldx #0
!:  txa
    sta table,x
    inx
    cpx #<COUNT
    bne !-
    rts
}
fill_end:

// Mix the table: each number is still there once
shuffle: {
    lda #FIRST_MASK
    sta mask
    ldx #COUNT - 1              // from the last place down
next:
    stx limit
again:
    jsr random                // a place from 0 to X, all equally often
    and mask
    cmp limit
    beq !+
    bcs again
!:  tay
    lda table,x                 // change the two
    pha
    lda table,y
    sta table,x
    pla
    sta table,y
    lda mask                    // a smaller mask when it is enough
    lsr
    dex
    beq done
    stx limit
    cmp limit
    bcc next
    sta mask
    bcs next
done:
    rts
}
shuffle_end:

// ---- random byte, from ../effects/rng.md: four bytes of state. X is kept ----
random: {
    inc x1
    clc
    lda x1: #$00
    eor c1: #$c2
    eor a1: #$11
    sta a1
    adc b1: #$37
    sta b1
    lsr
    eor a1
    adc c1
    sta c1
    rts
}

// ---- test: 2048 times. All numbers are there once, and number 5 comes equally often in all places ----
.errorif fill_end - fill != 12, "size"
.errorif shuffle_end - shuffle != 51, "size"
start:
    TestInit()
    Timed(fill)
    Cycles(897, 897)
    lda #0
    sta rounds
    lda #8
    sta rounds+1
all:
    jsr fill
    Timed(shuffle)
    ldx #COUNT - 1
    lda #0
!:  sta seen,x
    dex
    bpl !-
    ldx #COUNT - 1
!:  lda table,x
    cmp #COUNT
    Less()
    stx limit
    cmp #5
    bne other
    inc places,x
other:
    tax
    lda seen,x
    Equal()
    inc seen,x
    ldx limit
    dex
    bpl !-
    dec rounds
    bne all
    dec rounds+1
    bne all
    Cycles(7132, 9509)
    ldx #COUNT - 1              // 32 is the mean
!:  lda places,x
    sec
    sbc #12
    cmp #44
    Less()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
rounds: .word 0
table:  .fill 256, 0
seen:   .fill COUNT, 0
places: .fill COUNT, 0
#import "measure.asm"
```

## constraints
- **The generator must be good enough.** With one of 16 bits, the same orders came back after about 700 shuffles of 64 numbers, and some places came up to three times less often than they should. This one has 32 bits of state.
- `table` holds bytes. For other things, mix numbers and use them as an index.
- The same start values give the same orders. Change them once with a timer, when the player presses a key: [rng.md](rng.md).
- A pack that is mixed again can start from the old order. `fill` is needed only once.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 2048 shuffles of 64 numbers: after each one, every number is there once. Number 5 is counted in each place, and comes between 12 and 55 times. 32 is the mean.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that does not throw away large numbers.

## links
- the generator: [../effects/rng.md](../effects/rng.md)
- random numbers in a range: [rng.md](rng.md)
- a picture that appears in scattered dots: [../effects/blending.md](../effects/blending.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- method: Fisher and Yates.
- The code is this repository's own.
