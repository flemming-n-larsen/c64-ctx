---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Play samples with the volume register: 4 bits, 8000 per second, on both SID models."
keywords: [digi, samples, PCM, volume register, NMI, sample player]
---

## facts
- A write to the volume in `$D418` moves the sound level at once. Many writes per second make a sound: 16 levels, 4 bits.
- The step is as large as the still level that the voices put out. On an 8580 with silent voices it is only a tenth of that on a 6581.
- So let the voices stand still at full level: pulse, TEST and GATE (`$49`), with sustain 15. That makes the samples 3 times as loud on a 6581 and 5 times on an 8580.
- An NMI from CIA 2 plays the sample. It also comes during other interrupts, so the main program and the raster effects can go on.
- Write the value first in the NMI, and fetch the next one after that. Then the writes come evenly, and the sound is clean.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000 sid=6581,8580

.const RATE = 123               // cycles between two samples: 8010 per second on PAL

* = $0810
// Play the sample. It needs no time from the main program but what the NMI takes.
play: {
    lda #<sample
    sta nmi.from
    lda #>sample
    sta nmi.from+1
    lda #0
    sta nmi.half
    sta over
    lda #$ff                    // the voices stand still at full volume: louder steps
    sta $d406
    sta $d40d
    sta $d414
    lda #%01001001              // pulse, TEST, GATE
    sta $d404
    sta $d40b
    sta $d412
    lda #<nmi
    sta $fffa
    sta $0318
    lda #>nmi
    sta $fffb
    sta $0319
    lda #<RATE-1
    sta $dd04
    lda #>RATE-1
    sta $dd05
    lda #%10000001
    sta $dd0d
    lda #%00010001
    sta $dd0e
    rts
}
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
over: .byte 0

// 1024 bytes, 2048 samples: a tone that dies away
.function Wave(i) .return min(15, max(0, round(7.5 + 7.5 * sin(i * 2 * PI / 16) * exp(-i / 900))))
.align $100
sample:     .fill 1024, Wave(i * 2) | (Wave(i * 2 + 1) << 4)
sample_end:

// ---- test ----
.const n = $02
start:
    TestInit()
    lda #$35                    // RAM instead of the KERNAL: the NMI comes 7 + 0 cycles later
    sta $01
    jsr count                   // how far a loop comes in 13 frames without samples
    stx free
    sty free+1
    jsr play
    jsr count                   // and with samples
    stx left
    sty left+1
!:  lda over
    beq !-
    lda #$37
    sta $01
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3
count: {                        // 9 lines of 100 frames
    ldx #0
    ldy #0
    lda #10
    sta n
    jsr test_line
frame:
    inx
    bne !+
    iny
!:  lda $d012
    cmp #100
    bne frame
    inx                         // the rest of the line
!:  lda $d012
    cmp #100
    beq !-
    dec n
    bne frame
    rts
}
free: .word 0
left: .word 0

#import "measure.asm"
```

## constraints
- All three voices are used up. The others can only play music when fewer voices stand still, and then the samples are weaker.
- The program switches the KERNAL ROM off while it plays. With the ROM on, the NMI goes through `$0318`, which `play` also sets, and is later.
- Bad lines and sprites delay some writes. That can be heard as noise.
- The sample MUST end at the end of a page.
- `RATE` MUST be larger than the longest way through the NMI, or the main program stops.
- On NTSC, 123 cycles make the sample 4 % too high. Use 128 there.

## verification
- Covers: that the sample is played to its end with both SID models, in VICE. Real hardware has not been run.
- The whole sample is played with both models, and the main program goes on meanwhile.
- The sound was recorded from VICE once and compared with the 2048 values of the sample: they follow each other with a correlation of 0.97 on both models. The steps in the first table and the 31 % were also measured once, outside this test.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the sample has ended. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that never finds the end of the sample.

## links
- registers: [registers.md](registers.md)
- NMI: [../irq/nmi.md](../irq/nmi.md)
- which SID is it: [model-detect.md](model-detect.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
