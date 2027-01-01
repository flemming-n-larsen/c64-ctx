// Explained in examples/kickassembler-sprite.md: The smallest Kick Assembler program that shows a sprite; tested.
// The smallest program that shows a sprite: the balloon from the Commodore 64 manual.
BasicUpstart2(start)

* = $0810
start:
    lda #BALLOON/64             // which 64 bytes to show
    sta $07f8
    lda #100
    sta $d000                   // X
    sta $d001                   // Y
    lda #0
    sta $d010                   // bit 8 of X
    lda #1
    sta $d027                   // color
    sta $d015                   // sprite 0 on
finished:
    lda #200                    // the picture is complete below line 200
!:  cmp $d012
    bne !-
shown:                          //! pal: line=200 hits>=20
                                //! image: pal=b83f65919cfb19cb
                                //! picture: images/first-sprite.png
                                //! zoom: images/balloon.png from=images/first-sprite.png area=108,85,24,21 scale=8
    jsr $ffe4                   // wait for a key
    beq finished
    lda #0
    sta $d015                   // sprite 0 off
    rts                         // back to BASIC

.align 64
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
