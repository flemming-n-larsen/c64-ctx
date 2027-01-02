// Explained in display-modes/fli-400.md: Big FLI: a multicolor FLI picture of 400 lines that scrolls up and down.
BasicUpstart2(start)
//! run: cycles=12000000

.const PICTURE = $38                // $D011: bitmap
.const BLACK_ = $78                 // the same with ECM: a mode that does not exist, all black
.const WINDOW = 85                  // first line on the screen that shows the picture
.const END = 248                    // the line after the last possible bad line
.const LINES = 400
.const DELAY = 47                   // measured: 46, 47 and 48 give a correct picture
.const lower = $4000                // VIC bank 1: matrices at $4000, bitmap at $6000
.const upper = $c000                // VIC bank 3: bitmap at $C000, matrices at $E000
.const loaded = $8000               // the upper half is copied from here
.const place = $f7                  // line of the picture in the first line of the window: 0 to 237
.const phase = $f8
.const values = $f9                 // the values for $D011
.const rows = $fc
.const stop = $fd                   // the place in the code where this picture ends

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$34                        // RAM everywhere
    sta $01
    ldy #0
    ldx #$40
from: lda loaded,y
to: sta upper,y
    iny
    bne from
    inc from+2
    inc to+2
    dex
    bne from
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #$35
    sta $01
    ldx #0
    lda #WHITE                      // bit pair 11 in both halves
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    stx $d020
    stx $d021
    stx phase
    lda #$18                        // multicolor
    sta $d016
    jsr prepare
    lda #44
    sta $d012
    lda #BLACK_ + 3
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc $02
    bne main
    inc $0500,x
    jmp main
nmi:
    rti

    .align $100
top:
    pha
    txa
    pha
    tya
    pha
    lda #<top2                      // a second interrupt on the next line, to start at a fixed cycle
    sta $fffe
    lda #>top2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
top2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                             //! pal: line=46 cycle=3 hits>=300
    ldx #11
!:  dex
    bne !-
    nop
    ldy #0
each:                               // exactly 63 cycles, from line 47
    lda table,y
crunch:                             //! pal: line=47-83 cycle=4 hits>=9000
    sta $d011                       // take one row away, or wait
    ldx #9
!:  dex
    bne !-
    iny
    cpy count                       // 4 cycles: not in the zero page
    bne each
    wait(DELAY)
    ldy #0
    jsr enter: fli                  // into the code at the first line of a row
    lda #BLACK_ + 3
    sta $d011
frameend:                           //! pal: line=248 hits>=300
    ldy #0
    lda #$a9                        // LDA # again where the RTS was
    sta (stop),y
    inc phase
    jsr prepare
    lda phase
    cmp #68
    bne ready
shot:                               //! image: pal=725a5b325b8cb203
    nop
ready:                              //! pal: line=260-263 hits>=300
                                    //! picture: images/fli-400-1.png cycles=9000000
                                    //! picture: images/fli-400-2.png cycles=9530000
                                    //! picture: images/fli-400-3.png cycles=10960000
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #44
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti

prepare:
    ldx phase
    lda path,x
    sta place
    lsr
    lsr
    lsr
    sta rows                        // whole rows that go away
    lda #0
    sta enter+1
    lda place
    and #$f8                        // the code for line n is at fli + 16 * n
    asl
    rol enter+1
    asl
    rol enter+1
    asl
    rol enter+1
    asl
    rol enter+1
    sta enter
    lda enter+1
    clc
    adc #>fli
    sta enter+1
    lda place                       // the row starts 0 to 7 lines above the window
    and #7
    tax
    clc
    adc #>scroll
    sta values+1
    lda #0
    sta values
    txa
    eor #$ff
    sec
    adc #WINDOW - 48
    sta count                       // writes before the row
    txa                             // lines to show: END - WINDOW and the 0 to 7 above
    clc
    adc #END - WINDOW
    ldx #0
    stx stop+1
    .for (var i = 0; i < 4; i++) {
        asl
        rol stop+1
    }
    clc
    adc enter
    sta stop
    lda stop+1
    adc enter+1
    sta stop+1
    ldy #0
    lda #RTS
    sta (stop),y
!:  cpy rows
    beq !+
    lda crunchLine,y
    sta table,y
    iny
    bne !-
!:  cpy count
    beq !+
    lda waitLine,y
    sta table,y
    iny
    bne !-
!:  rts

crunchLine: .fill 40, BLACK_ + mod(48 + i, 8)       // the next line begins as a bad line
waitLine:   .fill 40, BLACK_ + mod(50 + i, 8)       // it does not
    .align 64                       // the loop has no time for a new page
table:      .fill 40, 0
count:      .byte 0
path:       .fill 256, round(118.5 - 118.5 * cos(i * 2 * PI / 256))
    .align $100
scroll:                             // $D011 on each line, when the row starts 0 to 7 lines above
.for (var n = 0; n < 8; n++) .fill 256, (i < n ? BLACK_ : PICTURE) + mod(WINDOW - n + i, 8)

    .align $100
fli:                                // 23 cycles and 16 bytes for each line of the picture
.for (var n = 0; n < LINES; n++) {
    lda #(n < 200 ? $80 : $08) + (mod(n, 8) << 4)   // the matrix, and where the bitmap is
    sta $d018
    lda #n < 200 ? 0 : 2                            // the VIC bank
    sta $dd00
    lda (values),y
    sta $d011                                       // a bad line
    iny
}
    .fill 16, 0                     // room for the RTS after the last line

// ---- the picture: 160 x 400, as a function. 0 is the background, 1 is color memory ----
.var order = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.var sky = List().add(BLACK, BLUE, BLUE, PURPLE, ORANGE, LIGHT_RED, YELLOW, YELLOW)
.const SEA = 280
.function color(x, y) {
    .if (x < 12) .return BLACK                                          // the FLI bug
    .var dither = order.get(mod(x, 4) + 4*mod(y, 4))
    .if (y >= SEA) {
        .var deep = y - SEA
        .if (mod(x + deep*deep, 7) < 2) .return BLACK
        .if (mod(deep, 3) == 1 && abs(x - 110) < 6 + mod(deep * 5, 11)) .return WHITE
        .if (mod(y, 2) == 0 || deep >= 100) .return BLUE
        .return sky.get(6 - floor(deep / 20))
    }
    .var moon = pow(2*x - 220, 2) + pow(y - 50, 2)
    .if (moon < 30*30) .return pow(2*x - 232, 2) + pow(y - 42, 2) < 26*26 ? BLACK : WHITE
    .if (y < 110 && moon > 40*40 && mod(x*x*7 + y*13 + x*y, 211) == 0) .return WHITE
    .if (y > SEA - 34 - 16*sin(x / 13) - 9*sin(x / 5)) {
        .return y < SEA - 20 - 16*sin(x / 13) - 9*sin(x / 5) - 6*abs(sin(x / 2)) ? WHITE : BLACK
    }
    .var balloon = pow(2*x - 120, 2) + pow(y - 170, 2)                  // a balloon with its basket
    .if (balloon < 36*36) {
        .var side = (2*x - 120) / sqrt(36*36 + 1 - pow(y - 170, 2))     // -1 to 1, from edge to edge
        .return mod(floor(4 + asin(max(-1, min(1, side))) * 2.2), 2) == 0 ? WHITE : BLACK
    }
    .if (y >= 220 && y < 230 && abs(x - 60) < 5) .return BLACK
    .if (y >= 200 && y < 220 && abs(abs(2*x - 120) - 18 + (y - 200) / 2) < 2) .return BLACK
    .var band = floor(y / 40)
    .return sky.get(mod(y, 40) * 16 / 40 > dither ? band + 1 : band)
}
// Cell 0 of the lower half is cell 1000 for the VIC, which counts to 1023 and goes on from 0
.for (var row = 0; row < LINES/8; row++) .for (var c = 3; c < 40; c++) {
    .var cell = mod(row*40 + c, 1024)
    .for (var k = 0; k < 8; k++) {
        .var one = 0
        .var two = 0
        .var b = 0
        .for (var x = 0; x < 4; x++) {
            .var v = color(c*4 + x, row*8 + k)
            .var n = v == WHITE ? 3 : 0
            .if (v > 1) {
                .if (one == 0 || one == v) {
                    .eval one = v
                    .eval n = 1
                } else .if (two == 0 || two == v) {
                    .eval two = v
                    .eval n = 2
                } else .error "too many colors"
            }
            .eval b = b*4 + n
        }
        * = (row < 25 ? loaded : lower + $2000) + cell*8 + k "bitmap"
        .byte b
        * = (row < 25 ? loaded + $2000 : lower) + k*$400 + cell "matrix"
        .byte one << 4 | two
    }
}
