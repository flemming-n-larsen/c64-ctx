// Explained in vic/timing.md: Cycles the CPU gets per line: normal, bad line, and with every combination of sprites; tested.
// How many cycles the VIC-II takes: a timer measures 1600 NOPs with all 256 sprite combinations.
BasicUpstart2(start)
//! run: cycles=16000000

.const time   = $fb             // result, 16 bits
.const none   = $fd             // the same without sprites and bad lines

* = $0810
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
    lda #$ff                    // timer A counts down from $FFFF
    sta $dc04
    sta $dc05
    ldx #14
!:  lda #60                     // all sprites on the same lines
    sta $d001,x
    dex
    dex
    bpl !-
again:
    lda #$0b                    // screen off: no bad lines
    ldx #0
    jsr measure
    lda time
    sta none
    lda time+1
    sta none+1
    ldx #0                      // X = the sprites that are on
sprites:
    lda #$0b
    jsr measure
    jsr subtract
    cmp low,x
    bne failed
    lda time+1
    cmp high,x
    bne failed
    inx
    bne sprites
    lda #$1b                    // screen on, no sprites: six bad lines
    jsr measure
    jsr subtract
    cmp #<(6*43)
    bne failed
    lda time+1
    cmp #>(6*43)
    bne failed
    ldx #$ff                    // eight sprites and seven bad lines
    lda #$1b
    jsr measure
    jsr subtract
    cmp #<(7*43 + 21*19)
    bne failed
    lda time+1
    cmp #>(7*43 + 21*19)
    bne failed
passed:                         //! pal: line=256 hits>=2
    jmp again
failed:
    inc $d020
    jmp failed

measure:                        // A = $D011, X = $D015
    ldy #40
!:  bit $d011                   // wait for line 40
    bmi !-
    cpy $d012
    bne !-
    sta $d011
    stx $d015
    lda #$11                    // load and start
    sta $dc0e
    .fill 1600, NOP
    lda #0                      // stop
    sta $dc0e
    sta $d015
    lda $dc04
    sta time
    lda $dc05
    sta time+1
!:  bit $d011                   // wait for the bottom of the frame
    bpl !-
    rts

subtract:                       // cycles taken = none - time
    sec
    lda none
    sbc time
    sta time
    lda none+1
    sbc time+1
    sta time+1
    lda time
    rts

// The bus is taken from 3 cycles before the first sprite to the end of its 2 cycles.
// Gaps that are too short for the CPU to get the bus back are lost too.
.function lost(mask) {
    .var cycles = 0
    .for (var c = -3; c < 16; c++) {
        .var taken = false
        .for (var s = 0; s < 8; s++) {
            .if (((mask >> s) & 1) == 1 && c >= 2*s - 3 && c <= 2*s + 1) .eval taken = true
        }
        .if (taken) .eval cycles++
    }
    .return cycles
}
    .align $100
low:  .fill 256, <(21*lost(i))
high: .fill 256, >(21*lost(i))
