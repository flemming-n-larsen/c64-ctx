// Explained in sprites/priority.md: Which sprite pixel is seen: sprite order, $D01B, multicolor backgrounds; tested.
// Which sprite pixels are seen: in front of and behind two kinds of characters.
BasicUpstart2(start)

.const SCREEN  = $0400
.const CHARSET = $2000
.const SHAPE   = $3000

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
!:  lda #1                      // rows 2-3: hires characters
    sta SCREEN + 2*40,x
    lda #5
    sta $d800 + 2*40,x
    lda #2                      // rows 7-8: multicolor characters
    sta SCREEN + 7*40,x
    lda #8 + 2
    sta $d800 + 7*40,x
    dex
    bpl !-
    lda #$18                    // characters at $2000
    sta $d018
    lda #$18                    // multicolor on
    sta $d016
    lda #0
    sta $d020
    lda #6                      // 00
    sta $d021
    lda #12                     // 01
    sta $d022
    lda #15                     // 10
    sta $d023

    ldx #5
!:  lda #SHAPE/64
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    ldx #11
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #0
    sta $d010
    lda #%00100110              // behind: 1, 2 and 5
    sta $d01b
    lda #%00111111
    sta $d015

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=1294a379b97c31cb
                                //! picture: images/sprite-priority.png
                                //! zoom: images/sprite-priority-0.png from=images/sprite-priority.png area=48,43,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-1.png from=images/sprite-priority.png area=96,43,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-2.png from=images/sprite-priority.png area=144,43,48,40 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-3.png from=images/sprite-priority.png area=48,83,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-4.png from=images/sprite-priority.png area=96,83,40,32 scale=6 grid=8x8
    nop
!:  cmp $d012
    beq !-
    jmp frame

colors: .byte 1, 1, 10, 7, 1, 1
positions:
    .byte 48, 64,  96, 64       // sprite 0 in front, sprite 1 behind
    .byte 144, 64, 156, 68      // sprite 2 behind, sprite 3 in front
    .byte 48, 104, 96, 104      // sprite 4 in front, sprite 5 behind

* = CHARSET
    .fill 8, 0
    .fill 8, %11110000
    .fill 8, %00011011
* = SHAPE
    .fill 63, $ff
    .byte 0
