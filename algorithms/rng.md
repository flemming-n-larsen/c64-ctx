---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Random numbers from shift registers: 5 to 30 cycles, their periods, and a fair range."
keywords: [random number, LFSR, xorshift, random seed, random range]
---

# Random numbers
Small routines that make numbers that look random, and one that gives a fair number in a range such as 0 to 5. The tables show what each costs and how long it runs before it repeats.

## facts
- These numbers are not really random: the same start value always gives the same sequence. That is useful for levels and star fields that must be the same each time.
- `lfsr8` is the smallest and fastest. It gives 255 values, each once, and then the same sequence again.
- `lfsr16` gives one new bit per call. Two numbers in a row are nearly the same, moved by one bit. Call it 8 times for a new byte, or use only the carry.
- `xorshift` gives a new byte per call. In 65535 calls every byte comes 256 times, except 0, which comes only 255 times.
- `lfsr32` works like `lfsr16`, but with 32 bits. Its sequence has 4,294,967,295 steps: called once per frame on PAL, it starts over after more than two years.
- Another generator with four bytes of state gives a whole byte per call: [../effects/rng.md](../effects/rng.md).
- `range` throws away numbers that are too large. `AND` alone gives only ranges of 2, 4, 8 and so on, and the remainder of a division is not fair.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `lfsr8` | the next of 255 values | A, not 0 | A | 6 | 5–6 |
| `lfsr16` | the next of 65535 steps | `seed`, not 0 | one bit in C | 13 | 13–20 |
| `lfsr32` | the next of 4,294,967,295 steps | `long`, not 0 | one bit in C | 17 | 23–30 |
| `xorshift` | a random byte | `seed`, not 0 | A | 20 | 30 |
| `range` | 0 to 5 | `seed`, not 0 | A | 10 | 48–489 |

The bytes include `RTS`. The cycles are without `JSR` and `RTS`, which take 12 together, and without bad lines.

| range | mask | thrown away |
|---|---:|---:|
| 0–5 | 7 | 25 % |
| 0–9 | 15 | 38 % |
| 0–39 | 63 | 38 % |
| 0–199 | 255 | 22 % |

To get a different sequence in each game, you need a start value that is different each time. Let the player press a key or the button, and read a running timer at that moment, such as `$DC04`:

```text
lda $dc04
ora #1          ; not 0
sta seed
```

## examples
The whole program: [../examples/algorithms/rng.asm](../examples/algorithms/rng.asm)

The most important lines:

```kickass excerpt
.const seed = $fb               // 16 bits, must not be 0
.const long = $f7               // 32 bits, must not be 0
// ...
// One step of 65535. A new random bit is in C.
lfsr16: {
    lsr seed+1
    ror seed
    bcc !+
    lda seed+1
    eor #$b4
    sta seed+1
!:  rts
}
lfsr16_end:
// ...
// A = a random byte. The 16 bits in seed go through 65535 values.
xorshift: {
    lda seed+1
    lsr
    lda seed
    ror
    eor seed+1
    sta seed+1
    ror
    eor seed
    sta seed
    eor seed+1
    sta seed+1
    rts
}
xorshift_end:

// A = 0 to 5, all equally often
.const RANGE = 6
.const MASK = 7                 // the nearest 1, 3, 7, 15 ... that is not below RANGE-1
range: {
    jsr xorshift
    and #MASK
    cmp #RANGE
    bcs range
    rts
}
range_end:
```

## constraints
- The start value MUST NOT be 0. With 0, all four generators give only 0.
- Do not use a timer that is read right after the program starts. The computer does the same things each time until a person does something.
- The time of `range` varies, so it MUST NOT be used where cycles are counted. There, read ready-made numbers from a table.
- `RANGE` MUST NOT be more than `MASK` + 1.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The sequences of `lfsr8`, `lfsr16` and `xorshift` were followed until they came back: after exactly 255 and 65535 steps.
- `lfsr32`: 65536 steps from 1 end at `$D603A18A`, as calculated on a PC. The length of its sequence was calculated there too: 2³² − 1 steps lead back to the start, and none of the shorter lengths that could divide it does.
- `xorshift`: the test counts how often each byte comes. `range`: in 49151 calls, 0 came 8191 times, and 1 to 5 came 8192 times each.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong number in the 16-bit shift register fails the test, as it should.

## links
- a list in random order: [shuffle.md](shuffle.md)
- a longer sequence: [../effects/rng.md](../effects/rng.md)
- noise of the SID as random numbers: [../sid/waveforms.md](../sid/waveforms.md)
- CIA timers: [../io/cia1.md](../io/cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- routine `xorshift`: codebase64.net, [16-bit xorshift random generator](https://codebase64.net/doku.php?id=base:16bit_xorshift_random_generator), by Veikko Sariola, after George Marsaglia and John Metcalf — CC BY-NC-SA 4.0
- idea: codebase64.net, [Small fast 8-bit PRNG](https://codebase64.net/doku.php?id=base:small_fast_8-bit_prng), by White Flame — CC BY-NC-SA 4.0
