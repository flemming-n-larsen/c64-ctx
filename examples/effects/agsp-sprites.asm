// Explained in effects/agsp.md: AGSP with sprites: two matrices, so that colors and sprite pointers don't meet.
BasicUpstart2(start)
//! run: cycles=12000000

.const PICTURE = $38            // $D011: bitmap, 25 rows
.const BLACK   = $78            // the same with ECM: a mode that does not exist, all black
.const colors  = $0c00          // all colors
.const colors2 = $0400          // the same colors, but the last 8 bytes are the sprite pointers
.const ALL     = $38            // $D018 with colors
.const POINTERS = $18           // $D018 with colors2
.const shapes  = $0840          // the sprites
.const bitmap  = $2000
.const map     = $4000          // 64 x 64 cells: number of the picture * 8
.const to      = $f7
.const color   = $f9
.const from    = $fb
.const here    = $f5            // the cell that is drawn
.const x       = $f4
.const y       = $f3
.const left    = $f2
.const color2  = $f0
.const ship    = $ef

.macro wait(n) {                // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}
.const TIMER = 51               // the timer when the line has just begun

* = $1000
start:
    sei
    lda #$35                    // BASIC and KERNAL off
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
    lda #ALL                    // colors at $0C00, bitmap at $2000
    sta $d018
    lda #0
    sta $d020
    lda #$f8                    // sprites 3 to 7
    sta $d015
    sta $d01c
    lda #0
    sta $d01b
    sta $d017
    sta $d01d
    sta $d010
    sta ship
    sta $dd05
    lda #62                     // a timer that counts one raster line
    sta $dd04
    lda #DARK_GRAY
    sta $d025
    lda #WHITE
    sta $d026
    .for (var i = 0; i < 5; i++) {
        lda #LIGHT_GRAY
        sta $d02a + i
        lda #(shapes + i*64) / 64
        sta colors2 + $3fb + i
    }
    ldx #0                      // the 23 rows of the first picture
first:
    stx line
    txa
    jsr setRow
    jsr drawRow
    ldx line
    inx
    cpx #23
    bne first
    jsr prepare
    jsr sprites
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #44
    sta $d012
    lda #BLACK+3
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli

main:
    lda shown                   // wait until the picture has started
    beq main
    lda #0
    sta shown
    jsr move                    // the new place, and the cells it needs: still hidden now
    jsr prepare
    jsr sprites
ready:                          //! pal: line=26-262 hits>=300
    lda shown                   // must still be 0: everything was ready in time
    beq main
late:
    inc $d020
    jmp late

nmi:
    rti

    .align $100
top:
    pha
    txa
    pha
    tya
    pha
    lda #<top2                  // a second interrupt on the next line, to start at a fixed cycle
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
stable:                         //! pal: line=46 cycle=3 hits>=300
    lda fine
    sta $d016
    ldx #8
!:  dex
    bne !-
    lda #$11                    // start the timer in the same cycle of every frame
    sta $dd0e
    nop
    nop
    ldy #0
each:                           // exactly 63 cycles, from line 47
    lda table,y
crunch:                         //! pal: line=47-79 cycle=5 hits>=9000
    sta $d011                   // take one row away, or wait
    ldx #9
!:  dex
    bne !-
    iny
    cpy count
    bne each
    lda yscroll                 // makes this line a bad line in the middle
    jmp (into)                  // each byte further in is one cycle less
slide:
    .fill 37, $c9
    .byte $c5, $ea
delay:                          //! pal: line=73-80 cycle=11-49 hits>=300
    sta $d011                   // the VIC starts to read here
    lda next
    sta $d011                   // the next line is a normal bad line
    ldx lines                   // wait for the end of line 81
    beq !++
!:  ldy #11
inner:
    dey
    bne inner
    nop
    dex
    bne !-
!:  ora #PICTURE
    and #$ff-$40
    nop
    nop
    nop
show:                           //! pal: line=81 cycle=56-59 hits>=300
    sta $d011                   // from black to the picture

    lda shipy                   // the sprites for this frame
    .for (var i = 3; i < 8; i++) sta $d001 + 2*i
    lda shipx
    .for (var i = 3; i < 8; i++) {
        sta $d000 + 2*i
        .if (i < 7) {
            clc
            adc #24
        }
    }
    ldx #6
!:  lda nextframe,x
    sta thisframe,x
    dex
    bpl !-
    lda #<below
    sta $fffe
    lda #>below
    sta $ffff
    lda switch                  // after the bad line of row 2
    sta $d012
    asl $d019
    inc shown
    pla
    tay
    pla
    tax
    pla
    rti

// ---- the other matrix ----
// Row 0 to 2 take their colors from ALL. From here on the sprites need POINTERS
below:                          //! pal: line=91-98 hits>=300
    pha
    lda #POINTERS
    sta $d018
    lda swaps                   // 0, 1 or 2 rows show the cells 1016 to 1023
    beq last
    lda swap1
    sta $d012
    lda #<change
    sta $fffe
    lda #>change
    sta $ffff
    asl $d019
    pla
    rti
last:
    lda #251
    sta $d012
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    asl $d019
    pla
    rti

.macro Change(extra) {
    lda #TIMER                  // how late is it in this line?
    sec
    sbc $dd04
    sta into2
    lda #ALL
    ldy #POINTERS
    ldx #0
    bpl into2: slide2           // each byte further in is one cycle less
slide2:
    .fill 30, $c9
    .byte $c5, $ea
    nop
on: sta $d018,x                 // the sprites stop the CPU in the middle of this instruction
    wait(extra)
    sty $d018                   // and the bad line stops it in this one
}

// Two lines before the bad line of such a row: ALL only while the VIC reads its colors
    .align $100
change:
    pha
    txa
    pha
    tya
    pha
    ldx swaps
    lda active-1,x              // are the sprites on the line before the bad line?
    ldx $d012
!:  cpx $d012
    beq !-
    tay
    beq none
    Change(0)
    jmp changed
none:
    Change(13)                  // the cycles that the sprites do not take
changed:
    dec swaps
    beq !+
    lda swap2
    sta $d012
    asl $d019
    jmp leave
!:  lda #251
    sta $d012
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    asl $d019
leave:
    pla
    tay
    pla
    tax
    pla
    rti

bottom:                         //! pal: line=251 hits>=300
    pha
    lda #BLACK+3
    sta $d011
    lda #ALL
    sta $d018
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #44
    sta $d012
    asl $d019
    lda phase+1                 // two frames where the change comes under the airship
    bne !+
    lda phase
    cmp #53
    beq shot1
    cmp #218
    beq shot2
!:  pla
    rti
shot1:
                                //! picture: images/agsp-sprites-1.png
    nop
    pla
    rti
shot2:                          //! image: pal=c0eb5eb4d163f6ce
                                //! picture: images/agsp-sprites-2.png
    nop
    pla
    rti
.errorif floor(slide/256) != floor((slide+39)/256), "the slide must stay in one page"

// Everything the interrupt needs, from the place of the picture.
prepare:
    lda camx
    eor #$ff
    clc
    adc #1
    and #7                      // 38 columns
    sta fine
    lda camy
    and #7
    sta lines                   // 0-7 lines further up
    eor #$ff
    sec
    adc #80-47
    sta count                   // the line with the delay is 80 - lines
    clc
    adc #47
    and #7
    ora #BLACK
    sta yscroll
    clc
    adc #1
    and #7
    ora #BLACK
    sta next

    lda cell                    // cell / 40: rows to take away. The rest: cells to the side
    sta rest
    lda cell+1
    sta rest+1
    jsr divide
    txa
    tay
    sty rows
    lda rest
    bne !+
    lda yscroll                 // nothing to the side: no bad line here
    clc
    adc #4
    and #7
    ora #BLACK
    sta yscroll
    lda #1
!:  clc
    adc #<slide-1
    sta into
    lda #>slide
    sta into+1

    ldy #0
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

// Move up to 3 pixels each way. Draw a column or a row when a new one will come into sight.
// X = rest / 40, and rest = what is left. 40 is 8 * 5, so a table for 0 to 127 is enough
divide:
    lda rest
    lsr rest+1
    ror
    lsr rest+1
    ror
    lsr
    tay
    lda rest
    and #7
    ora left40,y
    sta rest
    ldx rows40,y
    rts
rows40: .fill 128, floor(i / 5)
left40: .fill 128, mod(i, 5) * 8

// Where the sprites are, and which rows show the cells 1016 to 1023
sprites:
    inc ship
    ldx ship
    lda pathx,x
    sta shipx
    lda pathy,x
    sta shipy
    lda #81 + 17                // the line after the bad line of row 2
    sec
    sbc lines
    sta nextframe
    lda #0
    sta nextframe+1
    lda #<1016                  // cells from the corner to cell 1016
    sec
    sbc cell
    sta rest
    lda #>1016
    sbc cell+1
    and #3
    sta rest+1
    jsr divide
    jsr oneRow
    lda rest                    // more than column 32: the other cells are in the next row
    cmp #33
    bcc nothing
    inx
oneRow:
    cpx #3
    bcc nothing
    cpx #22
    bcs nothing
    txa                         // two lines before its bad line: 79 - lines + 8 * row
    asl
    asl
    asl
    clc
    adc #79
    sec
    sbc lines
    cmp #246
    bcs nothing
    inc nextframe+1
    ldy nextframe+1
    sta nextframe+1,y           // the line for the interrupt
    sec
    sbc shipy                   // the VIC reads a sprite on 21 lines
    clc
    adc #1
    cmp #21
    lda #0
    rol
    eor #1
    cpy #2
    beq !+
    sta nextframe+4             // the interrupt counts the rows down: 2, 1
    rts
!:  ldy nextframe+4
    sty nextframe+5
    sta nextframe+4
nothing:
    rts
shipx:      .byte 0
shipy:      .byte 0
thisframe:
switch:     .byte 0
swaps:      .byte 0
swap1:      .byte 0
swap2:      .byte 0
active:     .fill 2, 0
            .byte 0
nextframe:  .fill 7, 0

move:
    inc phase
    bne !+
    inc phase+1
!:  lda phase+1
    lsr
    lda phase
    ror
    tax
    lda #0
    sta stepx
    sta stepy
    lda camx
    clc
    adc speedx,x
    sta camx
    lda camx+1
    adc signx,x
    and #1                      // the map is 512 pixels wide and high
    sta camx+1
    lsr
    lda camx                    // column = (camx + 7) / 8
    ror
    lsr
    lsr
    tay
    lda camx
    and #7
    beq !+
    iny
!:  tya
    and #63
    cmp mapx
    beq sameColumn
    sec
    sbc mapx
    and #63
    cmp #1
    beq right
    lda #$ff
right:
    sta stepx
sameColumn:
    lda camy
    clc
    adc speedy,x
    sta camy
    lda camy+1
    adc signy,x
    and #1
    sta camy+1
    lsr
    lda camy
    ror
    lsr
    lsr
    cmp mapy
    beq sameRow
    sec
    sbc mapy
    and #63
    cmp #1
    beq down
    lda #$ff
down:
    sta stepy
sameRow:

    lda mapx                    // the place in the map, and the cell of the upper left corner
    clc
    adc stepx
    and #63
    sta mapx
    lda mapy
    clc
    adc stepy
    and #63
    sta mapy
    lda stepx
    beq !++
    bmi !+
    lda #1
    ldx #0
    jsr addCell
    jmp !++
!:  lda #<1023
    ldx #>1023
    jsr addCell
!:  lda stepy
    beq !++
    bmi !+
    lda #40
    ldx #0
    jsr addCell
    jmp !++
!:  lda #<1024-40
    ldx #>1024-40
    jsr addCell
!:
    lda stepx
    beq !++
    bmi !+
    lda #38                     // the last column in sight
    bne column
!:  lda #0
column:
    jsr setColumn
    jsr drawColumn
!:  lda stepy
    beq !++
    bmi !+
    lda #22                     // the last row in sight
    bne row
!:  lda #0
row:
    jsr setRow
    jsr drawRow
!:  rts

addCell:
    clc
    adc cell
    sta cell
    txa
    adc cell+1
    and #3                      // the VIC counts 1024 cells and starts again
    sta cell+1
    rts

// A = row in the picture: its first cell and its place in the map.
setRow:
    tay
    clc
    adc mapy
    and #63
    sta y
    lda mapx
    sta x
    lda cell
    clc
    adc row40lo,y
    sta here
    lda cell+1
    adc row40hi,y
    and #3
    sta here+1
    rts

// A = column in the picture.
setColumn:
    tay
    clc
    adc mapx
    and #63
    sta x
    lda mapy
    sta y
    tya
    clc
    adc cell
    sta here
    lda cell+1
    adc #0
    and #3
    sta here+1
    rts

drawRow:
    ldy y
    lda mapLo,y
    sta from
    lda mapHi,y
    sta from+1
    lda #39
    sta left
!:  DrawCell()
    inc here
    bne !+
    ldx here+1
    inx
    txa
    and #3
    sta here+1
!:  lda x
    clc
    adc #1
    and #63
    sta x
    dec left
    beq !+
    jmp !--
!:  rts

drawColumn:
    lda #23
    sta left
!:  ldy y
    lda mapLo,y
    sta from
    lda mapHi,y
    sta from+1
    iny
    tya
    and #63
    sta y
    DrawCell()
    lda here
    clc
    adc #40
    sta here
    bcc !+
    lda here+1
    adc #0
    and #3
    sta here+1
!:  dec left
    beq !+
    jmp !--
!:  rts

// Draw one cell: its two colors and 8 bytes of the bitmap. from = row of the map, x = column.
.macro DrawCell() {
    ldx here+1
    ldy here
    sty color
    sty color2
    lda colorsHi,x
    sta color+1
    lda colors2Hi,x
    sta color2+1
    lda times8,y
    sta to
    lda times8hi,y
    ora bitmapHi,x
    sta to+1
    ldy x
    lda (from),y
    tax                         // number of the picture * 8
    ldy #0
    .for (var i = 0; i < 8; i++) {
        lda tiles+i,x
        sta (to),y
        .if (i < 7) iny
    }
    lda tileColors,x
    ldy #0
    sta (color),y
    ldx here+1
    cpx #3
    bne !+
    ldx here
    cpx #$f8                    // here colors2 has the sprite pointers
    bcs !++
!:  sta (color2),y
!:
}

camx:    .word 0                // the upper left corner in the map, in pixels
camy:    .word 0
mapx:    .byte 0                // the same in cells
mapy:    .byte 0
cell:    .word 0                // where that cell is in the bitmap, 0-1023
phase:   .word 0
stepx:   .byte 0
stepy:   .byte 0
line:    .byte 0
rest:    .word 0
rows:    .byte 0
shown:   .byte 0
fine:    .byte 0
lines:   .byte 0
count:   .byte 0
yscroll: .byte 0
next:    .byte 0
into:    .word 0
mapLo:   .fill 64, <(map+i*64)
mapHi:   .fill 64, >(map+i*64)
times8:   .fill 256, <(i*8)
times8hi: .fill 256, >(i*8)
bitmapHi: .fill 4, >(bitmap+i*$800)
colorsHi: .fill 4, >(colors+i*$100)
colors2Hi: .fill 4, >(colors2+i*$100)
row40lo: .fill 23, <(i*40)
row40hi: .fill 23, >(i*40)
    .align $40
table:      .fill 34, 0
crunchLine: .fill 34, BLACK + mod(48+i, 8)  // the next line begins as a bad line
waitLine:   .fill 34, BLACK + mod(50+i, 8)  // it does not
* = $5200 "tables"
speedx:  .fill 256, <round(3*sin(toRadians(i*360/256)))
signx:   .fill 256, >round(3*sin(toRadians(i*360/256)))
speedy:  .fill 256, <round(3*cos(toRadians(i*360/256)))
signy:   .fill 256, >round(3*cos(toRadians(i*360/256)))

// ---- the map and its 16 pictures ----
.const two = List().add($5d,$5d,$e6,$e6,$5d,$5d,$5d,$5d,$cf,$cf,$2a,$2a,$96,$87,$1d,$7d)
tileColors: .fill 128, two.get(floor(i/8))      // pixels 1 and 0
tiles:
    .byte $00,$00,$20,$00,$00,$02,$00,$00,  $00,$44,$28,$00,$00,$22,$14,$00   // grass
    .byte $00,$00,$66,$99,$00,$00,$00,$00,  $00,$00,$00,$00,$cc,$33,$00,$00   // water
    .byte $03,$0f,$1b,$3f,$37,$7f,$7d,$7f,  $c0,$f0,$d8,$fc,$ec,$fe,$be,$fe   // tree
    .byte $7f,$3b,$3f,$1f,$05,$01,$01,$03,  $fe,$dc,$fc,$f8,$a0,$80,$80,$c0
    .byte $00,$00,$08,$00,$00,$80,$00,$00,  $00,$10,$00,$00,$01,$00,$40,$00   // road
    .byte $ff,$10,$10,$10,$ff,$01,$01,$01,  $ff,$10,$10,$10,$ff,$01,$01,$01   // roof
    .byte $ff,$00,$00,$ff,$00,$00,$ff,$00,  $00,$10,$00,$02,$00,$40,$00,$08   // bridge, sand
    .byte $00,$24,$7e,$24,$00,$12,$3f,$12,  $00,$10,$28,$10,$00,$02,$05,$02   // flowers

.function wet(x, y) { .return 9 + 5*sin(toRadians(y*360/32)) + 2*sin(toRadians(y*360/64*3)) - abs(x-40) }
.function place(x, y) {
    .const w = wet(x, y)
    .if (mod(y, 32) >= 12 && mod(y, 32) < 14) .return w > 0 ? 12 : 8 + mod(x+y, 2)
    .if (w > 1.5) .return 2 + mod(x+y, 2)
    .if (w > 0) .return 13
    .if (mod(x, 32) >= 20 && mod(x, 32) < 22) .return 8 + mod(x+y, 2)
    .const bx = floor(x/2)
    .const by = floor(y/2)
    .const what = mod(bx*bx*7 + by*by*5 + bx*by*3 + 11, 13)
    .if (wet(bx*2, by*2) <= 0 && wet(bx*2+1, by*2) <= 0 && wet(bx*2, by*2+1) <= 0 && wet(bx*2+1, by*2+1) <= 0) {
        .if (what < 4) .return 4 + mod(x, 2) + 2*mod(y, 2)
        .if (what == 5) .return 10 + mod(x, 2)
    }
    .if (what == 7) .return 14
    .if (what == 9) .return 15
    .return mod(x*3 + y*5 + floor(x*y/7), 4) == 0 ? 1 : 0
}
.errorif * > $6000, "too long"
* = map "map"
    .for (var j = 0; j < 64; j++) .fill 64, 8*place(i, j)

// ---- the sprites: an airship of 120 x 21 pixels ----
pathx: .fill 256, round(92 + 64 * sin(i * 2 * PI / 256))
pathy: .fill 256, round(160 + 58 * sin(i * 6 * PI / 256))
.function shippixel(x, y) {     // 1: dark, 2: light, 3: white
    .if (pow((2*x - 62) / 56, 2) + pow((y - 8) / 8, 2) < 1) .return y < 4 ? 3 : (y < 11 ? 2 : 1)
    .if (x < 9 && abs(y - 8) < 9 - x / 2 && abs(y - 8) > 2) .return 1
    .if (x >= 26 && x < 36 && y >= 15 && y < 19) .return y == 16 && mod(x, 2) == 0 ? 3 : 1
    .return 0
}
* = shapes "shapes"
.for (var n = 0; n < 5; n++) {
    .for (var y = 0; y < 21; y++) .for (var c = 0; c < 3; c++) {
        .var b = 0
        .for (var x = 0; x < 4; x++) .eval b = b*4 + shippixel(n*12 + c*4 + x, y)
        .byte b
    }
    .byte 0
}
