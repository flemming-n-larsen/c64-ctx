// Explained in toolchains/remote.md: A small program to change from outside while it runs: a word in its own
// characters, a counter, and a color from the joystick in port 2
BasicUpstart2(start)
//! run: cycles=6000000

start:
    lda #0
    sta frames
    sta frames+1
    sta $d020
    sta $d021
    lda #$1c                    // characters at $3000
    sta $d018
    ldx #0
!:  lda #0
    .for (var i = 0; i < 4; i++) sta $0400 + i*250,x
    lda #WHITE
    .for (var i = 0; i < 4; i++) sta $d800 + i*250,x
    inx
    cpx #250
    bne !-
    ldx #39
    lda #1                      // one line of our own character
!:  sta $0400 + 12*40,x
    dex
    bpl !-
loop:
!:  lda $d012                   // once per frame
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=100
    inc frames
    bne !+
    inc frames+1
!:  lda $dc00                   // fire: red border
    and #16
    bne !+
    lda #RED
    sta $d020
!:  lda $d012
    cmp #100
    beq !-
    jmp loop
frames: .word 0

* = $3000
font:
    .fill 8, 0
    .byte %00111100, %01111110, %11100111, %11000011, %11000011, %11100111, %01111110, %00111100
font_end:
