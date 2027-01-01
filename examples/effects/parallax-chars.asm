// Explained in effects/parallax-chars.md: A background that moves at half speed inside its 16 characters, behind a level that scrolls.
BasicUpstart2(start)
//! run: cycles=25000000

.const SCREEN  = $0400
.const CHARSET = $2000          // characters 0 to 15 are the background, 4 x 4
.const SHIFTED = $3000          // the background in its 16 places
.const LEVEL   = $4000
.const WIDTH   = 64             // the level repeats after 64 characters
.const camera  = $f8            // pixels: two bytes, always even
.const shift   = $fa

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    jsr prepare

// ---- one round per frame ----
loop:
    lda #252                    // below the picture
!:  cmp $d012
    bne !-
below:                          //! pal: line=252 hits>=500
                                //! picture: images/parallax-chars-early.png cycles=6000000
    lda camera                  // 38 columns, multicolor, XSCROLL = 7 - camera & 7
    and #7
    eor #%00010111
    sta $d016
    jsr background
backed:                         //! pal: line=268-269 hits>=500
    lda camera                  // the same character as before: nothing to draw
    and #7
    bne !+
    jsr drawlevel
drawn:                          //! pal: line=119-124 hits>=100
    nop
!:  lda camera                  // stand still after 500 frames
    cmp #<1000
    lda camera+1
    sbc #>1000
    bcs still
    lda camera
    clc
    adc #2
    sta camera
    bcc loop
    inc camera+1
    jmp loop
still:                          //! image: pal=c42bf6a5f9c14315
                                //! picture: images/parallax-chars.png
    jmp loop

// The level moves camera pixels to the left and takes its characters along. To stay behind, the
// background must move to the right inside the characters: by half of it, in steps of 2 pixels
background:
    lda camera+1
    lsr
    lda camera
    ror
    clc
    adc #1                      // camera / 2, rounded up to an even number
    lsr
    and #15                     // the pattern repeats after 32 pixels = 16 steps
    tax
    .for (var i = 0; i < 128; i++) {
        lda SHIFTED + i * 16,x
        sta CHARSET + i
    }
    rts

// The upper half first: it must be ready before the beam is there
drawlevel:
    lda camera+1
    sta shift
    lda camera
    .for (var i = 0; i < 3; i++) {
        lsr shift
        ror
    }
    and #WIDTH - 1
    sta shift
    Rows(0, 13)
half:                           //! pal: line=37-40 hits>=100
    Rows(13, 25)
    rts
.macro Rows(first, end) {
    ldx shift
    ldy #0
!:  .for (var r = first; r < end; r++) {
        lda LEVEL + r * (WIDTH + 40),x
        sta SCREEN + r * 40,y
    }
    inx
    iny
    cpy #40
    bne !-
}

prepare: {
    lda #0
    sta camera
    sta camera+1
    sta $d020
    sta $d021
    lda #6                      // the background: blue
    sta $d022
    lda #9                      // the level: brown and yellow
    sta $d023
    ldx #0
    lda #8 + 7
!:  .for (var i = 0; i < 4; i++) sta $d800 + i * 250,x
    inx
    bne !-
    lda #$18
    sta $d018
    lda #$1b
    sta $d011
    rts
}

// ---- data: a pattern of 32 x 32 pixels, 16 double-wide ones in a line ----
.function Pattern(x, y) {       // 0 or 1
    .var d = abs(mod(x, 16) - 7.5) * 2 + abs(y - 15.5)
    .return (d > 9 && d < 15) || d < 4 || d > 26 ? 1 : 0
}
* = SHIFTED
    .for (var c = 0; c < 16; c++) .for (var l = 0; l < 8; l++) .for (var s = 0; s < 16; s++) {
        .var byte = 0
        .for (var i = 0; i < 4; i++) .eval byte = byte * 4 + Pattern(mod(c, 4) * 4 + i - s + 16, floor(c / 4) * 8 + l)
        .byte byte
    }

// A wall of bricks, a pillar and its top, 2 x 2 characters each. 2 = brown, 3 = yellow
.function Solid(kind, x, y) {
    .if (kind == 0) .return y == 7 || y == 15 || (y < 8 ? x == 7 : x == 3) ? 0 : (y == 0 || y == 8 ? 3 : 2)
    .if (kind == 1) .return x == 0 || x == 7 ? 0 : (x == 2 ? 3 : 2)
    .return y == 15 ? 0 : (y < 2 ? 3 : 2)
}
* = CHARSET + 128
    .for (var k = 0; k < 3; k++) .for (var c = 0; c < 4; c++) .for (var l = 0; l < 8; l++) {
        .var byte = 0
        .for (var i = 0; i < 4; i++) .eval byte = byte * 4 + Solid(k, mod(c, 2) * 4 + i, floor(c / 2) * 8 + l)
        .byte byte
    }
.function Cell(x, y) {          // a character of the level
    .var part = mod(x, 2) + mod(y + 1, 2) * 2
    .if (y >= 21) .return 16 + part
    .if (mod(x, 16) >= 6 && mod(x, 16) < 8 && y >= 13) .return 20 + part
    .if (y >= 11 && y < 13 && mod(x, 16) >= 2 && mod(x, 16) < 12) .return 24 + part
    .if (y >= 3 && y < 5 && mod(x, 32) >= 18 && mod(x, 32) < 28) .return 16 + part
    .return mod(x, 4) + mod(y, 4) * 4
}
* = LEVEL
    .for (var y = 0; y < 25; y++) .for (var x = 0; x < WIDTH + 40; x++) .byte Cell(mod(x, WIDTH), y)
