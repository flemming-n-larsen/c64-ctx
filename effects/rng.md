---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "The X ABC random number generator: 38 cycles, 28 bytes, 8 or 16 bits, tested code."
keywords: [RNG, PRNG, X-ABC, random numbers, fast random]
---

# X ABC: a fast random number generator
A short routine that gives a new random-looking byte each time you call it, or 16 bits if you need more. It takes 38 cycles.

## facts
- X ABC returns a new pseudo-random byte in A: the numbers look random, but they are calculated. It takes 38 cycles and 28 bytes, not counting `RTS`.
- It remembers four bytes between calls: `x`, `a`, `b` and `c`. They are stored inside the instructions, so the code must be in RAM.
- X and Y are not changed.
- For 16 bits, use `b` as the high byte and A as the low byte.
- The same start values always give the same numbers. To get another sequence, change the four bytes, for example with a timer or with the time until a key is pressed.

## pictures
![A full screen of random characters](../images/rng.png)

The picture shows the first 1000 numbers as characters.

## examples
The whole program: [../examples/effects/rng.asm](../examples/effects/rng.asm)

The most important lines:

```kickass excerpt
// A = random byte. b1 = high byte if 16 bits are needed. X and Y are kept.
rand8:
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
```

## verification
- Covers: VICE. Real hardware has not been run. The numbers do not depend on PAL or NTSC.
- `scripts/test-vice.ps1` assembles and runs the example, and compares the picture of the first 1000 numbers. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The routine was compared with a separate model of the algorithm: 1792 calls, 0 differences in A and in `b`.
- The 38 cycles were measured with a CIA timer, as the difference from calling an empty subroutine.
- A copy with another start value fails the test, as it should.

## links
- other generators: [../algorithms/rng.md](../algorithms/rng.md)
- fire effect: [fire.md](fire.md)

## sources
- algorithm by EternityForest, C64 version by Wil: [X ABC Random Number Generator (8/16-bit)](https://codebase64.net/doku.php?id=6502_6510_maths:x_abc_random_number_generator_8_16_bit) — CC BY-NC-SA 4.0. The routine `rand8` is Wil's, in Kick Assembler.
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
