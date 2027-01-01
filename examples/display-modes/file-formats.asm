// Explained in display-modes/file-formats.md: Picture files: Koala, Art Studio, FLI and more with sizes and offsets, and a Koala viewer.
// Shows a picture in Koala format: the file is loaded to $6000, its usual place.
BasicUpstart2(start)
//! run: cycles=5000000

.const FILE   = $6000                   // the file without its two-byte load address
.const BITMAP = FILE                    // 8000 bytes
.const CODES  = FILE + 8000             // 1000 bytes: colors of the pairs 01 and 10
.const COLORS = FILE + 9000             // 1000 bytes: color of the pair 11
.const BACK   = FILE + 10000            // 1 byte: color of the pair 00
.const SCREEN = $5c00

* = $0810
start:
    sei
    lda #$0b                            // display off while copying
    sta $d011
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        .var o = p == 3 ? 744 : p*256   // 1000 bytes: not one more
        lda CODES + o,x
        sta SCREEN + o,x
        lda COLORS + o,x
        sta $d800 + o,x
    }
    inx
    bne !-
    lda BACK
    sta $d021
    lda #0
    sta $d020
    lda #$02                            // VIC bank $4000-$7FFF: the bitmap stays where it is
    sta $dd00
    lda #((SCREEN - $4000) >> 6) | $08  // screen $5C00, bitmap $6000
    sta $d018
    lda #$18                            // multicolor
    sta $d016
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    lda #$3b                            // bitmap on
    sta $d011
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    lda #250
!:  cmp $d012
    bne !-
finished:                       //! pal: line=250 hits>=1
                                //! image: pal=9d8ac05c556c8823
                                //! picture: images/koala.png
    nop
    jmp *

// Instead of a file: a drawing in the same format. For a real file, load it with
// .import c64 "picture.kla" at this place.
.function balloon(x, y) {               // the balloon of the page big-objects.md
    .var dx = abs(x - 47.5)
    .var r  = sqrt(pow(dx, 2) + pow(y - 32.5, 2))
    .if (y > 73) .return dx < 8 && y < 83 && (y < 75.5 || y > 76.5) ? 1 : 0
    .if (y > 64) .return abs(dx - 8.5 + (y - 64)*0.15) < 0.7 ? 1 : 0
    .if (r > 32.5 && (y < 48 || dx > 28.5 - (y - 48)*1.17)) .return 0
    .var u = (x - 47.5)/0.28 + 65
    .var v = abs(y - 31.5)/0.28
    .var c = sqrt(pow(u - 61, 2) + pow(v, 2))
    .if (c > 32 && c < 61 && u < 78) .return 0
    .if (u >= 78 && v > 3 && v < 27 && u < 103 + v) .return 0
    .return 1
}

.function pair(x, y) {                  // x 0-159, y 0-199: the two bits of a pixel
    .if (y >= 176 + 6*sin(x/18)) .return 3                              // ground
    .var u = (x*2 + 1 - 160)/1.9 + 47.5
    .var v = (y - 12)/1.9
    .if (balloon(u, v) == 1) .return u - v*0.4 + mod(x + y, 2)*9 < 48 ? 1 : 2   // light, shadow
    .return 0                                                           // sky
}
* = FILE
.for (var row = 0; row < 25; row++) {
    .for (var col = 0; col < 40; col++) {
        .for (var l = 0; l < 8; l++) {
            .var b = 0
            .for (var p = 0; p < 4; p++) .eval b = b*4 + pair(col*4 + p, row*8 + l)
            .byte b
        }
    }
}
.fill 1000, $78                         // 01 = yellow, 10 = orange
.fill 1000, 5                           // 11 = green
.byte 6                                 // 00 = blue
