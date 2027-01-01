// Explained in display-modes/interlace.md: Two multicolor pictures in turn, half a pixel apart: 320 wide steps for almost no CPU time.
// MCI: two multicolor pictures, one per frame, the second one hires pixel to the right.
.const SHADES = 7                   // 4 grays in the picture, 3 more between them

BasicUpstart2(start)
//! run: cycles=9000000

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
    ldx #0                          // pair 11: light gray, the same for both pictures
    lda #15
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    lda #0
    sta $d020
    sta $d021                       // pair 00: black
    lda #$3b                        // bitmap
    sta $d011
    lda #$18                        // multicolor, XSCROLL 0
    sta $d016
    lda #$08                        // screen +$0000, bitmap +$2000
    sta $d018
    lda #$c6                        // bank $4000
    sta $dd00
    lda #251                        // below the picture
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=251 hits>=200
                                //! image: pal=f99019c8f4e3831b,caeab949b13fb82b
                                //! picture: images/mci-1.png frame=1
                                //! picture: images/mci-2.png frame=2
                                //! blend: images/mci-eye.png from=images/mci-1.png,images/mci-2.png
                                //! zoom: images/mci-zoom-1.png from=images/mci-1.png area=104,35,40,40 scale=8 grid=8x8
                                //! zoom: images/mci-zoom-2.png from=images/mci-2.png area=104,35,40,40 scale=8 grid=8x8
                                //! zoom: images/mci-zoom-eye.png from=images/mci-eye.png area=104,35,40,40 scale=8 grid=8x8
    asl $d019
    lda $dd00
    eor #%00000010                  // bank $4000 <-> $c000
    sta $dd00
    lda $d016
    eor #%00000001                  // XSCROLL 0 <-> 1
    sta $d016
    jmp $ea81

// A lit ball, calculated in 320 x 200. Shade 0-6 is the sum of the two pictures: 0-3 in each.
.function shade(x, y) {
    .var dx = (x - 160) / 90
    .var dy = (y - 100) / 90
    .var d = dx*dx + dy*dy
    .if (d >= 1) .return 0
    .var light = -0.45*dx - 0.55*dy + 0.7*sqrt(1 - d)
    .return max(1, min(SHADES - 1, 1 + floor(light * 5.6)))
}
.function bits(f, col, y) {
    .var v = 0
    .for (var p = 0; p < 4; p++) {
        .var s = shade(col*8 + p*2 + f, y)
        .eval v = v*4 + (f == 0 ? ceil(s / 2) : floor(s / 2))
    }
    .return v
}
.for (var f = 0; f < 2; f++) {
    .var bank = f == 0 ? $4000 : $c000
    * = bank
    .fill 1000, $bc                 // pair 01: dark gray, pair 10: medium gray
    * = bank + $2000
    .for (var i = 0; i < 1000; i++) .for (var l = 0; l < 8; l++) {
        .byte bits(f, mod(i, 40), floor(i / 40)*8 + l)
    }
}
