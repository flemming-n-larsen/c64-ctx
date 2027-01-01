// Explained in display-modes/text-interlace.md: Two multicolor character sets in turn: 7 shades from 4 colors with 5 KB instead of 17.
// Two multicolor character sets in turn, the second one pixel to the right: 7 shades from 4 colors.
BasicUpstart2(start)
//! run: cycles=9000000

.const SCREEN = $0400
.const setA   = $2000
.const setB   = $2800
.const LEFT   = 12              // the window of 16 x 16 characters
.const ROW    = 4

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #BLACK
    sta $d020
    sta $d021                   // pair 00
    lda #BLUE
    sta $d022                   // pair 01
    lda #LIGHT_BLUE
    sta $d023                   // pair 10
    ldx #0
!:  lda #0                      // character 0 is empty: it is a corner of the picture
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #CYAN + 8               // pair 11: color 0 to 7. +8 makes the character multicolor
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #15
!:  .for (var y = 0; y < 16; y++) {
        txa
        ora #y*16
        sta SCREEN + (ROW + y)*40 + LEFT,x
    }
    dex
    bpl !-
    lda #$18                    // multicolor, XSCROLL 0
    sta $d016
    lda #$18                    // screen $0400, characters $2000
    sta $d018
    lda #251                    // below the picture
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=251 hits>=200
                                //! image: pal=b3fcc2af25c9bbd0,aa6755c611a12bbc
                                //! picture: images/text-interlace-1.png frame=1
                                //! picture: images/text-interlace-2.png frame=2
                                //! blend: images/text-interlace-eye.png from=images/text-interlace-1.png,images/text-interlace-2.png
    asl $d019
    lda $d018
    eor #%00000010              // characters $2000 <-> $2800
    sta $d018
    lda $d016
    eor #%00000001              // XSCROLL 0 <-> 1
    sta $d016
    jmp $ea81

// A ring with light from the upper left. Shade 0 to 6 is the sum of the two pictures, 0 to 3 in each
.function Shade(x, y) {
    .var dx = x - 64
    .var dy = y - 64
    .var d = sqrt(dx*dx + dy*dy)
    .var h = (d - 40) / 20
    .if (h <= -1 || h >= 1) .return 0
    .var up = sqrt(1 - h*h)
    .var light = 0.6*up - (0.5*dx + 0.6*dy)/d*h
    .return max(1, min(6, 1 + floor(light*6)))
}
.for (var f = 0; f < 2; f++) {
    * = f == 0 ? setA : setB
    .for (var i = 0; i < 256; i++) .for (var l = 0; l < 8; l++) {
        .var v = 0
        .for (var p = 0; p < 4; p++) {
            .var s = Shade(mod(i, 16)*8 + p*2 + f, floor(i/16)*8 + l)
            .eval v = v*4 + (f == 0 ? ceil(s/2) : floor(s/2))
        }
        .byte v
    }
}
