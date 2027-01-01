// Explained in sid/digi-samples.md: Play samples with the volume register: 4 bits, 8000 per second, on both SID models.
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
