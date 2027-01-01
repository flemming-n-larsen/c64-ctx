// Explained in sprites/giant-object-borders.md: Fly a giant sprite object out over all four borders and corners, without text; tested.
// The giant balloon flies out over all four borders. There is no text: a frame without bad
// lines leaves time to open the side borders beside the balloon (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const ROWS  = 7
.const LINE  = 303                      // irq1; stable point two lines later
.const DELAY = 365                      // to line 1
.const FIRST = 3                        // first line of the loop before the balloon
.const PTR   = $80                      // images from $2000
.const rowy  = $28                      // Y of each row
.const count = $30
.const late  = $32                      // sprite that stays black on its first line

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), NOP
}
.function matrix(row) {                 // two screens in turn, only their pointers are used
    .return mod(row, 2) == 0 ? $0400 : $0c00
}
.macro display() {                      // 10 cycles: $D011 for line Y, then the next line
    lda d011,y
    sta $d011
    iny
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
    lda #0
    sta $3fff                           // shown where the borders are open
    sta $d021
    sta $d017
    sta $d01b
    sta $d01c
    sta $d01d
    lda #6
    sta $d020
    ldx #7
!:  lda #7
    sta $d027,x
    dex
    bpl !-
    jsr setirq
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
setirq:
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<LINE
    sta $d012
    lda #$9b                            // the ninth bit of the line
    sta $d011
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
stable:                                 // from here the same number of cycles in every frame
    lda #$1b
    sta $d011
    clc                                 // half a step sideways, two and a half up or down
    lda anglex + 1
    adc #<$0080
    sta anglex + 1
    lda anglex
    adc #>$0080
    sta anglex
    clc
    lda angley + 1
    adc #<$0280
    sta angley + 1
    lda angley
    adc #>$0280
    sta angley
    ldx anglex
    .for (var c = 0; c < 8; c++) {
        lda xlow + c*256,x
        sta $d000 + c*2
    }
    lda xhigh,x
    sta $d010
    ldy right,x                         // a sprite far to the right shows 8 dots one line early
    sty late
    lda #0
    sta $d027,y
    ldx angley
    lda siney,x
    sta rowy
    .for (var k = 1; k < ROWS; k++) {
        clc
        adc #21                         // above 255 it starts again at 0, as the VIC-II does
        sta rowy + k
    }
    lda rowy
    sec
    sbc #FIRST
    sta count                           // lines before the balloon
    lda #253 - ROWS*21 - 1
    sec
    sbc rowy                            // lines after it, until 253
    sta count + 1
    .for (var c = 0; c < 8; c++) {
        lda #PTR + c
        sta matrix(0) + $3f8 + c
    }
    lda #$14
    sta $d018
    wait(DELAY)
    lda rowy                            // not before line 312: Y is also compared at line Y + 256
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    lda #$ff
    sta $d015
    ldy #FIRST + 1
    ldx count
above:                                  // 63 cycles: a line without sprites
    display()
    wait(48)
    dex
    bne above
balloon0:                       //! pal: line=8-150 cycle=50 hits>=100
    .for (var v = 0; v < ROWS*21; v++) {
        .var row = floor(v/21)
        .var r = mod(v, 21)
        .var n = 24
        dec $d016                       // 38 columns just when the border would start
        inc $d016
        display()
        .if (v == 0) {                  // the beam has not reached that sprite yet
            ldx late
            lda #7
            sta $d027,x
            .eval n -= 10
        }
        .if (row < ROWS - 1) {
            .if (r == 2 || r == 3) {    // Y of the next row
                lda rowy + row + 1
                .for (var c = (r - 2)*4; c < (r - 1)*4; c++) sta $d001 + c*2
                .eval n -= 19
            }
            .if (r == 4 || r == 5) {    // its pointers, in the screen that is not shown
                .for (var c = (r - 4)*4; c < (r - 3)*4; c++) {
                    lda #PTR + (row + 1)*8 + c
                    sta matrix(row + 1) + $3f8 + c
                }
                .eval n -= 24
            }
            .if (r == 20) {             // last line: all pointers change with one write
                lda #(matrix(row + 1) >> 6) | 4
                sta $d018
                .eval n -= 6
            }
        }
        wait(n)
    }
    dec $d016
    inc $d016
    ldx count + 1
    beq done
    bmi done                            // the balloon ended below line 253
!:  display()
    wait(48)
    dex
    bne !-
done:
    lda #0
    sta $d015
    jsr setirq
    asl $d019
finished:                       //! picture: images/giant-corner-1.png cycles=10600000
                                //! picture: images/giant-corner-2.png cycles=4570000
                                //! picture: images/giant-corner-3.png cycles=9600000
                                //! picture: images/giant-corner-4.png cycles=5570000
    pla
    tay
    pla
    tax
    pla
    rti

anglex: .byte 0, 0                      // step in the table, and the fraction
angley: .byte 0, 0
    .align $100
// Display off in line 48: no bad lines in this frame. 24 rows in lines 249-252: the border stays open.
// Above the balloon the values are written at the end of the line before.
d011:   .fill 256, i >= 47 && i <= 49 ? $0b : i >= 249 && i <= 252 ? $13 : $1b
siney:  .fill 256, round(79 + 71*sin(toRadians(i*360/256)))
.function xpos(i, c) {                  // from 100 pixels left of 0 to 270; a line has 504 places
    .return mod(round(85 + 185*sin(toRadians(i*360/256))) + c*24 + 504, 504)
}
xlow:   .for (var c = 0; c < 8; c++) .fill 256, <xpos(i, c)
right:                                  // 8 = none: $D02F is not used
.for (var i = 0; i < 256; i++) {
    .var b = 8
    .for (var c = 0; c < 8; c++) .if (xpos(i, c) >= 355 && xpos(i, c) < 379) .eval b = c
    .byte b
}
xhigh:
.for (var i = 0; i < 256; i++) {
    .var b = 0
    .for (var c = 0; c < 8; c++) .if (xpos(i, c) > 255) .eval b = b | (1 << c)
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

.function dot(u, v) {
    .return balloon((u + 0.5 - 96)/1.75 + 47.5, (v + 0.5)/1.75 - 0.5)
}
* = $2000
.for (var row = 0; row < ROWS; row++) {
    .for (var col = 0; col < 8; col++) {
        .for (var i = 0; i < 63; i++) {
            .var b = 0
            .for (var p = 0; p < 8; p++) .eval b = b*2 + dot(col*24 + mod(i, 3)*8 + p, row*21 + floor(i/3))
            .byte b
        }
        .byte 0
    }
}
