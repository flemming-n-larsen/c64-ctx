---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Play samples with the volume register: 4 bits, 8000 per second, on both SID models."
keywords: [digi, samples, PCM, volume register, NMI, sample player]
---

# Play samples
How to play recorded sound on the SID by changing its volume 8000 times per second. An interrupt does the work, so the main program can go on.

## facts
- A write to the volume in `$D418` moves the sound level at once. Many writes per second make a sound. The volume has 16 levels, so each sample has 4 bits.
- How loud the samples are depends on the steady level that the voices put out: the step is as large as that level. On an 8580 with silent voices it is only a tenth of that on a 6581.
- To get louder samples, let the voices stand still at full level: pulse, TEST and GATE (`$49`), with sustain 15. That makes the samples 3 times as loud on a 6581 and 5 times on an 8580.
- An NMI from CIA 2 plays each sample. An NMI is an interrupt that also comes during other interrupts, so the main program and the raster effects can go on.
- In the NMI, first write the value, then fetch the next one. The writes then come evenly, and the sound is clean.

## lookup
| `$D418` from 0 to 15 | 6581 | 8580 |
|---|---:|---:|
| all voices silent | 6604 | 616 |
| all voices `$49`, sustain 15 | 20998 | 2984 |

The numbers are the size of the step in the 16-bit sound that VICE makes.

| | here |
|---|---|
| samples per second | 8010 on PAL: one every 123 cycles |
| memory | 4 bits each: 4005 bytes per second |
| time | 31 % of the processor, without a picture |

## examples
The whole program: [../examples/sid/digi-samples.asm](../examples/sid/digi-samples.asm)

The most important lines:

```kickass excerpt
nmi: {
    pha
    lda value: #0               // written first, always equally late
    sta $d418
    lda from: sample
    bit half
    bmi high
    dec half
    and #15                     // the low half first
    sta value
    bit $dd0d                   // the next NMI can come
    pla
    rti
high:
    inc half
    lsr
    lsr
    lsr
    lsr
    sta value
    inc from
    bne !+
    inc from+1
    lda from+1
    cmp #>sample_end
    bne !+
    lda #%01111111              // the end
    sta $dd0d
    sta over
!:  bit $dd0d
    pla
    rti
half: .byte 0
}
```

## constraints
- The samples use all three voices. To play music at the same time, let fewer voices stand still and use the others. The samples are then weaker.
- The program switches the KERNAL ROM off while it plays. With the ROM on, the NMI goes through `$0318`, which `play` also sets, and comes later.
- [Bad lines](../concepts/vic-bad-lines.md) and sprites delay some writes. That can be heard as noise.
- The sample MUST end at the end of a page.
- `RATE` MUST be larger than the longest way through the NMI. Otherwise the main program stops.
- On NTSC, 123 cycles make the sample 4 % too high. Use 128 there.

## verification
- Covers: that the sample is played to its end with both SID models, in VICE. Real hardware has not been run.
- The whole sample is played with both models, and the main program goes on meanwhile.
- The sound was recorded from VICE once and compared with the 2048 values of the sample. They follow each other with a correlation of 0.97 on both models.
- The steps in the first table and the 31 % were also measured once, outside this test.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the sample has ended. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that never finds the end of the sample fails the test, as it should.

## links
- about 6 bits through the same register, with a table: [samples-volume-table.md](samples-volume-table.md)
- samples with 8 bits on one voice, and how to turn a WAV file into samples: [samples-8bit.md](samples-8bit.md)
- registers: [registers.md](registers.md)
- NMI: [../irq/nmi.md](../irq/nmi.md)
- find out which SID it is: [model-detect.md](model-detect.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
