// Explained in colors/palette.md: The 16 C64 colors with names, luma level, and RGB values: Colodore and the older pepto palette.
// Sixteen bars, colors 0-15.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
start:
    sei
    lda #$0b
    sta $d020
    sta $d021
    ldx #39
row:
    txa                         // two columns per color
    lsr
    ldy #$a0                    // solid block
    cpx #32
    bcc !+
    ldy #$20
!:  .for (var r = 0; r < 25; r++) sta $d800 + r*40,x
    tya
    .for (var r = 0; r < 25; r++) sta $0400 + r*40,x
    dex
    bmi frame
    jmp row
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=467d7c379e37beb5
                                //! picture: images/palette.png
                                //! zoom: images/color-0.png from=images/palette.png area=32,40,16,16 scale=1
                                //! zoom: images/color-1.png from=images/palette.png area=48,40,16,16 scale=1
                                //! zoom: images/color-2.png from=images/palette.png area=64,40,16,16 scale=1
                                //! zoom: images/color-3.png from=images/palette.png area=80,40,16,16 scale=1
                                //! zoom: images/color-4.png from=images/palette.png area=96,40,16,16 scale=1
                                //! zoom: images/color-5.png from=images/palette.png area=112,40,16,16 scale=1
                                //! zoom: images/color-6.png from=images/palette.png area=128,40,16,16 scale=1
                                //! zoom: images/color-7.png from=images/palette.png area=144,40,16,16 scale=1
                                //! zoom: images/color-8.png from=images/palette.png area=160,40,16,16 scale=1
                                //! zoom: images/color-9.png from=images/palette.png area=176,40,16,16 scale=1
                                //! zoom: images/color-a.png from=images/palette.png area=192,40,16,16 scale=1
                                //! zoom: images/color-b.png from=images/palette.png area=208,40,16,16 scale=1
                                //! zoom: images/color-c.png from=images/palette.png area=224,40,16,16 scale=1
                                //! zoom: images/color-d.png from=images/palette.png area=240,40,16,16 scale=1
                                //! zoom: images/color-e.png from=images/palette.png area=256,40,16,16 scale=1
                                //! zoom: images/color-f.png from=images/palette.png area=272,40,16,16 scale=1
    nop
!:  lda $d012
    cmp #252
    beq !-
    jmp frame
