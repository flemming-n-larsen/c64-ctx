// Explained in effects/fld.md: Flexible Line Distance: push the screen down by delaying the next bad line.
// FLD: push the screen down by any number of lines.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE = 45                // 44-47: after row 25, before line 48
.const GAP  = 20                // extra lines

* = $0810
start:
    sei
    lda #$3f                    // pattern the VIC shows between the rows
    sta $3fff
    lda #GAP
    sta gap
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

gap: .byte 0

irq:                            //! pal: line=45 hits>=100
    asl $d019
    lda #$1b                    // normal position: first bad line on 51
    sta $d011
    ldx gap
    beq finished
wait:
    lda $d012
!:  cmp $d012                   // wait for the next line
    beq !-
    lda $d011                   // move the next bad line one line down
    clc
    adc #1
    and #7
    ora #$18
    sta $d011
    dex
    bne wait
finished:                       //! pal: line=65 hits>=100
                                //! image: pal=82937103034edd09
                                //! picture: images/fld.png
    jmp $ea81
