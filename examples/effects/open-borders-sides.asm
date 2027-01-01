// Explained in effects/open-borders.md: Open the top, bottom and side borders and show sprites there, with tested code.
// Eight sprites across all of the opened bottom and side borders.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 247              // stable raster: irq1 here, irq2 on the next line
.const SPRY  = 253              // sprite rows are shown on lines SPRY+1 to SPRY+21
.const DELAY = 58

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #0
    sta $3fff
    sta $d017
    sta $d020
    ldx #62
    lda #$ff
!:  sta $3000,x
    dex
    bpl !-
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
    lda #%11000001              // sprites 0, 6 and 7 have x above 255
    sta $d010
    lda #$ff
    sta $d01d
    sta $d015
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

positions:
    .for (var i = 0; i < 8; i++) .byte <(i == 0 ? 480 : i*48-24), SPRY

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=249 cycle=3 hits>=100
    lda #$13                    // line 249: 24 rows, opens the bottom border
    sta $d011
    ldx #DELAY
!:  dex
    bne !-
    ldx #22
open:
    dec $d016                   // 6 cycles: 38 columns when the border would start
    inc $d016                   // 6: 40 columns again
    .fill 13, NOP               // 26
    bit $00                     // 3
    dex                         // 2
    bne open                    // 3, total 46: eight sprites take the other 17
    lda #$1b
    sta $d011
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
finished:                       //! pal: line=275 hits>=100
                                //! image: pal=5c32873d13957157
                                //! picture: images/open-borders-sides.png
    pla
    tax
    pla
    rti
