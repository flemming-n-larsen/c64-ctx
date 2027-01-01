---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "The X ABC random number generator: 38 cycles, 28 bytes, 8 or 16 bits, tested code."
keywords: [RNG, PRNG, X-ABC, random numbers, fast random]
---

## facts
- X ABC returns a new pseudo-random byte in A. It takes 38 cycles and 28 bytes, not counting `RTS`.
- It has four bytes of state: `x`, `a`, `b` and `c`. They are stored inside the instructions, so the code must be in RAM.
- X and Y are not changed.
- For 16 bits, use `b` as the high byte and A as the low byte.
- The same start values always give the same numbers. Change the state from a timer or from the time until a key is pressed to get another sequence.

## pictures
![A full screen of random characters](../images/rng.png)

The first 1000 numbers, shown as characters.

## examples
```kickass
// Fill the screen with the first 1000 numbers from the generator.
BasicUpstart2(start)
//! run: cycles=8000000

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0                      // light blue text everywhere
    lda #14
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    lda #<$0400
    sta $fb
    lda #>$0400
    sta $fc
    ldy #0
fill:
    jsr rand8
    sta ($fb),y
    iny
    bne !+
    inc $fc
!:  lda $fc
    cmp #$07
    bne fill
    cpy #$e8
    bne fill
wait:
    lda #100
!:  cmp $d012
    bne !-
finished:                       //! pal: line=100 hits>=100
                                //! image: pal=309ee52d9e9b0395
                                //! picture: images/rng.png
    lda $d012
!:  cmp $d012
    beq !-
    jmp wait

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
- The test was seen to fail on a copy with another start value.

## links
- other generators: [../algorithms/rng.md](../algorithms/rng.md)
- fire effect: [fire.md](fire.md)

## sources
- algorithm by EternityForest, C64 version by Wil: [X ABC Random Number Generator (8/16-bit)](https://codebase64.net/doku.php?id=6502_6510_maths:x_abc_random_number_generator_8_16_bit) — CC BY-NC-SA 4.0
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
