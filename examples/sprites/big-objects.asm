// Explained in sprites/big-objects.md: One large object from many sprites, reused row by row without a gap; tested.
// One big balloon, 96 x 84 pixels, made of 4 x 4 sprites from only four hardware sprites.
// It swings over a screen of dots. Half of the time a grid shows the sprites (PAL).
BasicUpstart2(start)
//! run: cycles=8000000

.const TOP  = 80                // sprite Y of the first row; no seam may be a bad line
.const ROWS = 4
.const LAST = 251               // below the picture
.const ptr  = $10               // 16 image pointers, zero page to save cycles

// The balloon, drawn with formulas. Returns 1 for a pixel of the balloon.
.function dot(x, y) {
    .var dx = abs(x - 47.5)
    .var r  = sqrt(pow(dx, 2) + pow(y - 32.5, 2))
    .if (y > 73) .return dx < 8 && y < 83 && !(y == 76) ? 1 : 0             // basket
    .if (y > 64) .return abs(dx - 8.5 + (y - 64)*0.15) < 1 ? 1 : 0          // ropes
    .if (r > 32.5 && (y < 48 || dx > 28.5 - (y - 48)*1.17)) .return 0       // outside
    .var u = (x - 47.5)/0.28 + 65                                           // the C= sign, 130 x 122 units:
    .var v = abs(y - 31.5)/0.28                                             // u from its left edge, v from its middle
    .var c = sqrt(pow(u - 61, 2) + pow(v, 2))
    .if (c > 32 && c < 61 && u < 78) .return 0                              // the C
    .if (u >= 78 && v > 3 && v < 27 && u < 103 + v) .return 0               // two flags, longest at the outside
    .var w = y < 48 ? sqrt(max(0, 1056 - pow(y - 32.5, 2))) : 28.5 - (y - 48)*1.17
    .if (abs(dx - w*0.75) < 0.5) .return 0                                  // seams in the cloth
    .return 1
}
// The grid: dots along the left and upper edge of every sprite, and around the whole object
.function net(x, y) {
    .var column = mod(x, 24) == 0 || x == 95
    .var line   = mod(y, 21) == 0 || y == 83
    .return (column && mod(y, 2) == 0) || (line && mod(x, 2) == 0) ? 1 : 0
}
.function part(col, row, i, grid) {  // byte i of the sprite in this column and row
    .var x = col*24 + mod(i, 3)*8
    .var y = row*21 + floor(i/3)
    .var b = 0
    .for (var p = 0; p < 8; p++) .eval b = b*2 + mod(dot(x + p, y) + grid*net(x + p, y), 2)
    .return b
}

* = $0810
start:
    sei
    lda #$35                    // own interrupt vector: a faster start
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #0
!:  lda #'.'                    // a screen full of dots
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #11
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    stx $d020
    stx $d021
    stx $d010
    stx $d017
    stx $d01b
    stx $d01c
    stx $d01d
    ldx #3
!:  lda #7
    sta $d027,x
    lda #TOP
    dex
    bpl !-
    lda #%00001111
    sta $d015
    jsr below
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *
nmi:
    rti

// Runs on the last line before a row. The pointers must be changed on exactly this line,
// after the four sprites have been read (cycle 2) and before they are read again (cycle 58).
.macro seam(row, next) {
    pha
    .for (var c = 0; c < 4; c++) {
        lda ptr + row*4 + c
        sta $07f8 + c
    }
    .fill 12, NOP               // now the VIC-II has started the new row
    lda #TOP + (row + 1)*21     // Y for the row after it
    .if (row < ROWS - 1) {
        .for (var c = 0; c < 4; c++) sta $d001 + c*2
        sta $d012
        lda #<next
        sta $fffe
        lda #>next
        sta $ffff
    } else {
        lda #LAST
        sta $d012
        lda #<bottom
        sta $fffe
        lda #>bottom
        sta $ffff
    }
    asl $d019
    pla
    rti
}
seam0: seam(0, seam1)           // line TOP, just before the first row//! pal: line=80 hits>=100
seam1: seam(1, seam2)           //! pal: line=101 hits>=100
seam2: seam(2, seam3)           //! pal: line=122 hits>=100
seam3: seam(3, 0)               //! pal: line=143 hits>=100

bottom:
    pha
    txa
    pha
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/big-object-1.png cycles=4500000
                                //! picture: images/big-object-2.png cycles=6000000
                                //! zoom: images/big-object-1-zoom.png from=images/big-object-1.png area=195,58,112,96 scale=3
                                //! zoom: images/big-object-2-zoom.png from=images/big-object-2.png area=72,58,112,96 scale=3
    inc angle
    jsr below
    asl $d019
    pla
    tax
    pla
    rti

below:                          // image pointers, X of all rows, and Y of the first
    lda angle                   // 128 frames without the grid, 128 with it
    and #$80
    lsr
    lsr
    lsr                         // 0 or 16
    ora #PARTS/64
    ldx #0
!:  sta ptr,x
    clc
    adc #1
    inx
    cpx #16
    bne !-
    ldx angle
    lda sine,x
    .for (var c = 0; c < 4; c++) {
        sta $d000 + c*2
        .if (c < 3) {
            clc
            adc #24
        }
    }
    lda #TOP
    .for (var c = 0; c < 4; c++) sta $d001 + c*2
    sta $d012
    lda #<seam0
    sta $fffe
    lda #>seam0
    sta $ffff
    rts

angle:  .byte 0
    .align $100
sine:   .fill 256, round(104 + 76*sin(toRadians(i*360/256)))

* = $3000                       // PARTS/64 = $C0: bit 4 is free for the grid
PARTS:
.for (var grid = 0; grid < 2; grid++) {
    .for (var row = 0; row < ROWS; row++) {
        .for (var col = 0; col < 4; col++) {
            .fill 63, part(col, row, i, grid)
            .byte 0
        }
    }
}
