---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Mix a list in random order: every number is there once, and all orders are equally likely."
keywords: [shuffle, random order, permutation, cards, unique random, dissolve]
---

# Mix a list in random order
A routine that shuffles a list, so that every number is still there once and all orders are equally likely.

## facts
- Use it for a pack of cards, levels in random order, or characters that appear one after the other until the screen is full.
- Start at the last place. Swap it with a random place that is not above it, then go one place down and do the same. This is the method of Fisher and Yates.
- One pass through the list is enough. The other way, taking random numbers and throwing away those that came before, gets slower and slower.
- The random place must be fair, so a number that is too large is thrown away and a new one is taken. The routine changes to a smaller mask as soon as that is enough, which keeps this rare.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `fill` | the numbers 0 to `COUNT` − 1 in order |  | `table` | 12 | 897 |
| `shuffle` | mix them | `table` | `table` | 51 | 7132–9509 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

The cycles are for 64 numbers.

## examples
The whole program: [../examples/algorithms/shuffle.asm](../examples/algorithms/shuffle.asm)

The most important lines:

```kickass excerpt
.const COUNT = 64               // 2 to 256 things
.const mask = $fd
.const limit = $fe
.const FIRST_MASK = pow(2, ceil(log(COUNT)/log(2))) - 1   // 63 for 33 to 64 things
// ...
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
```

## constraints
- **The random number generator must be good enough.** With a 16-bit one, the same orders came back after about 700 shuffles of 64 numbers, and some places came up to three times less often than they should. The generator here has 32 bits of state.
- `table` holds bytes. To shuffle other things, shuffle numbers and use them as an index.
- The same start values give the same orders. Change them once, with a timer, when the player presses a key: [rng.md](rng.md).
- You can shuffle again from the old order. `fill` is needed only once.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 2048 shuffles of 64 numbers were run. After each one, every number is there once. The test counts where number 5 ends up: each place gets it between 12 and 55 times, and the mean is 32.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that does not throw away large numbers fails the test, as it should.

## links
- the generator: [../effects/rng.md](../effects/rng.md)
- random numbers in a range: [rng.md](rng.md)
- a picture that appears in scattered dots: [../effects/blending.md](../effects/blending.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- method: Fisher and Yates.
- The code is this repository's own.
