---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "The filter: set the cutoff, move it, and what the numbers mean on each SID model."
keywords: [filter, cutoff, resonance, low-pass, band-pass, high-pass, sweep]
---

## facts
- There is one filter for all voices. `$D417` says which voices go through it, `$D418` which kind it is.
- Low-pass keeps what is below the cutoff, high-pass what is above, band-pass what is near it. Low-pass + high-pass takes out what is near it.
- The cutoff has 11 bits. The lowest three are in `$D415`, the other eight in `$D416`. For a fast sweep `$D416` alone is enough: 256 steps.
- **The same cutoff is not the same frequency on the two SIDs.** On the 8580 it goes up evenly, about 9.4 Hz for each step. On the 6581 it hardly moves below 128, and is steep in the middle.
- **Cutoff 0 with low-pass is nearly silent on an 8580, but not on a 6581.**
- Use two tables of cutoff values and choose with [model-detect.md](model-detect.md).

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=10000000 sid=6581,8580

.const cutoff = $fb             // 0 to 2047, 16 bits
.const speed = $fd              // added in every frame, 16 bits, with sign
.const LOWEST = 200
.const HIGHEST = 1400

* = $0810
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
down:
    lda cutoff
    cmp #<LOWEST
    lda cutoff+1
    sbc #>LOWEST
    bcs done
turn:
    sec                         // speed = -speed
    lda #0
    sbc speed
    sta speed
    lda #0
    sbc speed+1
    sta speed+1
done:
    rts
}
sweep_end:

// ---- test ----
.const n = $02
.const before = $04
.errorif set_cutoff_end - set_cutoff != 29, "size"
.errorif sweep_end - sweep != 52, "size"
start:
    TestInit()
    lda #<$c000                 // into memory instead of the SID
    sta set_cutoff.low
    lda #>$c000
    sta set_cutoff.low+1
    lda #<$c001
    sta set_cutoff.high
    lda #>$c001
    sta set_cutoff.high+1
    lda #0
    sta cutoff
    sta cutoff+1
all:                            // 8 * high + low must be the cutoff, for all 2048
    Timed(set_cutoff)
    lda #0
    sta n+1
    lda $c001
    asl
    rol n+1
    asl
    rol n+1
    asl
    rol n+1
    sta n
    lda $c000
    and #7
    ora n
    cmp cutoff
    Equal()
    lda n+1
    cmp cutoff+1
    Equal()
    inc cutoff
    bne all
    inc cutoff+1
    lda cutoff+1
    cmp #8
    bne all
    Cycles(45, 45)

    lda #<$d415
    sta set_cutoff.low
    lda #>$d415
    sta set_cutoff.low+1
    lda #<$d416
    sta set_cutoff.high
    lda #>$d416
    sta set_cutoff.high+1
    jsr filter_on
    lda #<LOWEST
    sta cutoff
    lda #>LOWEST
    sta cutoff+1
    lda #24
    sta speed
    lda #0
    sta speed+1
    lda #$20                    // a deep sawtooth
    sta $d404
    lda #5
    sta $d401
    lda #$f0
    sta $d406
    lda #$21
    sta $d404
    lda #150
    sta n
frames:
    jsr test_line
    Timed(sweep)
    jsr set_cutoff
    lda cutoff                  // 176 to 1424 at most
    sec
    sbc #<LOWEST-24
    tax
    lda cutoff+1
    sbc #>LOWEST-24
    tay
    cpx #<HIGHEST-LOWEST+49
    tya
    sbc #>HIGHEST-LOWEST+49
    Less()
    dec n
    bne frames
    Cycles(37, 56)
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3

#import "measure.asm"
```

## constraints
- The frequencies are those of the SID that VICE simulates. A real SID can be different. So a tune SHOULD NOT depend on an exact cutoff.
- A write to `$D418` MUST hold both the filter bits and the volume.
- Several voices MAY go through the filter, but all of them get the same cutoff.
- A voice that does not go through the filter is not changed by it.

## verification
- Covers: the two routines, their cycles and sizes, in VICE. Real hardware has not been run.
- `set_cutoff`: all 2048 values. `sweep`: 150 frames; it goes past its limits by less than one step.
- The frequencies and the resonance were measured once, outside this test: VICE wrote the sound to a file, one value per cycle, and the strength of the overtones was compared with and without the filter.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that loses one bit of the cutoff.

## links
- registers: [registers.md](registers.md)
- which SID is it: [model-detect.md](model-detect.md)
- a tune: [../music/player.md](../music/player.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
