// Explained in concepts/vic-bad-lines.md: When a line is a bad line, what it costs, and how to avoid or force one; tested.
// When is a line a bad line? The timer counts what a whole screen costs.
BasicUpstart2(start)
//! run: cycles=8000000

.const time = $fb

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc04
    sta $dc05
again:
    lda #$0b                    // display off in the whole frame
    sta before
    sta in48
    sta after
    jsr measure
    lda time
    sta none
    lda time+1
    sta none+1

    ldx #7                      // display on, every value of YSCROLL: 25 bad lines
yscroll:
    txa
    ora #$18
    sta before
    sta in48
    sta after
    jsr check25
    dex
    bpl yscroll

    lda #$0b                    // display on only in line 48: still 25 bad lines
    sta before
    sta after
    lda #$1b
    sta in48
    jsr check25

    lda #$0b                    // display on, but not in line 48: no bad lines
    sta in48
    lda #$1b
    sta after
    jsr measure
    jsr subtract
    bne failed
    lda time+1
    bne failed
passed:                         //! pal: line=256 hits>=10
    jmp again
failed:
    inc $d020
    jmp failed

check25:
    jsr measure
    jsr subtract
    cmp #<(25*43)
    bne failed
    lda time+1
    cmp #>(25*43)
    bne failed
    rts

measure:
    lda #46
!:  bit $d011
    bmi !-
    cmp $d012
    bne !-
    lda #$11
    sta $dc0e
    lda before: #0
    sta $d011
    .fill 62, NOP
    lda in48: #0                // in line 48
    sta $d011
    .fill 26, NOP
    lda after: #0               // in line 49
    sta $d011
    .fill 6000, NOP             // more than the rest of the screen
    lda #0
    sta $dc0e
    lda $dc04
    sta time
    lda $dc05
    sta time+1
!:  bit $d011
    bpl !-
    rts

subtract:
    sec
    lda none
    sbc time
    sta time
    lda none+1
    sbc time+1
    sta time+1
    lda time
    rts

none: .word 0
