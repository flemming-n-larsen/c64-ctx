// Explained in graphics/screen-modes.md: All eight ECM/BMM/MCM combinations in one tested program: bits, memory and color sources.
// The same bytes in all eight mode combinations, one band of three rows each.
BasicUpstart2(start)
//! run: cycles=15000000

.const SCREEN = $0400
.const DATA   = $2000           // character set and bitmap at the same address

* = $0810
start:
    sei
    lda #11
    sta $d020
    lda #6                      // blue, green, purple, gray: four backgrounds
    sta $d021
    lda #5
    sta $d022
    lda #4
    sta $d023
    lda #12
    sta $d024
    lda #$18                    // screen $0400, characters and bitmap $2000
    sta $d018
    ldx #39
fill:
    ldy cells,x
    lda colors,x
    .for (var r = 0; r < 25; r++) sta $d800 + r*40,x
    tya
    .for (var r = 0; r < 25; r++) sta SCREEN + r*40,x
    dex
    bmi frame
    jmp fill

frame:
    ldx #0
band:
    lda lines,x                 // the line above the band
    ldy control1,x
!:  cmp $d012
    bne !-
    lda control2,x
    pha
    pla
    jsr wait                    // the writes land in the border at the right
    sty $d011
    sta $d016
    inx
    cpx #9
    bne band
finished:                       //! pal: line=243 hits>=500
                                //! image: pal=d30785dc2a5963be
                                //! picture: images/screen-modes.png
                                //! zoom: images/screen-modes-0.png from=images/screen-modes.png area=144,35,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-1.png from=images/screen-modes.png area=144,59,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-2.png from=images/screen-modes.png area=144,83,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-3.png from=images/screen-modes.png area=144,107,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-4.png from=images/screen-modes.png area=144,131,16,8 scale=12 grid=8x8
    jmp frame

wait:
    pha
    pla
    pha
    pla
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rts

// Bands 0-7: bit 2 = ECM, bit 1 = BMM, bit 0 = MCM. Entry 8 ends the last band.
lines:    .fill 9, 50 + i*24
control1: .fill 8, $1b | ((i >> 2) & 1) << 6 | ((i >> 1) & 1) << 5
          .byte $1b
control2: .fill 8, $08 | (i & 1) << 4
          .byte $08
cells:    .fill 40, List().add($25, $78, $a3, $f9).get(floor(i / 10))
colors:   .fill 40, mod(floor(i / 5), 2) == 0 ? 1 : 10

* = DATA
.fill 8000, List().add(%00011011, %00011011, %00011011, %00011011, %11110000, %11110000, %10101010, %00000000).get(i & 7)
