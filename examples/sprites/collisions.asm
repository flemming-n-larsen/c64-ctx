// Explained in sprites/collisions.md: What $D01E and $D01F report in sixteen situations, and what they do not; tested.
// Balloons that were hit turn red. The VIC-II decides, pixel by pixel.
BasicUpstart2(start)

.const SCREEN  = $0400
.const CHARSET = $2000
.const HIT     = 10             // light red
.const FREE    = 13             // light green

* = $0810
start:
    sei
    ldx #0
!:  lda #0                      // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    ldx #79
!:  lda #1                      // rows 11-12: %01 on the left, %10 on the right
    cpx #20
    bcc left
    cpx #40
    bcc right
    cpx #60
    bcc left
right:
    lda #2
left:
    sta SCREEN + 11*40,x
    lda #8
    sta $d800 + 11*40,x
    dex
    bpl !-
    lda #$18                    // characters at $2000
    sta $d018
    lda #$18                    // multicolor on
    sta $d016
    lda #0
    sta $d020
    lda #6
    sta $d021
    lda #12                     // 01
    sta $d022
    lda #15                     // 10
    sta $d023
    ldx #7
!:  lda #BALLOON/64
    sta SCREEN + $3f8,x
    dex
    bpl !-
    ldx #16
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #$ff
    sta $d015

frame:
    lda #252
!:  cmp $d012
    bne !-
    lda $d01e                   // all balloons are drawn: who was hit?
    ora $d01f
    ldx #0
!:  lsr
    ldy #FREE
    bcc !+
    ldy #HIT
!:  pha
    tya
    sta $d027,x
    pla
    inx
    cpx #8
    bne !--
finished:                       //! pal: line=255 hits>=20
                                //! image: pal=3911fd72b0ec8a58
                                //! picture: images/collisions.png
    nop
    lda #252
!:  cmp $d012
    beq !-
    jmp frame

.var xs = List().add(60, 72, 130, 148, 210, 234, 80, 240)
.var ys = List().add(70, 78, 70,  86,  70,  70,  132, 132)
positions:
    .for (var i = 0; i < 8; i++) .byte <xs.get(i), ys.get(i)
    .byte 0

* = CHARSET
    .fill 8, 0
    .fill 8, %01010101
    .fill 8, %10101010
* = $3000
BALLOON:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
