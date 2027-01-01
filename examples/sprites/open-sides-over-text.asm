// Explained in sprites/open-sides-over-text.md: Sprites over text and through open side borders at the same time: at most four; tested.
// A giant balloon flies over a normal text screen and out through the side borders.
// Four sprites, 1-4, with double width. Bad lines and text are as usual (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const ROWS  = 7
.const SPRY  = 72                       // the balloon is seen on lines 73-219
.const LINE  = 60                       // irq1; stable point two lines later
.const DELAY = 630
.const PTR   = $80                      // images from $2000
.const late  = $20                      // sprite that stays black on its first line

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), NOP
}

* = $4000
start:
    sei
    lda #$35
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
!:  .for (var p = 0; p < 4; p++) {
        .var o = p == 3 ? 744 : p*256
        lda text + o,x
        sta $0400 + o,x
        lda #12
        sta $d800 + o,x
    }
    inx
    bne !-
    stx $3fff                           // shown where the borders are open
    stx $d021
    stx $d017
    stx $d01b
    stx $d01c
    lda #6
    sta $d020
    lda #%00011110                      // sprites 1-4, not 0
    sta $d015
    sta $d01d
    lda #$1b
    sta $d011
    jsr newframe
    lda #1
    sta $d01a
    asl $d019
    cli
main:                                   // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $c800,x
    jmp main
nmi:
    rti

newframe:                               // positions, first row, next interrupt
    inc angle
    ldx angle
    .for (var c = 0; c < 4; c++) {
        lda xlow + c*256,x
        sta $d002 + c*2
        lda #PTR + c
        sta $07f9 + c
        lda #SPRY
        sta $d003 + c*2
        lda #7
        sta $d028 + c
    }
    lda xhigh,x
    sta $d010
    ldy right,x
    sty late
    lda #0
    sta $d027,y
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    rts

    .align $100
irq1:
    pha
    txa
    pha
    tya
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:
    wait(DELAY)
    lda #0                              // 38 columns
    ldx #8                              // 40 columns
    ldy #0
open:                           //! pal: line=72 cycle=52 hits>=100
    sta $d016                           // the write must come in cycle 56 of every line
    .for (var v = 0; v < ROWS*21; v++) {
        .var line = SPRY + 1 + v
        .var r = mod(v, 21)
        .var next = floor(v/21) + 1
        .var n = 44
        stx $d016
        .if ((line & 7) == 3) {         // bad line: 9 cycles, one more than STX and STA take
            sta $d016,y
        } else {                        // 52 cycles
            .if (v == 0) {
                ldy late                // the beam has not reached that sprite yet
                lda #7
                sta $d027,y
                ldy #0
                lda #0
                .eval n -= 14
            }
            .if (next < ROWS && r == 20) {      // last line of a row: new pointers
                .for (var c = 0; c < 4; c++) {
                    lda #PTR + next*4 + c
                    sta $07f9 + c
                }
                lda #0
                .eval n -= 26
            }
            .if (next < ROWS && (r == 4 || (r == 5 && ((line - 1) & 7) == 3))) {
                lda #SPRY + next*21     // Y of the next row
                .for (var c = 0; c < 4; c++) sta $d003 + c*2
                lda #0
                .eval n -= 20
            }
            wait(n)
            sta $d016
        }
    }
    stx $d016
balloon1:                       //! pal: line=219 cycle=60 hits>=100
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    lda #249
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti

bottom:                                 // open the bottom and top border too
    pha
    txa
    pha
    tya
    pha
    lda #$13
    sta $d011
    jsr newframe
    lda #252
!:  cmp $d012
    bne !-
    lda #$1b
    sta $d011
    asl $d019
finished:                       //! picture: images/open-sides-1.png cycles=6700000
                                //! picture: images/open-sides-2.png cycles=8500000
                                //! picture: images/open-sides-3.png cycles=4100000
    pla
    tay
    pla
    tax
    pla
    rti

angle:  .byte 0
    .encoding "screencode_upper"
text:
.for (var r = 0; r < 25; r++) {
    .if (mod(r, 2) == 1) .text "A NORMAL TEXT SCREEN. OPEN SIDE BORDERS "
    else .fill 40, $20
}
    .align $100
.function xpos(i, c) {                  // from 100 pixels left of 0 to 270; a line has 504 places
    .return mod(round(85 + 185*sin(toRadians(i*360/256))) + c*48 + 504, 504)
}
xlow:   .for (var c = 0; c < 4; c++) .fill 256, <xpos(i, c)
right:                                  // 8 = none: $D02F is not used
.for (var i = 0; i < 256; i++) {
    .var b = 8
    .for (var c = 0; c < 4; c++) .if (xpos(i, c) >= 355 && xpos(i, c) < 379) .eval b = c + 1
    .byte b
}
xhigh:
.for (var i = 0; i < 256; i++) {
    .var b = 0
    .for (var c = 0; c < 4; c++) .if (xpos(i, c) > 255) .eval b = b | (2 << c)
    .byte b
}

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

.function dot(u, v) {                   // 96 x 147 dots, each two pixels wide
    .return balloon((u + 0.5 - 48)/0.875 + 47.5, (v + 0.5)/1.75 - 0.5)
}
* = $2000
.for (var row = 0; row < ROWS; row++) {
    .for (var col = 0; col < 4; col++) {
        .for (var i = 0; i < 63; i++) {
            .var b = 0
            .for (var p = 0; p < 8; p++) .eval b = b*2 + dot(col*24 + mod(i, 3)*8 + p, row*21 + floor(i/3))
            .byte b
        }
        .byte 0
    }
}
