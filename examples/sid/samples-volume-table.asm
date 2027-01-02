// Explained in sid/samples-volume-table.md: Samples with about 6 bits through $D418, with a table for each SID model.
BasicUpstart2(start)
//! run: cycles=9000000 sid=6581,8580

.const RATE = 123               // cycles between two samples: 8010 per second on PAL

* = $0810
// Play the sample. Call `detect` and `voices` once before.
play: {
    lda #<sample
    sta nmi.from
    lda #>sample
    sta nmi.from+1
    lda #0
    sta over
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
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
    stx keep
    ldx from: sample            // 8 bits
    lda table: levels6581,x     // the value of $D418 that sounds like it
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
!:  ldx keep: #0
    bit $dd0d                   // the next NMI can come
    pla
    rti
}
over: .byte 0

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

// Take the table of the SID that is there. See sid/model-detect.md.
detect: {
!:  lda $d011                   // lines 256-311 have no bad lines
    bpl !-
    lda #$ff
    sta $d412
    sta $d40e
    sta $d40f
    ldx #%00100000
    stx $d412
    lda $d41b                   // 3 on a 6581, 2 on an 8580
    ldx #0
    stx $d412
    ldx #>levels6581
    lsr
    bcs !+
    ldx #>levels8580
!:  stx nmi.table+1
    rts
}

// From volume-levels.py. In each table, entry 0 is the lowest sound and 255 the highest.
.align $100
levels6581: .import binary "volume-6581.bin"
levels8580: .import binary "volume-8580.bin"

// 4096 samples of 8 bits: a tone that dies away
.function Wave(i) .return round(127.5 + 127.5 * sin(i * 2 * PI / 16.3) * exp(-i / 900))
sample: .fill 4096, Wave(i)
sample_end:

// ---- test ----
start:
    TestInit()
    jsr detect
    jsr voices
    lda #$35                    // RAM instead of the KERNAL
    sta $01
    jsr play
!:  lda over                    // the main program goes on
    beq !-
    lda #$37
    sta $01
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3

#import "measure.asm"
