// Explained in effects/no-bad-lines.md: Remove all bad lines from a frame and still see sprites and raster bars; tested.
// No bad lines in the whole frame, and sprites are still seen.
BasicUpstart2(start)

.const IN48  = $0b              // $D011 in line 48: display off
.const AFTER = $1b              // $D011 from line 49: display on

* = $0810
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
    lda #0
    sta $d020
    lda #6
    sta $d021
    lda #%00010001              // shown everywhere when no characters are read
    sta $3fff
    ldx #0
!:  lda #$ff                    // sprite: solid block
    sta $3000,x
    inx
    cpx #63
    bne !-
    ldx #7
!:  lda #$c0
    sta $07f8,x
    txa
    clc
    adc #1
    sta $d027,x
    dex
    bpl !-
    ldx #15
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #%11000000
    sta $d010
    lda #$ff
    sta $d015

frame:
!:  bit $d011                   // wait for the top half: 302 also ends in 46
    bmi !-
    lda #46
!:  cmp $d012
    bne !-
    ldx #IN48
    stx $d011
    lda #49
!:  cmp $d012
    bne !-
    ldx #AFTER
    stx $d011
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=cf232e44243c7cde
                                //! picture: images/no-bad-lines.png
    nop
!:  bit $d011                   // wait for the bottom
    bpl !-
    jmp frame

positions:
    .fill 8, [(40 + i*36) & 255, 70 + i*18]
