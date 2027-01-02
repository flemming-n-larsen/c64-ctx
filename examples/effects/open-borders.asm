// Explained in effects/open-borders.md: Open the top, bottom and side borders and show sprites there, with tested code.
// Open the top and bottom borders and show a sprite in each.
BasicUpstart2(start)
//! run: cycles=8000000

.const OPEN  = 249              // select 24 rows on this line
.const CLOSE = 252              // back to 25 rows on this line

* = $0810
start:
    sei
    lda #0
    sta $3fff                   // the VIC shows this byte in the open border
    ldx #62
    lda #$ff
!:  sta $3000,x                 // solid sprite
    dex
    bpl !-
    lda #$c0
    sta $07f8
    sta $07f9
    lda #100
    sta $d000
    sta $d002
    lda #20                     // sprite 0: top border
    sta $d001
    lda #253                    // sprite 1: bottom border
    sta $d003
    lda #0
    sta $d010
    sta $d017
    sta $d01d
    lda #1
    sta $d027
    lda #7
    sta $d028
    lda #3
    sta $d015
    lda #$7f                    // CIA interrupt off, raster interrupt on
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #OPEN
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=249 hits>=100
                                //! ntsc: line=249 hits>=100
    asl $d019
    lda #$13                    // 24 rows: line 251 no longer closes the border
    sta $d011
!:  lda $d012
    cmp #CLOSE
    bne !-
    lda #$1b                    // 25 rows again, before line 247 of the next frame
    sta $d011
finished:                       //! pal: line=252 hits>=100
                                //! ntsc: line=252 hits>=100
                                //! image: pal=13eeeb364371b54e
                                //! image: ntsc=aa289d76fb1c3735
                                //! picture: images/open-borders-top-bottom.png
    jmp $ea81
