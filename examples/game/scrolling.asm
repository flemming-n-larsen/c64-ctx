// Explained in game/scrolling.md: Scroll a level of many screens in all directions, with colors and a fixed panel.
BasicUpstart2(start)
//! run: cycles=48000000

.const TILES_X = 40             // the level: 40 x 24 tiles of 4 x 4 characters = 160 x 96 characters
.const TILES_Y = 24
.const WIDTH   = TILES_X * 4
.const ROWS    = 21             // rows that scroll; the panel is below them

.const SCREENA = $2000
.const SCREENB = $2400
.const CHARSET = $2800
.const LEVEL   = $4000          // up to $7bff

.const from = $fb
.const to   = $fd

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$35                    // no ROM: interrupts go through $fffe
    sta $01
    lda #<split
    sta $fffe
    lda #>split
    sta $ffff
    lda #0
    sta $d020
    sta $d011
    jsr expand
    jsr prepare
    lda #215
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    lda #$17
    sta $d011
    lda frames
    sta last
    cli

// ---- one round per frame ----
loop:
    lda last
!:  cmp frames                  // the panel has started
    beq !-
    inc last
    lda last
    cmp frames                  // is a frame lost?
    beq !+
    jmp late
!:  lda #248                    // the panel is over
!:  cmp $d012
    bne !-
swap:                           //! pal: line=248 hits>=1000
                                //! image: pal=fee7a81944e6b0a3
                                //! picture: images/scrolling.png
    lda fine011                 // show the place that was calculated last time
    sta $d011
    lda fine016
    sta $d016
    lda which                   // $80 = screen A, $90 = screen B; both with the characters at $2800
    ora #CHARSET / $0400
    sta $d018
    lda #6
    sta $d021
    lda moved                   // another screen: it needs its colors
    beq nocolors
    jsr colors1
colored:                        //! pal: line=169 hits>=300
    lda #0                      // no new screen in the frame after a new screen
    sta moved
    jsr movecamera
    jsr place
    lda nextcolumn              // still inside the same character?
    cmp column
    bne hold
    lda nextrow
    cmp row
    bne hold
    jsr setfine
hold:                           // else the picture waits one frame
    jmp loop

nocolors:
    jsr movecamera
    jsr place
    jsr setfine
    lda nextcolumn
    cmp column
    bne !+
    lda nextrow
    cmp row
    bne !+
    jmp loop
!:  lda nextcolumn              // draw the hidden screen now, show it in the next frame
    sta column
    lda nextrow
    sta row
    lda #1
    sta moved
    lda which
    eor #$10
    sta which
    and #$10
    bne !+
    jsr drawa
    jmp loop
!:  jsr drawb
drawn:
    jmp loop

// ---- the place in the level: character and fine scroll ----
place: {
    lda camx+1                  // column = camx / 8
    sta high
    lda camx
    .for (var i = 0; i < 3; i++) {
        lsr high
        ror
    }
    sta nextcolumn
    lda camy+1
    sta high
    lda camy
    .for (var i = 0; i < 3; i++) {
        lsr high
        ror
    }
    sta nextrow
    rts
high: .byte 0
}
setfine: {
    lda camx
    and #7
    eor #7                      // 38 columns, XSCROLL = 7 - camx & 7
    sta fine016
    lda camy
    and #7
    eor #7
    ora #$10                    // 24 rows, screen on, YSCROLL = 7 - camy & 7
    sta fine011
    rts
}

// ---- copy the visible part of the level to a hidden screen ----
.macro Draw(screen) {
    ldy row
    .for (var r = 0; r < ROWS; r++) {
        lda rowlow + r,y
        clc
        adc column
        sta source + r * 6 + 1
        lda rowhigh + r,y
        adc #0
        sta source + r * 6 + 2
    }
    ldx #39
source:
    .for (var r = 0; r < ROWS; r++) {
        lda $ffff,x
        sta screen + r * 40,x
    }
    dex
    bmi done
    jmp source
done:
    rts
}
drawa: Draw(SCREENA)
drawb: Draw(SCREENB)

// ---- every character has its own color: read the new screen and look the colors up ----
.macro Colors(screen) {
    .for (var r = 0; r < ROWS; r++) {   // row by row, from the top: faster than the beam
        ldx #38
    !:  ldy screen + r * 40 + 1,x
        lda charcolor,y
        sta $d800 + r * 40 + 1,x
        ldy screen + r * 40,x
        lda charcolor,y
        sta $d800 + r * 40,x
        dex
        dex
        bpl !-
    }
    rts
}
colors1:
    lda which
    and #$10
    beq !+
    jmp colorsb
!:  Colors(SCREENA)
colorsb: Colors(SCREENB)

// ---- interrupt in line 215: black lines, then the panel with fixed scroll values ----
split:
    pha
    lda $d011
    and #7
    cmp #7
    beq now                     // this line is a bad line: it has taken the time already
    txa
    pha
    ldx #4                      // wait for the end of line 215, so that line 216
!:  dex                         // cannot be a bad line
    bne !-
    pla
    tax
now:
    lda #$77                    // a forbidden mode: only black. YSCROLL 7
black:
    sta $d011
    asl $d019
    txa
    pha
    lda #0
    sta $d021
    lda #7
    sta $d016
    lda #222
!:  cmp $d012
    bne !-
    ldx #9
!:  dex
    bne !-
    lda #$17                    // text again, from the bad line 223
textagain:
    sta $d011
    inc frames
    pla
    tax
    pla
    rti

// ---- the camera: 2 pixels sideways and 1 pixel up or down per frame, back at the edges ----
.const MAXX = (WIDTH - 40) * 8
.const MAXY = (TILES_Y * 4 - ROWS) * 8
movecamera: {
    lda steps                   // stand still after 1500 frames
    cmp #<1500
    lda steps+1
    sbc #>1500
    bcc !+
    rts
!:  inc steps
    bne !+
    inc steps+1
!:  lda left
    bne west
    lda camx
    clc
    adc #2
    sta camx
    bcc !+
    inc camx+1
!:  cmp #<MAXX
    bne vertical
    lda camx+1
    cmp #>MAXX
    bne vertical
    inc left
    bne vertical
west:
    lda camx
    sec
    sbc #2
    sta camx
    bcs !+
    dec camx+1
!:  ora camx+1
    bne vertical
    dec left
vertical:
    lda up
    bne north
    inc camy
    bne !+
    inc camy+1
!:  lda camy
    cmp #<MAXY
    bne done
    lda camy+1
    cmp #>MAXY
    bne done
    inc up
    rts
north:
    lda camy
    bne !+
    dec camy+1
!:  dec camy
    lda camy
    ora camy+1
    bne done
    dec up
done:
    rts
left: .byte 0
up:   .byte 0
}
steps:      .word 0
camx:       .word 0
camy:       .word 0
nextcolumn: .byte 0
nextrow:    .byte 0
column:     .byte $ff           // of the last screen that was drawn
row:        .byte $ff
moved:      .byte 0
which:      .byte $90
fine011:    .byte $17
fine016:    .byte 7
frames:     .byte 0
last:       .byte 0
rowlow:  .fill 96, <(LEVEL + i * WIDTH)
rowhigh: .fill 96, >(LEVEL + i * WIDTH)

late:                           // a frame was too short: red border, and no more pictures
    lda #2
    sta $d020
    jmp late

// ---- character set, panel ----
prepare: {
    ldx #0
!:  lda charset,x
    sta CHARSET,x
    lda charset + $100,x
    sta CHARSET + $100,x
    inx
    bne !-
    lda #$33                    // the first 64 characters of the ROM, for the panel
    sta $01
!:  lda $d000,x
    sta CHARSET + $200,x
    lda $d100,x
    sta CHARSET + $300,x
    inx
    bne !-
    lda #$35
    sta $01
    txa
!:  .for (var i = 0; i < 4; i++) {
        sta SCREENA + i * $100,x
        sta SCREENB + i * $100,x
    }
    inx
    bne !-
    ldx #39
!:  lda panel,x
    sta SCREENA + 22 * 40,x
    sta SCREENB + 22 * 40,x
    lda #7
    sta $d800 + 22 * 40,x
    dex
    bpl !-
    rts
}
.encoding "screencode_upper"
.const text = "   SCORE 001250      LIVES 3   TIME 99  "
panel: .fill 40, text.charAt(i) + 64      // the letters are moved 64 up; the level uses the first numbers

// Write the whole level as characters to LEVEL. Do it once, when the level starts.
expand: {
    lda #<map
    sta from
    lda #>map
    sta from+1
    lda #<LEVEL
    sta to
    lda #>LEVEL
    sta to+1
    lda #TILES_Y
    sta rows
tilerow:
    lda #0                      // four rows of characters from each row of tiles
    sta line
charrow:
    ldy #0
    sty column
tileloop:
    ldy column
    lda (from),y                // tile number * 16 + line * 4: where its characters are
    asl
    asl
    asl
    asl
    ora line
    tax
    tya
    asl
    asl
    tay
    lda tilechars,x
    sta (to),y
    iny
    lda tilechars+1,x
    sta (to),y
    iny
    lda tilechars+2,x
    sta (to),y
    iny
    lda tilechars+3,x
    sta (to),y
    inc column
    lda column
    cmp #TILES_X
    bne tileloop
    lda to
    clc
    adc #WIDTH
    sta to
    bcc !+
    inc to+1
!:  lda line
    clc
    adc #4
    sta line
    cmp #16
    bne charrow
    lda from
    clc
    adc #TILES_X
    sta from
    bcc !+
    inc from+1
!:  dec rows
    bne tilerow
    rts
rows:   .byte 0
line:   .byte 0
column: .byte 0
}

// ---- the level ----
// Characters: 8 lines each, and a color
.const chars = List()
.const colors = List()
.macro Char(color, lines) {
    .eval colors.add(color)
    .for (var i = 0; i < 8; i++) .eval chars.add(lines.get(i))
}
Char(1,  List().add($00,$00,$00,$00,$00,$00,$00,$00))   // 0 sky
Char(5,  List().add($24,$6d,$ff,$ff,$df,$fb,$7e,$f7))   // 1 grass
Char(9,  List().add($ff,$ff,$fb,$ff,$ff,$ff,$bf,$ff))   // 2 earth
Char(9,  List().add($ff,$c7,$83,$bb,$ff,$fd,$ef,$ff))   // 3 earth with a stone
Char(10, List().add($fe,$fe,$fe,$00,$ef,$ef,$ef,$00))   // 4 bricks
Char(1,  List().add($00,$00,$1c,$3e,$7f,$ff,$ff,$ff))   // 5 cloud, left
Char(1,  List().add($18,$7e,$ff,$ff,$ff,$ff,$ff,$ff))   // 6 cloud, middle
Char(1,  List().add($00,$00,$30,$fc,$fe,$ff,$ff,$ff))   // 7 cloud, right
Char(8,  List().add($3c,$3c,$34,$3c,$2c,$3c,$3c,$34))   // 8 trunk
Char(5,  List().add($3c,$7e,$df,$ff,$fb,$bf,$ff,$7e))   // 9 leaves
Char(7,  List().add($18,$3c,$7e,$ff,$ff,$7e,$3c,$18))   // 10 gem
Char(12, List().add($42,$42,$7e,$42,$42,$42,$7e,$42))   // 11 ladder

// Tiles: 16 character numbers each, row by row
.const tiles = List()
.macro Tile(rows) { .eval tiles.add(rows) }
Tile(List().add(0,0,0,0,  0,0,0,0,  0,0,0,0,  0,0,0,0))     // 0 sky
Tile(List().add(1,1,1,1,  2,2,3,2,  2,2,2,2,  3,2,2,2))     // 1 grass on earth
Tile(List().add(2,2,2,3,  2,3,2,2,  2,2,2,2,  2,2,3,2))     // 2 earth
Tile(List().add(4,4,4,4,  4,4,4,4,  4,4,4,4,  4,4,4,4))     // 3 bricks
Tile(List().add(0,0,0,0,  0,5,7,0,  5,6,6,7,  0,0,0,0))     // 4 cloud
Tile(List().add(0,9,9,0,  9,9,9,9,  0,9,9,0,  0,8,8,0))     // 5 tree
Tile(List().add(0,0,0,0,  0,0,0,0,  0,10,0,10,  0,0,0,0))   // 6 gems
Tile(List().add(0,11,11,0,  0,11,11,0,  0,11,11,0,  0,11,11,0)) // 7 ladder

// The map: hills, clouds, trees and platforms
.function ground(x) .return 10 + round(3 * sin(x * 0.45) + 2 * sin(x * 0.21 + 1))
.function tile(x, y) {
    .var top = ground(x)
    .var bridge = ground(x - mod(x, 8) + 4) - 4
    .if (x == 0 || x == TILES_X - 1 || y == TILES_Y - 1 || y == 0) .return 3
    .if (y == top) .return 1
    .if (y > top) .return mod(x * 7 + y * 5, 19) == 0 ? 6 : 2
    .if (mod(x, 8) == 2 && y >= bridge) .return 7
    .if (mod(x, 8) > 2 && mod(x, 8) < 7 && y == bridge) .return 3
    .if (mod(x, 8) > 3 && mod(x, 8) < 7 && y == bridge - 1) .return 6
    .if (y == top - 1 && mod(x, 4) == 1) .return 5
    .if (y < bridge && mod(x * 5 + y * 7, 9) == 0) .return 4
    .return 0
}
map:       .for (var y = 0; y < TILES_Y; y++) .fill TILES_X, tile(i, y)
tilechars: .fill tiles.size() * 16, tiles.get(floor(i / 16)).get(mod(i, 16))
charcolor: .fill colors.size(), colors.get(i)
charset:   .fill 512, i < chars.size() ? chars.get(i) : 0
