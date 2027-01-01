// Explained in sprites/display.md: Show a sprite: data, pointer, position, colors, multicolor and double size; tested.
// One shape in every sprite mode, and the order of sprites and background.
BasicUpstart2(start)

.const SCREEN = $0400
.const SHAPE  = $3000           // 64 bytes, on a 64 byte boundary in the bank

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                    // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #15
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #79
!:  lda #$a0                    // two rows of solid characters
    sta SCREEN + 13*40,x
    dex
    bpl !-

    ldx #7
!:  lda #SHAPE/64               // the pointers: last 8 bytes of the 1 KB screen
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    ldx #16                     // X and Y of all sprites, and bit 8 of X
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #7                      // shared colors: pixels 01 and 11
    sta $d025
    lda #2
    sta $d026
    lda #%00010010              // multicolor: sprites 1 and 4
    sta $d01c
    lda #%00010100              // double width: 2 and 4
    sta $d01d
    lda #%00011000              // double height: 3 and 4
    sta $d017
    lda #%01000000              // behind the characters: 6
    sta $d01b
    lda #$ff                    // on
    sta $d015

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=25b09d344086cfe9
                                //! picture: images/sprite-modes.png
                                //! zoom: images/sprite-modes-0.png from=images/sprite-modes.png area=48,45,24,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-1.png from=images/sprite-modes.png area=88,45,24,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-2.png from=images/sprite-modes.png area=128,45,48,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-4.png from=images/sprite-modes.png area=232,45,48,8 scale=8 grid=8x8
    nop
!:  cmp $d012
    beq !-
    jmp frame

.var xs = List().add(40, 80, 120, 184, 224, 60, 150, 162)
.var ys = List().add(60, 60, 60, 60, 60, 150, 150, 156)
positions:
    .for (var i = 0; i < 8; i++) .byte <xs.get(i), ys.get(i)
    .byte 0                     // $D010: no X above 255
colors: .byte 1, 3, 1, 1, 3, 13, 10, 5

* = SHAPE
    .fill 21, [%00011011, %00011011, %11110000]
    .byte 0
