// Explained in sprites/display.md: Show a sprite: data, pointer, position, colors, multicolor and double size; tested.
// The balloon in all four sizes. The top left corner is where X and Y say.
BasicUpstart2(start)

.const SCREEN = $0400

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                    // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    ldx #3
!:  lda #BALLOON/64             // all four show the same 64 bytes
    sta SCREEN + $3f8,x
    lda #1
    sta $d027,x
    dex
    bpl !-
    ldx #7
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #0
    sta $d010
    lda #%00001010              // double width: 1 and 3
    sta $d01d
    lda #%00001100              // double height: 2 and 3
    sta $d017
    lda #%00001111
    sta $d015

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=8cba32f78c2d92c0
                                //! picture: images/sprite-sizes.png
                                //! zoom: images/balloon-sizes.png from=images/sprite-sizes.png area=48,37,216,58 scale=4
    nop
!:  cmp $d012
    beq !-
    jmp frame

positions:
    .byte 48, 60, 88, 60, 152, 60, 192, 60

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
