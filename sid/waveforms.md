---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "What each waveform looks like, on both SID models, and what mixing them does."
keywords: [waveforms, triangle, sawtooth, pulse, noise, ring modulation, sync]
---

## facts
- OSC3 at `$D41B` shows the waveform of voice 3. The pictures are drawn by the program on this page, from the values it reads there.
- The old and the new SID are the same for one waveform at a time. They differ much when waveforms are mixed: three of the four mixtures here are silent on the 6581.
- **The pulse is low first and then high.** The output is 0 until the oscillator reaches the pulse width. A width of 12 % gives 12 % low and 88 % high. It sounds the same as 88 %.
- Pulse width 0 is always high: no sound. Width 4095 is high for one step of 4096.
- Ring modulation turns the triangle over while the oscillator of the voice before is in the first half of its wave. It works with the triangle.
- Sync starts the oscillator again when the voice before comes to the middle of its wave. It works with all waveforms.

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

```kickass
BasicUpstart2(start)
//! run: cycles=6000000 sid=6581,8580

.const bitmap = $2000
.const samples = $5000          // one byte per dot
.const dot = $fb
.const box = $02
.const low = $03
.const high = $04
.const last = $05
.const text_from = $06
.const text_to = $08

* = $0810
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
    rts
}

// ---- the picture: 12 boxes, 3 in a row, each 96 dots wide and 32 lines high ----
curve: {                        // draw the 96 samples, with the steps between them
    ldx #0
    lda samples
    jsr scale
    sta last
next:
    lda samples,x
    jsr scale
    sta low
    ldy last
    sta last
    sty high
    cmp high
    bcc !+
    beq !+
    sta high                    // low <= high
    sty low
!:  jsr column
    inx
    cpx #96
    bne next
    rts
scale:                          // 255 is the top line, 0 the bottom line
    eor #$ff
    lsr
    lsr
    lsr
    ldy box
    clc
    adc box_y,y
    rts
}
column: {                       // dots from line "low" to line "high"
    txa
    ldy box
    clc
    adc box_x,y
    sta dot
    lda #0                      // the third box goes beyond dot 255
    rol
    sta page
    lda dot
    and #7
    tay
    lda bits,y
    sta mask
    ldy low
again:
    tya
    pha
    lda row_low,y
    sta to
    lda row_high,y
    sta to+1
    lda dot
    and #$f8
    clc
    adc to
    sta to
    lda page: #0
    adc to+1
    sta to+1
    pla
    tay
    lda to: bitmap
    ora mask: #0
    pha
    lda to
    sta to2
    lda to+1
    sta to2+1
    pla
    sta to2: bitmap
    cpy high
    iny
    bcc again
    rts
}
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1

start:
    sei
    lda #$0b                    // no bad lines while sampling
    sta $d011
    lda #BLACK
    sta $d020
    ldx #0
!:  .for (var i = 0; i < 4; i++) {
        lda #LIGHT_GREEN << 4
        sta $0400+i*$100,x
    }
    lda #0
    .for (var i = 0; i < 32; i++) sta bitmap+i*$100,x
    inx
    beq !+
    jmp !-
!:  ldx #39
    lda #WHITE << 4
!:  .for (var i = 0; i < 4; i++) sta $0400+i*6*40,x
    dex
    bpl !-
    lda #0
    sta box
boxes:
!:  lda $d011
    bpl !-
    jsr sample
    jsr curve
    jsr name
    inc box
    lda box
    cmp #12
    bne boxes
    lda #$18
    sta $d018
    lda #$3b
    sta $d011
!:  lda $d011
    bmi !-
!:  lda $d011
    bpl !-
!:  lda $d011
    bmi !-
    lda #100
!:  cmp $d012
    bne !-
shot:                           //! image: pal=55868da87f664e8c sid=6581
                                //! image: pal=62c3334ac3a2fcae sid=8580
                                //! picture: images/sid-waves-6581.png sid=6581
                                //! picture: images/sid-waves-8580.png sid=8580
passed:                         //! pal: line=100 hits>=1
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
    jmp passed

name: {                         // 12 characters from the ROM above the box
    lda box
    asl
    asl
    adc box
    adc box
    asl                         // carry stays clear
    tay
    ldx box
    lda name_low,x
    sta to
    lda name_high,x
    sta to+1
    lda #12
    sta text_from
    lda #$33                    // character ROM at $d000
    sta $01
letter:
    lda names,y
    asl
    asl
    asl
    sta from
    lda names,y
    lsr
    lsr
    lsr
    lsr
    lsr
    ora #$d8                    // lower case
    sta from+1
    ldx #7
!:  lda from: $d800,x
    sta to: bitmap,x
    dex
    bpl !-
    lda to
    clc
    adc #8
    sta to
    bcc !+
    inc to+1
!:  iny
    dec text_from
    bne letter
    lda #$37
    sta $01
    rts
}

.encoding "screencode_mixed"
names:
    .text "triangle    sawtooth    pulse 50 %  "
    .text "pulse 12 %  noise       ring mod.   "
    .text "sync        tri + saw   tri + pulse "
    .text "saw + pulse all three   silent pulse"
control:    .byte $10, $20, $40,  $40, $80, $14,  $22, $30, $50,  $60, $70, $40
width:      .byte   0,   0,   8,    2,   0,   0,    0,   0,   8,    8,   8,   0
freq3_low:  .fill 12, i == 4 ? 0 : (i == 6 ? $00 : $55)
freq3_high: .fill 12, i == 4 ? $ff : (i == 6 ? $90 : $55)
freq2_high: .fill 12, i == 5 ? $88 : (i == 6 ? $55 : 0)
.function X(i) .return 8 + mod(i, 3) * 104
.function Y(i) .return 14 + floor(i / 3) * 48
box_x:      .fill 12, X(i) & $ff
box_y:      .fill 12, Y(i)
name_low:   .fill 12, <(bitmap + ((Y(i) - 14) >> 3) * 320 + X(i))
name_high:  .fill 12, >(bitmap + ((Y(i) - 14) >> 3) * 320 + X(i))
row_low:    .fill 200, <(bitmap + (i >> 3) * 320 + (i & 7))
row_high:   .fill 200, >(bitmap + (i >> 3) * 320 + (i & 7))
```

## constraints
- A tune that uses mixed waveforms sounds different on the other SID. Test with both: `-sidenginemodel 256` and `257` in VICE.
- Ring modulation and sync need a frequency in the voice before. It MAY be silent.
- Noise MUST NOT be mixed with another waveform: the manual advises against it.
- `$D41B` is only for voice 3. The other two voices cannot be read.
- Both pictures show one kind of chip as VICE simulates it. Mixed waveforms on your own SID can look different.

## verification
- Covers: the picture of all twelve waveforms with both SID models, in VICE. Real hardware has not been run.
- The first four waveforms, ring modulation, sync and the silent pulse were compared with a separate model of the oscillator: 0 wrong dots, on both models.
- Noise and the mixtures have no model here. The pictures show what VICE gives.
- `image:` locks both pictures.
- `scripts/test-vice.ps1` runs the program. It takes the picture once with each model. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with another frequency in the voice before.

## links
- control register: [registers.md](registers.md)
- which SID is it: [model-detect.md](model-detect.md)
- random numbers: [../algorithms/rng.md](../algorithms/rng.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
