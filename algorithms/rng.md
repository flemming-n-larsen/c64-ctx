---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Random numbers from shift registers: 5 to 30 cycles, their periods, and a fair range."
keywords: [random number, LFSR, xorshift, random seed, random range]
---

## facts
- These are not random: the same start value always gives the same row. That is useful for levels and star fields that must be the same each time.
- `lfsr8` is the smallest and fastest. It gives 255 values, each once, and then the same row again.
- `lfsr16` gives one new bit per call. Two numbers after one another are nearly the same, moved one bit. Call it 8 times for a new byte, or use only the carry.
- `xorshift` gives a new byte per call. In 65535 calls every byte comes 256 times, but 0 only 255 times.
- `lfsr32` is the same with 32 bits. Its row has 4,294,967,295 steps: called once per frame on PAL, it comes back after more than two years.
- Another generator with four bytes of state gives a whole byte per call: [../effects/rng.md](../effects/rng.md).
- `range` throws away numbers that are too large. `AND` alone gives only ranges of 2, 4, 8 and so on; the rest of a division is not fair.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `lfsr8` | the next of 255 values | A, not 0 | A | 6 | 5–6 |
| `lfsr16` | the next of 65535 steps | `seed`, not 0 | one bit in C | 13 | 13–20 |
| `lfsr32` | the next of 4,294,967,295 steps | `long`, not 0 | one bit in C | 17 | 23–30 |
| `xorshift` | a random byte | `seed`, not 0 | A | 20 | 30 |
| `range` | 0 to 5 | `seed`, not 0 | A | 10 | 48–489 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| range | mask | thrown away |
|---|---:|---:|
| 0–5 | 7 | 25 % |
| 0–9 | 15 | 38 % |
| 0–39 | 63 | 38 % |
| 0–199 | 255 | 22 % |

A different row in each game needs a start value that is different each time. Let the player press a key or the button, and read a running timer in that moment, such as `$DC04`:

```text
lda $dc04
ora #1          ; not 0
sta seed
```

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=58000000

.const seed = $fb               // 16 bits, must not be 0
.const long = $f7               // 32 bits, must not be 0

* = $0810
// A = the next of 255 values; A must not be 0
lfsr8: {
    asl
    bcc !+
    eor #$1d
!:  rts
}
lfsr8_end:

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

// One step of 4294967295. A new random bit is in C.
lfsr32: {
    lsr long+3
    ror long+2
    ror long+1
    ror long
    bcc !+
    lda long+3
    eor #$a3
    sta long+3
!:  rts
}
lfsr32_end:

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

// ---- test ----
.const n = $02
.const last = $04
.const low = $2000              // how often each byte came
.const high = $2100
.errorif lfsr8_end - lfsr8 != 6, "size"
.errorif lfsr16_end - lfsr16 != 13, "size"
.errorif lfsr32_end - lfsr32 != 17, "size"
.errorif xorshift_end - xorshift != 20, "size"
.errorif range_end - range != 10, "size"

start:
    TestInit()
    ldx #0                      // lfsr8 is back at 1 after 255 steps, and not before
    lda #1
!:  Timed(lfsr8)
    inx
    cmp #1
    bne !-
    cpx #255
    Equal()
    Cycles(5, 6)

    jsr begin
!:  Timed(lfsr16)
    jsr counted
    bne !-
    jsr period
    Cycles(13, 20)

    ldx #1                      // lfsr32: 65536 steps from 1
    stx long
    dex
    stx long+1
    stx long+2
    stx long+3
    ldy #0
!:  Timed(lfsr32)
    inx
    bne !-
    iny
    bne !-
    .for (var b = 0; b < 4; b++) {
        lda long + b
        cmp #mod(floor($d603a18a / pow(256, b)), 256)
        Equal()
    }
    Cycles(23, 30)

    jsr begin
!:  Timed(xorshift)
    tax
    jsr mark
    jsr counted
    bne !-
    jsr period
    Cycles(30, 30)
    lda #255                    // 0 came 255 times, all others 256 times
    cmp low
    Equal()
    lda high
    Equal()
    ldx #1
!:  lda low,x
    Equal()
    lda high,x
    cmp #1
    Equal()
    inx
    bne !-

    jsr begin                   // 65535 bytes, a quarter is thrown away
    lda #<49151
    sta last
    lda #>49151
    sta last+1
!:  Timed(range)
    cmp #RANGE
    Less()
    tax
    jsr mark
    lda last
    bne !+
    dec last+1
!:  dec last
    lda last
    ora last+1
    bne !--
    lda high                    // 0: 8191 times, 1 to 5: 8192 times
    cmp #>8191
    Equal()
    lda low
    cmp #<8191
    Equal()
    ldx #1
!:  lda high,x
    cmp #>8192
    Equal()
    lda low,x
    Equal()
    inx
    cpx #RANGE
    bne !-
    Cycles(48, 489)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

begin: {
    lda #0
    sta n
    sta n+1
    tax
!:  sta low,x
    sta high,x
    inx
    bne !-
    stx seed+1
    inx
    stx seed
    rts
}
counted:                        // Z = 1 when seed is 1 again
    inc n
    bne !+
    inc n+1
!:  lda seed
    eor #1
    ora seed+1
    rts
period:
    lda n
    and n+1
    cmp #$ff                    // 65535 steps
    Equal()
    rts
mark:
    inc low,x
    bne !+
    inc high,x
!:  rts

#import "measure.asm"
```

## constraints
- The start value MUST NOT be 0: then all four give only 0.
- A timer read right after the program starts is no good seed. The computer does the same things each time until a person does something.
- `range` has no fixed time. It MUST NOT be used where cycles are counted. There, take a row of ready numbers from a table.
- `RANGE` MUST NOT be more than `MASK` + 1.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The rows of `lfsr8`, `lfsr16` and `xorshift` were followed until they came back: after exactly 255 and 65535 steps.
- `lfsr32`: 65536 steps from 1 end at `$D603A18A`, as calculated on a PC. The length of its row was calculated there too: 2³² − 1 steps lead back to the start, and none of the shorter lengths that could divide it does.
- `xorshift`: how often each byte comes. `range`: 49151 calls gave 0 8191 times, and 1 to 5 8192 times each.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong number in the 16-bit shift register.

## links
- a list in random order: [shuffle.md](shuffle.md)
- longer row: [../effects/rng.md](../effects/rng.md)
- noise of the SID as random numbers: [../sid/waveforms.md](../sid/waveforms.md)
- CIA timers: [../io/cia1.md](../io/cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [16-bit xorshift random generator](https://codebase64.net/doku.php?id=base:16bit_xorshift_random_generator) — CC BY-NC-SA 4.0
- idea: codebase64.net, [Small fast 8-bit PRNG](https://codebase64.net/doku.php?id=base:small_fast_8-bit_prng) — CC BY-NC-SA 4.0
