// Explained in sprites/behind-text.md: A multicolor picture on the whole screen: 35 sprites behind ordinary text or a bitmap.
// Ordinary text with a large multicolor picture behind it: 7 wide sprites in 5 rows.
BasicUpstart2(start)
//! run: cycles=8000000

.const ROWS   = 5
.const TALL   = 42              // a sprite that is twice as high
.const FIRST  = 51              // first line of the picture
.const screen0 = $0400          // two screens with the same text, but with other sprite pointers
.const screen1 = $2c00
.const sprites = $2000          // 35 of them

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        lda text + p*$100,x
        .if (p == 3) cpx #$e8   // not over the sprite pointers
        .if (p == 3) bcs skip
        sta screen0 + p*$100,x
        sta screen1 + p*$100,x
    skip:
        lda #WHITE
        sta $d800 + p*$100,x
    }
    inx
    bne !-
    ldx #6
!:  lda #sprites/64             // row 0 and row 1
    clc
    adc column,x
    sta screen0 + $3f8,x
    adc #7
    sta screen1 + $3f8,x
    lda #DARK_GRAY
    sta $d027,x
    dex
    bpl !-
    .for (var i = 0; i < 7; i++) {
        lda #<(24 + i*48)
        sta $d000 + i*2
        lda #FIRST - 1
        sta $d001 + i*2
    }
    lda #%01100000              // sprite 5 and 6 are right of 255
    sta $d010
    lda #BLUE
    sta $d025
    lda #BROWN
    sta $d026
    lda #$7f
    sta $d015                   // 7 sprites
    sta $d017                   // twice as high
    sta $d01d                   // twice as wide
    sta $d01c                   // multicolor
    sta $d01b                   // behind the text
    sta $dc0d                   // CIA interrupts off
    lda $dc0d
    lda #$35
    sta $01                     // no KERNAL: interrupts come straight to the program
    lda #$15                    // screen $0400, capital letters
    sta $d018
    lda #<after_start
    sta $fffe
    lda #>after_start
    sta $ffff
    lda #FIRST + 3
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $5000,x
    jmp main

.function Y(row) .return FIRST - 1 + row*TALL
.macro Heights(row) {
    lda #Y(row)
    .for (var i = 0; i < 7; i++) sta $d001 + i*2
}
.macro Pointers(screen, row) {
    ldx #sprites/64 + row*7
    .for (var i = 0; i < 7; i++) {
        stx screen + $3f8 + i
        inx
    }
}
.macro Next(line, routine) {
    lda #<line
    sta $d012
    lda #line > 255 ? $9b : $1b // bit 8 of the line
    sta $d011
    lda #<routine
    sta $fffe
    lda #>routine
    sta $ffff
    asl $d019
    pla
    tax
    pla
    rti
}
// On the last line of a row: show the other screen, and with it the pointers of the next row.
// Then the hidden screen gets the pointers for the row after that, and last come the heights:
// they must not change before the next row has started.
.macro Row(row, show, hidden, later) {
    pha
    lda #show == screen0 ? $15 : $b5
change:
    sta $d018
    txa
    pha
    Pointers(hidden, later)
    Heights(row == 3 ? 0 : row + 2)
}

after_start:                    // line 54: row 0 is on its way
    pha
    txa
    pha
    Heights(1)
    Next(Y(1), row0)
row0:                           //! pal: line=92 cycle=18-20 hits>=100
    Row(0, screen1, screen0, 2)
ready0:                         //! pal: line=94 hits>=100
    Next(Y(2), row1)
row1:
    Row(1, screen0, screen1, 3)
    Next(Y(3), row2)
row2:
    Row(2, screen1, screen0, 4)
    Next(Y(4), row3)
row3:
    Row(3, screen0, screen1, 1)
ready3:                         //! pal: line=220-221 hits>=100
    Next(262, below)
below:                          // the last row has ended: the pointers of row 0 again
                                //! image: pal=05a565b3c6f637bd
                                //! picture: images/behind-text.png
    pha
    txa
    pha
    Pointers(screen0, 0)
    Next(FIRST + 3, after_start)

column: .fill 7, i

// The picture: 84 x 105 dots of 4 x 2 pixels. 0 background, 1 blue, 2 dark gray, 3 brown
.function Dot(x, y) {
    .var far = 62 + 7*sin(x/7) + 4*sin(x/3 + 1)
    .var near = 84 + 6*sin(x/11 + 2) + 2*sin(x/4)
    .if (y > near) .return 3
    .if (y > far) .return 1
    .var mx = (x - 58)*2
    .var my = y - 26
    .if (mx*mx + my*my < 400) {
        .if ((mx + 7)*(mx + 7) + (my + 6)*(my + 6) < 26 || (mx - 6)*(mx - 6) + (my - 7)*(my - 7) < 17) .return 1
        .return 2
    }
    .return mod(x*31 + y*17 + x*y, 97) == 5 ? 2 : 0
}
.encoding "screencode_upper"
text:
.for (var i = 0; i < 25; i++) {
    .if (mod(i, 6) == 1) .text "  THIS IS ORDINARY TEXT: 40 X 25 WHITE  "
    else .if (mod(i, 6) == 2) .text "  LETTERS, ONE COLOR FOR EACH CELL.     "
    else .if (mod(i, 6) == 3) .text "  THE PICTURE BEHIND IT IS 35 SPRITES,  "
    else .if (mod(i, 6) == 4) .text "  AND THE PROGRAM CAN WRITE ON IT.      "
    else .fill 40, $20
}
.fill 24, $20
* = sprites
.for (var s = 0; s < 35; s++) {
    .for (var l = 0; l < 21; l++) .for (var b = 0; b < 3; b++) {
        .var v = 0
        .for (var p = 0; p < 4; p++) .eval v = v*4 + Dot(mod(s, 7)*12 + b*4 + p, floor(s/7)*21 + l)
        .byte v
    }
    .byte 0
}
