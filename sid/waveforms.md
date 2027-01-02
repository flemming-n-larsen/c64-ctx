---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "What each waveform looks like, on both SID models, and what mixing them does."
keywords: [waveforms, triangle, sawtooth, pulse, noise, ring modulation, sync]
---

# SID waveforms
What the four waveforms of the SID look like, alone, mixed, and when one voice changes another. The pictures show both SID models, so you can see where they differ.

## facts
- OSC3 at `$D41B` shows the waveform of voice 3. The pictures are drawn by the example program, from the values it reads there.
- With one waveform at a time, the old and the new SID are the same. When waveforms are mixed they differ a lot: three of the four mixtures here are silent on the 6581.
- **The pulse is low first and then high.** The output is 0 until the oscillator reaches the pulse width. A width of 12 % therefore gives 12 % low and 88 % high. It sounds the same as 88 %.
- With pulse width 0 the output is always high, so there is no sound. With width 4095 it is high for one step of 4096.
- Ring modulation turns the triangle upside down while the oscillator of the voice before is in the first half of its wave. It works with the triangle. [registers.md](registers.md) says which voice is "the voice before".
- Sync starts the oscillator again when the voice before reaches the middle of its wave. It works with all waveforms.

![SID 6581: twelve waveforms; three of the mixtures are flat lines](../images/sid-waves-6581.png)

A 6581.

![SID 8580: the same twelve waveforms; all mixtures have a shape](../images/sid-waves-8580.png)

An 8580.

## lookup
| waveform | control | OSC3 during one wave |
|---|---:|---|
| triangle | `$10` | 0 up to 255, and down to 0 |
| sawtooth | `$20` | 0 up to 255 |
| pulse | `$40` | 0, then 255 from the pulse width on |
| noise | `$80` | random values |
| ring modulation | `$14` | triangle, turned over by the voice before |
| sync, with a sawtooth | `$22` | sawtooth that starts again too early |
| silent on the 6581 here | `$30`, `$60`, `$70` | nearly nothing on a 6581, a short top on an 8580 |
| triangle + pulse | `$50` | short tops on both |

## examples
`sample` reads 96 values, one every 16 cycles. The rest draws them.

The whole program: [../examples/sid/waveforms.asm](../examples/sid/waveforms.asm)

The most important lines:

```kickass excerpt
.const bitmap = $2000
.const samples = $5000          // one byte per dot
.const dot = $fb
.const box = $02
.const low = $03
.const high = $04
.const last = $05
.const text_from = $06
.const text_to = $08
// ...
// 96 samples of voice 3, one every 16 cycles. Voice 2 modulates voice 3.
sample: {
    ldy box
    lda freq2_high,y
    sta $d408
    lda freq3_low,y
    sta $d40e
    lda freq3_high,y
    sta $d40f
    lda #0
    sta $d410
    lda width,y
    sta $d411
    lda #%00001000              // TEST: both oscillators stand at 0
    sta $d40b
    sta $d412
    ldx #0
    lda control,y
    ldy #0
    sty $d40b                   // both run
    sta $d412
!:  lda $d41b
    sta samples,x
    inx
    cpx #96
    bne !-
    lda #0                      // voice 3 stops: the noise goes on from here the next time
    sta $d40e
    sta $d40f
    rts
}
```

## constraints
- A tune that uses mixed waveforms sounds different on the other SID. Test it with both: `-sidenginemodel 256` and `257` in VICE.
- Ring modulation and sync need a frequency in the voice before. That voice MAY be silent.
- Noise MUST NOT be mixed with another waveform. It can fall silent for good: see [noise.md](noise.md).
- `$D41B` only shows voice 3. The other two voices cannot be read.
- Both pictures show one kind of chip as VICE simulates it. Mixed waveforms on your own SID can look different.

## verification
- Covers: the picture of all twelve waveforms with both SID models, in VICE. Real hardware has not been run.
- The first four waveforms, ring modulation, sync and the silent pulse were compared with a separate model of the oscillator: 0 wrong dots, on both models.
- Noise and the mixtures have no model here. The pictures show what VICE gives.
- `image:` locks both pictures.
- `scripts/test-vice.ps1` runs the program. It takes the picture once with each model. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with another frequency in the voice before fails the test, as it should.

## links
- control register: [registers.md](registers.md)
- find out which SID it is: [model-detect.md](model-detect.md)
- random numbers: [../algorithms/rng.md](../algorithms/rng.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
