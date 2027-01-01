// Explained in concepts/screen-geometry.md: Where the picture and the borders are, in raster lines and sprite coordinates; tested.
// Where the picture starts and ends, shown with sprites.
BasicUpstart2(start)
//! run: cycles=15000000

.const D011 = $1b               // $13: 24 rows
.const D016 = $08               // $00: 38 columns

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0
!:  lda #$a0                    // screen full of solid characters
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    lda #$ff                    // sprite: solid block
    sta $3000,x
    inx
    bne !-
    lda #D011
    sta $d011
    lda #D016
    sta $d016
    ldx #15
!:  lda pos,x
    sta $d000,x
    dex
    bpl !-
    lda msb
    sta $d010
    ldx #7
!:  lda #$c0
    sta $07f8,x
    lda cols,x
    sta $d027,x
    dex
    bpl !-
    lda #$ff
    sta $d015
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=500
                                //! image: pal=1ee4cb1db704dda9
                                //! picture: images/screen-geometry.png
    nop
!:  cmp $d012
    beq !-
    jmp frame
// Four sprites in the corners, and four that show one column or one line
.var xs = List().add(24, 320, 24, 320, 1, 343, 100, 200)
.var ys = List().add(50, 50, 229, 229, 100, 100, 30, 249)
pos: .for (var i = 0; i < 8; i++) .byte xs.get(i) & 255, ys.get(i)
.var m = 0
.for (var i = 0; i < 8; i++) .eval m = m | (xs.get(i) >> 8) << i
msb: .byte m
cols: .byte 2, 5, 6, 7, 8, 10, 13, 4
