---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Find out in 34 bytes if the SID is a 6581 or an 8580."
keywords: [SID detection, 6581, 8580, SID model, OSC3]
---

# Find out which SID it is
A short routine that tells whether the SID is a 6581 or an 8580. Use the answer to choose sounds and filter values that fit that model.

## facts
- When you switch TEST off, the oscillator of an 8580 starts one cycle later than that of a 6581. With the highest frequency, the first read of OSC3 gives 3 on a 6581 and 2 on an 8580.
- Use the answer to choose the filter values, which differ a lot (see [filter-sweep.md](filter-sweep.md)), or the sounds with mixed waveforms.
- The test makes no sound. GATE stays as it is after a reset, and voice 3 is only used for a few cycles.

## lookup
| first read of `$D41B` | bit 0 | SID |
|---:|---:|---|
| 3 | 1 | 6581 |
| 2 | 0 | 8580 |

## examples
The whole program: [../examples/sid/model-detect.asm](../examples/sid/model-detect.asm)

The most important lines:

```kickass excerpt
// Carry set: 6581. Carry clear: 8580. Uses voice 3, without a sound.
detect: {
    sei
!:  lda $d011                   // lines 256-311 have no bad lines
    bpl !-
    lda #$ff
    sta $d412                   // TEST: the oscillator stands at 0
    sta $d40e                   // highest frequency
    sta $d40f
    ldx #%00100000              // sawtooth
    stx $d412                   // it runs
    lda $d41b                   // 3 on a 6581. An 8580 is one cycle later: 2
    ldx #0
    stx $d412
    cli
    lsr
    rts
}
detect_end:
```

## constraints
- There MUST NOT be a bad line or an interrupt between the write to `$D412` and the read. The routine therefore waits for line 256, where there are no bad lines, and switches interrupts off.
- Sprites below line 256 take cycles too. Run the test before you switch sprites on.
- Do not run the test while music plays, because it uses voice 3.
- A computer with a copy of the SID can give another answer. That was not tested.

## verification
- Covers: the answer with both SID models in VICE. Real hardware has not been run.
- 257 tests in a row give the same answer. The picture shows `6581` or `8580`, and it is different for each model.
- `scripts/test-vice.ps1` runs the program. It takes the picture once with each model. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that reads the envelope instead fails the test, as it should.

## links
- differences you can see: [waveforms.md](waveforms.md)
- differences you can hear: [filter-sweep.md](filter-sweep.md)
- registers: [registers.md](registers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: codebase64.net, [Detecting SID Type — Safe Method](https://codebase64.net/doku.php?id=base:detecting_sid_type_-_safe_method), by SounDemon, after a tip from Dag Lem; put together by FTC — CC BY-NC-SA 4.0. `detect` is built on that routine
