// Explained in effects/open-borders.md: Open the top, bottom and side borders and show sprites there, with tested code.
// Eight sprites across all of the opened bottom and side borders, on PAL and NTSC.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 247              // stable raster: irq1 here, irq2 on the next line
.const SPRY  = 253              // sprite rows are shown on lines SPRY+1 to SPRY+21
.const ntsc  = $02              // 0 = PAL, 63 cycles per line. 1 = NTSC, 65 cycles

* = $0810
start:
    sei
    lda #$35
    sta $01
    jsr detect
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
    lda ntsc                    // X counts to 503 on PAL and to 511 on NTSC, and then starts at 0
    beq !+
    lda #<488
    sta $d000
!:  lda #%11000001              // sprites 0, 6 and 7 have x above 255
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

detect:                         // the last line has the number 311 on PAL and 262 on NTSC
    ldx #0
!:  bit $d011                   // wait for line 256
    bpl !-
!:  cpx $d012                   // the highest low byte until the next frame
    bcs !+
    ldx $d012
!:  bit $d011
    bmi !--
    lda #0
    cpx #$30
    bcs !+
    lda #1
!:  sta ntsc
    rts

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
    ldx #6
!:  dex
    bne !-
    nop
    nop
    nop
    lda ntsc
    bne *+2                     // a branch takes one cycle more when it is taken: two more on NTSC
    bne *+2
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=249 cycle=3 hits>=100
                                //! ntsc: line=249 cycle=3 hits>=100
    lda #$13                    // line 249: 24 rows, opens the bottom border
    sta $d011
    lda ntsc
    beq pal
    bit $02
    ldx #58
!:  dex
    bne !-
    ldx #22
open_ntsc:
    dec $d016                   // 6
    inc $d016                   // 6
    .fill 15, NOP               // 30
    dex                         // 2
    bne open_ntsc               // 3, total 47: eight sprites take the other 18
    beq closed
pal:
    nop
    nop
    ldx #56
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
closed:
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
                                //! ntsc: line=12 hits>=100
                                //! image: pal=5c32873d13957157
                                //! image: ntsc=cf209e32c56cd7a6
                                //! picture: images/open-borders-sides.png
    pla
    tax
    pla
    rti
