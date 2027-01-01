// Explained in sid/filter-sweep.md: The filter: set the cutoff, move it, and what the numbers mean on each SID model.
BasicUpstart2(start)
//! run: cycles=10000000 sid=6581,8580

.const cutoff = $fb             // 0 to 2047, 16 bits
.const speed = $fd              // added in every frame, 16 bits, with sign
.const LOWEST = 200
.const HIGHEST = 1400

* = $0810
filter_on: {                    // voice 1 through the low-pass filter, some resonance
    lda #%10000001
    sta $d417
    lda #%00011111
    sta $d418
    rts
}
// Write the cutoff: bits 0-2 in $D415, bits 3-10 in $D416
set_cutoff: {
    lda cutoff
    sta low: $d415              // bits 3 to 7 are not used by the chip
    lda cutoff+1
    sta tmp
    lda cutoff
    lsr tmp
    ror
    lsr tmp
    ror
    lsr tmp
    ror
    sta high: $d416
    rts
tmp: .byte 0
}
set_cutoff_end:
// One step up or down, between LOWEST and HIGHEST
sweep: {
    clc
    lda cutoff
    adc speed
    sta cutoff
    lda cutoff+1
    adc speed+1
    sta cutoff+1
    bit speed+1
    bmi down
    lda cutoff
    cmp #<HIGHEST
    lda cutoff+1
    sbc #>HIGHEST
    bcs turn
    rts
down:
    lda cutoff
    cmp #<LOWEST
    lda cutoff+1
    sbc #>LOWEST
    bcs done
turn:
    sec                         // speed = -speed
    lda #0
    sbc speed
    sta speed
    lda #0
    sbc speed+1
    sta speed+1
done:
    rts
}
sweep_end:

// ---- test ----
.const n = $02
.const before = $04
.errorif set_cutoff_end - set_cutoff != 29, "size"
.errorif sweep_end - sweep != 52, "size"
start:
    TestInit()
    lda #<$c000                 // into memory instead of the SID
    sta set_cutoff.low
    lda #>$c000
    sta set_cutoff.low+1
    lda #<$c001
    sta set_cutoff.high
    lda #>$c001
    sta set_cutoff.high+1
    lda #0
    sta cutoff
    sta cutoff+1
all:                            // 8 * high + low must be the cutoff, for all 2048
    Timed(set_cutoff)
    lda #0
    sta n+1
    lda $c001
    asl
    rol n+1
    asl
    rol n+1
    asl
    rol n+1
    sta n
    lda $c000
    and #7
    ora n
    cmp cutoff
    Equal()
    lda n+1
    cmp cutoff+1
    Equal()
    inc cutoff
    bne all
    inc cutoff+1
    lda cutoff+1
    cmp #8
    bne all
    Cycles(45, 45)

    lda #<$d415
    sta set_cutoff.low
    lda #>$d415
    sta set_cutoff.low+1
    lda #<$d416
    sta set_cutoff.high
    lda #>$d416
    sta set_cutoff.high+1
    jsr filter_on
    lda #<LOWEST
    sta cutoff
    lda #>LOWEST
    sta cutoff+1
    lda #24
    sta speed
    lda #0
    sta speed+1
    lda #$20                    // a deep sawtooth
    sta $d404
    lda #5
    sta $d401
    lda #$f0
    sta $d406
    lda #$21
    sta $d404
    lda #150
    sta n
frames:
    jsr test_line
    Timed(sweep)
    jsr set_cutoff
    lda cutoff                  // 176 to 1424 at most
    sec
    sbc #<LOWEST-24
    tax
    lda cutoff+1
    sbc #>LOWEST-24
    tay
    cpx #<HIGHEST-LOWEST+49
    tya
    sbc #>HIGHEST-LOWEST+49
    Less()
    dec n
    bne frames
    Cycles(37, 56)
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp *-3

#import "measure.asm"
