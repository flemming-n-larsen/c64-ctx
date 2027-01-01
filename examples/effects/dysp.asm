// Explained in effects/dysp.md: Different Y Sprite Position: eight sprites at different heights in open side borders.
// DYSP: eight sprites at different heights, with the side borders open.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE   = 44              // stable raster: irq1 here, irq2 on the next line
.const SPRY   = 50              // every sprite starts here; $D017 moves the picture down
.const HEIGHT = 64              // lines in the open area
.const DELAY  = 53
.const PAD    = 0
.const stretch = $c000          // one byte per line: bit = 1 holds sprite n's current row
.const heights = $c0f0

* = $0810
start:
    sei
    jsr $e544                   // clear the screen
    lda #$35
    sta $01
    lda #0
    sta $3fff
    sta $d020
    sta $d021
    ldx #62
!:  lda shape,x
    sta $3000,x
    dex
    bpl !-
    ldx #7
!:  lda #$c0
    sta $07f8,x
    lda colors,x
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
    lda #0
    sta $d01d
    lda #$ff
    sta $d015
    jsr move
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
    inc $0600,x
    jmp main

    .align $100
irq1:
    pha
    txa
    pha
    tya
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
stable:                         //! pal: line=46 cycle=3 hits>=100
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    ldy #0
    ldx #0
line:                           // 46 cycles; eight sprites take the other 17
    sty $d017                   // 4: expansion off: every sprite may go to its next row
    lda stretch,x               // 4
    sta $d017                   // 4: on again before the line ends: these sprites stay
    lda yscroll,x               // 4
    bit $00                     // 3
    nop                         // 2
    nop                         // 2
    dec $d016                   // 6: open the side border
    sta $d011                   // 4: no bad line here
    inc $d016                   // 6
    inx                         // 2
    cpx #HEIGHT                 // 2
    bne line                    // 3
    .fill 3, NOP
finished:                       //! pal: line=114 hits>=100
                                //! picture: images/dysp-1.png cycles=8000000
                                //! picture: images/dysp-2.png cycles=8900000
    lda #0
    sta $d017
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    inc phase
    jsr move
    pla
    tay
    pla
    tax
    pla
    rti

move:                           // build the table for the next frame
    ldx #HEIGHT-1
    lda #$ff                    // hold every sprite on every line
!:  sta stretch,x
    dex
    bpl !-
    ldx #7
sprite:
    txa                         // each sprite is a little later in the wave
    asl
    asl
    asl
    asl
    clc
    adc phase
    tay
    lda sine,y
    sta heights,x
    tay
    lda #20                     // let go for 20 lines: rows 1-20 of the shape are shown
    sta $fc
!:  lda stretch,y
    and mask,x
    sta stretch,y
    iny
    dec $fc
    bne !-
    dex
    bpl sprite
    rts

phase:  .byte 0
mask:   .fill 8, 255 - (1 << i)
colors: .byte 1, 7, 13, 3, 5, 10, 4, 14
positions:
    .for (var i = 0; i < 8; i++) .byte <(i == 0 ? 488 : i*48-24), SPRY
shape:                          // first and last row empty: they are stretched
    .fill 3, 0
    .for (var i = 0; i < 19; i++) {
        .var w = 12 - abs(9 - i)
        .var v = 0
        .for (var x = 0; x < 24; x++) .eval v = v * 2 + (x >= 12 - w && x < 12 + w ? 1 : 0)
        .byte v >> 16, (v >> 8) & 255, v & 255
    }
    .fill 3, 0
    .align $100
yscroll:
    .fill HEIGHT, $18 | ((i + 6) & 7)
    .align $100
sine:   .fill 256, round(21 + 19*sin(toRadians(i*360/256)))
