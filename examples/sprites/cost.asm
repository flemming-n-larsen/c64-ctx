// Explained in sprites/cost.md: Cycles sprites take, also when hidden, and how to choose numbers and Y; tested.
// The same work three times. A light bar shows how long it takes.
BasicUpstart2(start)

.const LINES = 24               // work: this many PAL lines

* = $0810
start:
    sei
    lda #0
    sta $3fff                   // plain background
    sta $d020
    sta $d010
    sta $d021
    lda #$ff
    sta $d017                   // double height: 42 lines
    ldx #7
!:  lda #BALLOON/64
    sta $07f8,x
    lda #1
    sta $d027,x
    txa
    asl
    tay
    lda xs,x
    sta $d000,y
    dex
    bpl !-

frame:
!:  bit $d011
    bmi !-
    lda #46
    jsr line
    lda #$0b                    // no bad lines in this frame
    sta $d011
    lda #49
    jsr line
    lda #$1b
    sta $d011

    ldx #0                      // no sprites
    lda #70
    jsr bar
    ldx #%00001111              // sprites 0-3
    lda #120
    jsr bar
    ldx #%01010101              // sprites 0, 2, 4, 6
    lda #180
    jsr bar
    lda #252
    jsr line
finished:                       //! pal: line=252 hits>=20
                                //! picture: images/sprite-cost.png
    nop
!:  bit $d011
    bpl !-
    jmp frame

bar:                            // X = sprites, A = first line
    stx $d015
    sec
    sbc #1
    sta first
    .for (var i = 0; i < 8; i++) sta $d001 + 2*i
    lda first: #0
    jsr line
    .fill 23, NOP               // change the color at the end of the line
    lda #14
    sta $d021
    ldx #LINES
work:
    ldy #11                     // 2 + 11*5-1 + 7 = 62 cycles, almost a line
!:  dey
    bne !-
    nop
    dex
    bne work
    lda #0
    sta $d021
    sta $d015
    rts

line:
!:  cmp $d012
    bne !-
    rts

xs: .byte 50, 80, 110, 140, 170, 200, 230, 255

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
