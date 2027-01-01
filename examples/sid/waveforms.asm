// Explained in sid/waveforms.md: What each waveform looks like, on both SID models, and what mixing them does.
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
    lda #0                      // voice 3 stops: the noise goes on from here the next time
    sta $d40e
    sta $d40f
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
shot:                           //! image: pal=3f84311dd48b4b52 sid=6581
                                //! image: pal=838bce9c7480199a sid=8580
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
