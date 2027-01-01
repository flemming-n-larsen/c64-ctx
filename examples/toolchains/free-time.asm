// Explained in toolchains/raster-time.md: Measures how much time a frame has left, while an effect uses the border.
BasicUpstart2(start)
//! run: cycles=12000000

.const START = 251              // the line where the work of a frame begins

* = $0810
// ---- 1: the line where the work ends ----
// Keeps the highest number of lines since START. Right up to 255 lines
line_end: {
!:  lda $d011                   // bit 7 is bit 8 of the line
    ldx $d012
    cmp $d011                   // it changed between the two: read again
    bne !-
    asl                         // into the carry
    txa
    bcs below                   // line 256 to 311
    cpx #START
    bcs same
    adc #312 - START            // a line of the next frame
    bcc check
    lda #255
    bcs check
below:
    adc #256 - START - 1        // the carry is set
    bcc check
same:
    sbc #START
check:
    cmp most_lines
    bcc !+
    sta most_lines
!:  rts
}
most_lines: .byte 0

// ---- 2: cycles, with timer B of CIA 2 ----
timer_start:
    lda #$ff
    sta $dd06
    sta $dd07
    lda #%00011001              // load it, start it, count once
    sta $dd0f
    rts
timer_end: {                    // keeps the highest number
    lda #0
    sta $dd0f
    lda #<$ffff - 17            // 17 = the calls of these two routines. JSR and RTS of the work count
    sec
    sbc $dd06
    tax
    lda #>$ffff - 17
    sbc $dd07
    cmp most_cycles+1
    bcc old
    bne new
    cpx most_cycles
    bcc old
new:
    stx most_cycles
    sta most_cycles+1
old:
    rts
}
most_cycles: .word 0

// ---- 3: the free time, counted by the main program ----
.const free = $fb
idle:                           // 8 cycles each time
    inc free
    bne idle
    inc free+1
    jmp idle
free_end: {                     // once per frame: keeps the lowest number
    lda free
    ldx free+1
    cpx least_free+1
    bcc new
    bne old
    cmp least_free
    bcs old
new:
    sta least_free
    stx least_free+1
old:
    lda #0
    sta free
    sta free+1
    rts
}
least_free: .word $ffff

// ---- the frame ----
frame: {                        // in line START
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
    lda #<bars                  // the effect goes on meanwhile
    sta $fffe
    lda #>bars
    sta $ffff
    lda #50
    sta $d012
    lda busy                    // 4: the work of the last frame is not ready
    beq !+
    inc lost
    jmp out
!:  inc busy
    jsr free_end
    cli
    jsr timer_start
    jsr work
    jsr timer_end
    jsr line_end
    jsr show
shown:                          //! picture: images/free-time.png cycles=6500000
    jsr test                    // not needed in your own program
    dec busy
out:
    pla
    tay
    pla
    tax
    pla
    rti
}
busy: .byte 0
lost: .byte 0

bars: {                         // an effect that needs the border: a new color every 16 lines
    pha
    lda #1
    sta $d019
    inc $d020
    lda $d012
    clc
    adc #16
    cmp #START - 10
    bcc !+
    lda #<frame
    sta $fffe
    lda #>frame
    sta $ffff
    lda #START
!:  sta $d012
    pla
    rti
}
work: {                         // stands for the real work: one frame in 64 takes longer
    inc frames
    lda frames
    and #63
    cmp #40
    beq !+
    ldy #2
    bne go
!:  ldy peak: #5
go: ldx #0
!:  dex
    bne !-
    dey
    bne !-
    rts
}
frames: .byte 0
show: {                         // lines, cycles, free, lost frames: hexadecimal, in the top line
    ldy #0
    lda most_lines
    jsr hex
    iny
    lda most_cycles+1
    jsr hex
    lda most_cycles
    jsr hex
    iny
    lda least_free+1
    jsr hex
    lda least_free
    jsr hex
    iny
    lda lost
hex:
    pha
    lsr
    lsr
    lsr
    lsr
    jsr digit
    pla
    and #15
digit:
    tax
    lda digits,x
    sta $0400,y
    iny
    rts
digits: .text "0123456789abcdef"
}

// ---- test ----
.const EXPECTED = 6452          // the long frame, timed in the monitor
test: {
    lda frames
    cmp #200
    beq first
    cmp #240
    beq second
    rts
first:                          // three long frames have been
    lda most_cycles
    cmp #<EXPECTED
    bne bad
    lda most_cycles+1
    cmp #>EXPECTED
    bne bad
    lda most_lines
    cmp #104
    bcc bad
    cmp #107
    bcs bad
    lda least_free+1            // 1280 to 1535, times 8 cycles
    cmp #5
    bne bad
    lda lost
    bne bad
    lda #20                     // now the long one takes more than a frame
    sta work.peak
    rts
second:
    lda lost
    beq bad
    sei
    lda #5
    sta $d020
passed:                         //! pal: line=0-311 hits>=1000
    jmp passed
bad:
    sei
    lda #2
    sta $d020
    jmp *
}
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$35
    sta $01
    lda #<frame
    sta $fffe
    lda #>frame
    sta $ffff
    lda #START
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    lda #$80                    // the first frame is not whole: a high number, so it does not count
    sta free+1
    cli
    jmp idle
