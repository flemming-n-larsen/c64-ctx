---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "The filter: set the cutoff, move it, and what the numbers mean on each SID model."
keywords: [filter, cutoff, resonance, low-pass, band-pass, high-pass, sweep]
---

# The filter
The SID can take away the high, low or middle part of a sound. This page shows how to choose which part and how to move the limit, called the cutoff. A table gives the cutoff in Hz on both SID models.

## facts
- All voices share one filter. `$D417` says which voices go through it, and `$D418` says what kind it is.
- Low-pass keeps what is below the cutoff, high-pass keeps what is above it, and band-pass keeps what is near it. Low-pass and high-pass together take out what is near it.
- The cutoff has 11 bits. The lowest three are in `$D415`, and the other eight in `$D416`. For a fast sweep, `$D416` alone is enough: 256 steps.
- **The same cutoff value does not give the same frequency on the two SIDs.** On the 8580 the frequency goes up evenly, about 9.4 Hz for each step. On the 6581 it hardly moves below 128, and is steep in the middle.
- **Cutoff 0 with low-pass is nearly silent on an 8580, but not on a 6581.**
- Use two tables of cutoff values, and choose between them with [model-detect.md](model-detect.md).

## lookup
| cutoff | `$D416` | 6581, low-pass ends at | 8580, low-pass ends at |
|---:|---:|---:|---:|
| 0 | `$00` | 360 Hz | nearly silent |
| 128 | `$10` | 420 Hz | 1200 Hz |
| 256 | `$20` | 840 Hz | 2350 Hz |
| 384 | `$30` | 1600 Hz | 3500 Hz |
| 512 | `$40` | 2400 Hz | 4700 Hz |
| 768 | `$60` | 5350 Hz | 7200 Hz |
| 1024 | `$80` | 8200 Hz | 9700 Hz |
| 1280 | `$A0` | 11700 Hz | 11500 Hz |
| 1536 | `$C0` | 15200 Hz | 14300 Hz |

"Ends at" is where the sound is 3 dB weaker than far below the cutoff, without resonance. It was measured with a sawtooth of 60 Hz, in steps of 60 Hz.

| | 6581 | 8580 |
|---|---|---|
| low-pass, far below the cutoff | 3 dB weaker than without the filter | as without the filter |
| resonance 15, at the peak | 6 to 9 dB stronger than without the filter | 9 to 12 dB stronger |

| routine | bytes | cycles |
|---|---:|---:|
| `set_cutoff`: 11 bits to the two registers | 29 | 45 |
| `sweep`: one step, turns at both ends | 52 | 37–56 |

## examples
The whole program: [../examples/sid/filter-sweep.asm](../examples/sid/filter-sweep.asm)

The most important lines:

```kickass excerpt
filter_on: {                    // voice 1 through the low-pass filter, some resonance
    lda #%10000001
    sta $d417
    lda #%00011111
    sta $d418
    rts
}
// Write the cutoff: bits 0-2 in $D415, bits 3-10 in $D416
set_cutoff: {
    lda cutoff
    sta low: $d415              // bits 3 to 7 are not used by the chip
    lda cutoff+1
    sta tmp
    lda cutoff
    lsr tmp
    ror
    lsr tmp
    ror
    lsr tmp
    ror
    sta high: $d416
    rts
tmp: .byte 0
}
set_cutoff_end:
// One step up or down, between LOWEST and HIGHEST
sweep: {
    clc
    lda cutoff
    adc speed
    sta cutoff
    lda cutoff+1
    adc speed+1
    sta cutoff+1
    bit speed+1
    bmi down
    lda cutoff
    cmp #<HIGHEST
    lda cutoff+1
    sbc #>HIGHEST
    bcs turn
    rts
// ...
```

## constraints
- The frequencies are those of the SID that VICE simulates. A real SID can be different, so a tune SHOULD NOT depend on an exact cutoff.
- A write to `$D418` MUST hold both the filter bits and the volume.
- Several voices MAY go through the filter, but all of them get the same cutoff.
- The filter does not change a voice that does not go through it.

## verification
- Covers: the two routines, their cycles and sizes, in VICE. Real hardware has not been run.
- `set_cutoff` was run with all 2048 values. `sweep` was run for 150 frames; it goes past its limits by less than one step.
- The frequencies and the resonance were measured once, outside this test. VICE wrote the sound to a file, one value per cycle, and the strength of the overtones was compared with and without the filter.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that loses one bit of the cutoff fails the test, as it should.

## links
- registers: [registers.md](registers.md)
- find out which SID it is: [model-detect.md](model-detect.md)
- a tune: [../music/player.md](../music/player.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
