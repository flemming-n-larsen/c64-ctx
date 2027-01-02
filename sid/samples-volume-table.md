---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Samples through $D418 with about 6 bits: filter bits and voices give levels between the 16."
keywords: [digi, samples, D418, filter bits, volume table, 6 bit samples, lookup table]
---

# Samples with about 6 bits through the volume register
The volume has 16 levels, but `$D418` has 256 values. With the right setting of the voices, the other four bits also move the sound, and a table finds the value that fits each sample. The noise is then 12 to 18 dB lower than with [4 bits](digi-samples.md), for 22 cycles more per sample. The method and the setting of the chip are Mahoney's, from the demo *Musik Run/Stop* of 2014.

## facts
- Three voices stand still at full level. Voices 1 and 2 go through the filter, which is wide open, and voice 3 goes past it.
- Bits 4 to 6 of `$D418` choose what comes out of the filter: low pass, band pass, high pass, or a sum of them. The low pass turns the sound upside down, so the level of voices 1 and 2 is taken away from that of voice 3.
- Bit 7 switches voice 3 off. Together the four bits give up to 16 different strengths, some of them negative, and the volume multiplies each one by 0 to 15.
- These steps come from the filter, and the filter differs between the two models. Each needs a table of its own.

## lookup
How far a value of `$D418` moves the sound, compared with `$00`, in the 16-bit sound of VICE. The volume is 15.

| `$D418` | on | 6581 | 8580 |
|---|---|---:|---:|
| `$0F` | no filter output | 11850 | 2255 |
| `$1F` | low pass | −4263 | −2191 |
| `$2F` | band pass | 14490 | 2259 |
| `$4F` | high pass | 11069 | 2249 |
| `$8F` | voice 3 off | 0 | 0 |
| `$9F` | voice 3 off, low pass | −16591 | −4418 |

| | 16 levels | with the table, 6581 | with the table, 8580 |
|---|---:|---:|---:|
| different values used | 16 | 151 | 113 |
| as good as | 4 bits | 6.2 bits | 5.6 bits |
| a loud tone is above its noise by | 19 dB | 35 dB | 27 dB |
| a tone at a third of that | 8 dB | 20 dB | 16 dB |

| | here |
|---|---|
| samples per second | 8010 on PAL: one every 123 cycles |
| memory | 8 bits each: 8010 bytes per second, and 256 bytes for each table |
| time | 57 cycles per sample: 46 % of the processor, without a picture |

## examples
The whole program: [../examples/sid/samples-volume-table.asm](../examples/sid/samples-volume-table.asm). It finds out which SID is there and takes the table for it.

```kickass excerpt
nmi: {
    pha
    lda value: #0               // written first, always equally late
    sta $d418
    stx keep
    ldx from: sample            // 8 bits
    lda table: levels6581,x     // the value of $D418 that sounds like it
    sta value
// ...
// The voices stand still at full level. Two of them go through the filter, which is wide open.
voices: {
    lda #$ff
    sta $d415
    sta $d416
    sta $d406                   // sustain 15
    sta $d40d
    sta $d414
    lda #%00000011              // voices 1 and 2
    sta $d417
    lda #%01001001              // pulse, TEST, GATE
    sta $d404
    sta $d40b
    sta $d412
    rts
}
```

### Make a table for your own SID
1. Run [volume-levels.asm](../examples/sid/volume-levels.asm) and record the sound as a WAV file with 16 bits. It plays each of the 256 values six times, with silence in between, in 8 seconds.
2. `python volume-levels.py recording.wav table.bin` measures the steps and writes the 256 bytes. [volume-levels.py](../examples/sid/volume-levels.py) needs only Python 3.

The two tables in the example were made that way from VICE: [volume-6581.bin](../examples/sid/volume-6581.bin) and [volume-8580.bin](../examples/sid/volume-8580.bin).

## constraints
- The tables are right for the two models in VICE. The filter of a real 6581 differs from chip to chip, so expect more noise there, or record your own. Mahoney measured several real chips of both models and made one table for each model. He found that the 6581 differ more from each other than the 8580 do.
- All three voices and the filter are taken. Music must be part of the sample.
- The sample MUST end at the end of a page, and the KERNAL ROM is off while it plays, as in [digi-samples.md](digi-samples.md).
- Bad lines and sprites delay some writes, which can be heard as noise.
- For 8 bits and two free voices, see [samples-8bit.md](samples-8bit.md).

## verification
- Covers: PAL in VICE, with both SID models. Real hardware has not been run.
- The first table was measured with a recording of all 256 values for each of the eight ways to send voices through the filter. Voices 1 and 2 gave the best result. Resonance did not change it by more than 0.1 bits.
- "As good as" compares the average distance between a sample and the nearest level with that of even steps.
- The tone above its noise: the example was recorded from VICE, and the recording compared with the 8-bit values of the sample, in pieces of 512 samples. For 16 levels, the same program ran with no voice in the filter and a table of 16 values.
- The cycles are counted from the instructions.
- `scripts/test-vice.ps1` runs both programs with both models. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- 4 bits: [digi-samples.md](digi-samples.md)
- 8 bits on one voice: [samples-8bit.md](samples-8bit.md)
- which SID it is: [model-detect.md](model-detect.md)
- the registers: [registers.md](registers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- method: Pex "Mahoney" Tufvesson, [Technical details of Musik Run/Stop](https://livet.se/mahoney/c64-files/Musik_RunStop_Technical_Details_by_Pex_Mahoney_Tufvesson_v2.pdf). It also has a loop that plays 44,100 samples per second.
- The code and the tables are this repository's own.
