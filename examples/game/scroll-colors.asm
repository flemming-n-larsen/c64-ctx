// Explained in game/scroll-tiles.md: Scroll a level of tiles where each of the 16 characters has its own color.
BasicUpstart2(start)
//! run: cycles=67000000

.const ROWS    = 21             // rows that scroll; the panel is below them
.const SCREENA = $2000
.const SCREENB = $2400
.const CHARSET = $2800
.const MAP     = $8000          // 256 x 64 tiles of 4 x 4 characters. Each row of tiles is one page
.const MAXX    = (1024 - 40) * 8
.const MAXY    = (256 - ROWS) * 8
.const TILES   = 10
.const C       = $d800

.const from = $fb

// The path of the camera here: pixels per frame, a new speed every 37 frames
.const vx = List().add(4, 4,-4, 0,-4,-4, 0, 4, 3,-3, 1, 4,-1, 4,-4, 2, 4, 3,-4, 4)
.const vy = List().add(0, 4, 4, 4, 0,-4,-4,-4, 1, 4,-2,-3, 4, 2,-4, 4,-4, 4,-1, 0)
.const speeds = vx.size()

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
    jsr prepare
    jsr place
    lda #$99                    // STA: draw the whole screen once
    jsr everything
    jsr setfine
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
                                //! image: pal=97d03583faeb0af4
                                //! picture: images/scroll-colors.png
    lda fine011                 // show the place that was calculated last time
    sta $d011
    lda fine016
    sta $d016
    lda which                   // $80 = screen A, $90 = screen B; both with the characters at $2800
    ora #CHARSET / $0400
    sta $d018
    lda #6
    sta $d021
    lda moved                   // another screen: move the colors too
    beq !+
    jsr movecolors
upperready:                     //! pal: line=5-11 hits>=1000
    jsr movelower
colored:                        //! pal: line=68-77 hits>=1000
    nop
!:  jsr test                    // not needed in a game
    jsr movecamera
    jsr place
    jsr setfine
    lda dx
    ora dy
    sta moved
    beq loop                    // still inside the same character
    lda which
    eor #$10
    sta which
    jsr draw
drawn:                          //! pal: line=79-245 hits>=1000
    jmp loop

// ---- where the picture is: tile, character in the tile, and how far it moved ----
place: {
    lda column
    sta oldcolumn
    lda row
    sta oldrow
    lda camx+1
    sta high
    lda camx
    .for (var i = 0; i < 3; i++) {
        lsr high
        ror
    }
    sta column                  // camx / 8, only the low byte
    and #3
    sta subx
    lda column
    lsr high
    ror
    lsr high
    ror
    sta tilex                   // camx / 32
    lda camy+1
    sta high
    lda camy
    .for (var i = 0; i < 3; i++) {
        lsr high
        ror
    }
    sta row
    and #3
    sta suby
    lda row
    lsr
    lsr
    sta tiley                   // camy / 32
    lda column                  // -1, 0 or 1
    sec
    sbc oldcolumn
    sta dx
    lda row
    sec
    sbc oldrow
    sta dy
    rts
high:      .byte 0
oldcolumn: .byte 0
oldrow:    .byte 0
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

// ---- the hidden screen: the visible one, moved by a character, and the new edges from the tiles ----
.macro Shift(screen, hidden, dx, dy) {
    ldx #38
next:
    .for (var r = max(0, -dy); r < ROWS - max(0, dy); r++) {
        lda screen + (r + dy) * 40 + max(0, dx),x
        sta hidden + r * 40 + max(0, -dx),x
    }
    dex
    bmi done
    jmp next
done:
    .if (dx == 0) {             // straight up or down: column 39 too
        .for (var r = max(0, -dy); r < ROWS - max(0, dy); r++) {
            lda screen + (r + dy) * 40 + 39
            sta hidden + r * 40 + 39
        }
    }
    rts
}
draw: {
    lda dy                      // (dy + 1) * 3 + dx + 1, and 9 more when B is the hidden screen
    asl
    clc
    adc dy
    clc
    adc dx
    clc
    adc #4
    ldx which
    cpx #$90
    bne !+
    adc #8                      // the carry is set
!:  tax
    lda low,x
    sta go+1
    lda high,x
    sta go+2
go: jsr $ffff
    lda dx
    beq !+
    jsr newcolumn
!:  lda dy
    beq !+
    jsr newrow
!:  rts
shifts:
    .for (var i = 0; i < 18; i++) {
    code:
        .var hidden = i < 9 ? SCREENA : SCREENB
        .if (mod(i, 9) != 4) Shift(SCREENA + SCREENB - hidden, hidden, mod(i, 3) - 1, floor(mod(i, 9) / 3) - 1)
    }
low:  .fill 18, <shifts[i].code
high: .fill 18, >shifts[i].code
}

// A new column: 6 tiles below each other give 24 characters and colors; 21 of them are seen.
.macro Column(sub) {
    .for (var t = 0; t < 6; t++) {
        lda (from),y
        tax
        .for (var i = 0; i < 4; i++) {
            lda tilechars + (i * 4 + sub) * TILES,x
            sta newchars + t * 4 + i
            lda tilecolors + (i * 4 + sub) * TILES,x
            sta columncolors + t * 4 + i
        }
        .if (t < 5) inc from+1
    }
    jmp newcolumn.store
}
newcolumn: {
    lda #0
    sta from
    lda tiley
    ora #>MAP
    sta from+1
    lda subx
    ldy tilex
    ldx dx
    bmi !+                      // on the left: column 0
    clc                         // on the right: column 39 = 9 tiles and 3 characters on
    adc #3
    pha
    lsr
    lsr
    clc
    adc tilex
    adc #9
    tay
    pla
    and #3
!:  asl
    tax
    lda subs,x
    sta go+1
    lda subs+1,x
    sta go+2
go: jmp $ffff
subs: .word sub0, sub1, sub2, sub3
sub0: Column(0)
sub1: Column(1)
sub2: Column(2)
sub3: Column(3)
store:
    ldy suby
    lda dx
    bpl !+
    jmp left
!:  lda which
    cmp #$90
    beq rightb
    Store(SCREENA + 39)
rightb: Store(SCREENB + 39)
left:
    lda which
    cmp #$90
    beq leftb
    Store(SCREENA)
leftb: Store(SCREENB)
}
.macro Store(to) {
    .for (var r = 0; r < ROWS; r++) {
        lda newchars + r,y
        sta to + r * 40
    }
    rts
}

// A new row: 11 tiles beside each other give 44 characters and colors; 40 of them are seen.
.macro Row(sub) {
next:
    lda (from),y
    sty tile
    tay
    .for (var i = 0; i < 4; i++) {
        lda tilechars + (sub * 4 + i) * TILES,y
        sta newchars + i,x
        lda tilecolors + (sub * 4 + i) * TILES,y
        sta rowcolors + i,x
    }
    ldy tile
    iny
    inx
    inx
    inx
    inx
    cpx #44
    bne next
    jmp newrow.store
}
newrow: {
    lda #0
    sta from
    lda tiley
    ldx dy
    bmi !+
    clc                         // at the bottom: row 20 is 5 tiles down
    adc #5
!:  ora #>MAP
    sta from+1
    lda suby
    asl
    tax
    lda subs,x
    sta go+1
    lda subs+1,x
    sta go+2
    ldy tilex
    ldx #0
go: jmp $ffff
subs: .word sub0, sub1, sub2, sub3
sub0: Row(0)
sub1: Row(1)
sub2: Row(2)
sub3: Row(3)
store:
    ldy subx
    lda dy                      // four copies: 8 cycles for each character
    bmi top
    lda which
    cmp #$90
    beq !+
    jmp bottoma
!:  jmp bottomb
top:
    lda which
    cmp #$90
    beq !+
    jmp topa
!:  jmp topb
}
.macro StoreRow(to) {
    .for (var i = 0; i < 40; i++) {
        lda newchars + i,y
        sta to + i
    }
    rts
}

* = $4000
bottoma: StoreRow(SCREENA + (ROWS - 1) * 40)
bottomb: StoreRow(SCREENB + (ROWS - 1) * 40)
topa:    StoreRow(SCREENA)
topb:    StoreRow(SCREENB)
// ---- color RAM: every color is moved in place, 9 cycles each ----
// The upper half is done first. It is ready before the beam comes, and the lower half before the beam gets that far
.const HALF = 11                // rows in the upper half
.macro Half(from, to, dx, dy) { // the rows from ... to-1
    ldx #dx > 0 ? 0 : 39
next:
    .for (var i = from; i < to; i++) {
        .var r = dy < 0 ? from + to - 1 - i : i     // never overwrite a row that is still needed
        .if (r + dy >= 0 && r + dy < ROWS) {
            .if (dy < 0 && r == HALF) lda saved + dx,x
            else lda C + (r + dy) * 40 + dx,x
            sta C + r * 40,x
        }
    }
    .if (dx > 0) {
        inx
        cpx #39
        beq done
    } else {
        dex
        .if (dx < 0) beq done
        else bmi done
    }
    jmp next
done:
}
.macro Upper(dx, dy) {
    .if (dy < 0) {              // this row is overwritten before the lower half needs it
        .for (var i = 0; i < 40; i++) {
            lda C + (HALF - 1) * 40 + i
            sta saved + i
        }
    }
    Half(0, HALF, dx, dy)
    ldy suby
    .if (dx != 0) {             // the new column
        .for (var r = 0; r < HALF; r++) {
            lda columncolors + r,y
            sta C + r * 40 + (dx > 0 ? 39 : 0)
        }
    }
    .if (dy < 0) NewRow(0)
    rts
}
.macro Lower(dx, dy) {
    Half(HALF, ROWS, dx, dy)
    .if (dx != 0) {
        ldy suby
        .for (var r = HALF; r < ROWS; r++) {
            lda columncolors + r,y
            sta C + r * 40 + (dx > 0 ? 39 : 0)
        }
    }
    .if (dy > 0) NewRow(ROWS - 1)
    rts
}
.macro NewRow(row) {
    ldy subx
    .for (var i = 0; i < 40; i++) {
        lda rowcolors + i,y
        sta C + row * 40 + i
    }
}
movecolors: {
    lda dy                      // (dy + 1) * 3 + dx + 1
    asl
    clc
    adc dy
    clc
    adc dx
    clc
    adc #4
    tax
    stx direction
    lda uppers,x
    sta go+1
    lda uppers+9,x
    sta go+2
go: jmp $ffff
moves:
    .for (var i = 0; i < 9; i++) {
    upper:
        .if (i != 4) Upper(mod(i, 3) - 1, floor(i / 3) - 1)
    lower:
        .if (i != 4) Lower(mod(i, 3) - 1, floor(i / 3) - 1)
    }
uppers: .fill 9, <moves[i].upper
        .fill 9, >moves[i].upper
lowers: .fill 9, <moves[i].lower
        .fill 9, >moves[i].lower
}
movelower: {
    ldx direction
    lda movecolors.lowers,x
    sta go+1
    lda movecolors.lowers+9,x
    sta go+2
go: jmp $ffff
}
direction: .byte 0
saved: .fill 40, 0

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

// ---- the camera: the speed changes every 37 frames ----
movecamera: {
    lda steps                   // stand still after 2000 frames
    cmp #<2000
    lda steps+1
    sbc #>2000
    bcc !+
    rts
!:  inc steps
    bne !+
    inc steps+1
!:  dec wait
    bne !+
    lda #37
    sta wait
    ldx leg
    inx
    cpx #speeds
    bne nextleg
    ldx #0
nextleg:
    stx leg
!:  ldx leg
    Move(camx, speedx, MAXX)
    Move(camy, speedy, MAXY)
    rts
wait: .byte 37
leg:  .byte 0
}
.macro Move(place, speed, last) {
    lda speed,x
    bmi back
    clc
    adc place
    sta place
    bcc !+
    inc place+1
!:  cmp #<last
    lda place+1
    sbc #>last
    bcc end
    lda #<last                  // the edge of the level
    sta place
    lda #>last
    sta place+1
    jmp end
back:
    clc
    adc place
    sta place
    bcs end
    dec place+1
    bpl end
    lda #0
    sta place
    sta place+1
end:
}
speedx: .fill speeds, vx.get(i)
speedy: .fill speeds, vy.get(i)
steps:      .word 0
camx:       .word 800
camy:       .word 200
column:     .byte 0
row:        .byte 0
subx:       .byte 0
suby:       .byte 0
tilex:      .byte 0
tiley:      .byte 0
tile:       .byte 0
dx:         .byte 0
dy:         .byte 0
moved:      .byte 0
which:      .byte $90
fine011:    .byte $17
fine016:    .byte 7
frames:     .byte 0
last:       .byte 0
.align $100
newchars:     .fill 44, 0
columncolors: .fill 24, 0
rowcolors:    .fill 44, 0

late:                           // a frame was too short: red border, and no more pictures
    lda #2
    sta $d020
    jmp late

// ---- every character of the screen, slowly, one by one ----
// A = $99 (STA abs,Y): draw the whole screen, when the level starts.
// A = $d9 (CMP abs,Y): the test. Compare screen and color RAM with the map.
everything: {
    sta char
    sta color
    lda which
    lsr
    lsr
    and #7
    ora #>SCREENA
    sta char+2
    lda #>C
    sta color+2
    lda #0
    sta char+1
    sta color+1
    lda camy                    // place in the level in characters
    sta y
    lda camy+1
    .for (var i = 0; i < 3; i++) {
        lsr
        ror y
    }
    ldx #ROWS
    stx rows
nextrow:
    lda camx
    sta x
    lda camx+1
    .for (var i = 0; i < 3; i++) {
        lsr
        ror x
    }
    sta x+1
    lda #0
    sta from
    lda y
    lsr
    lsr
    ora #>MAP
    sta from+1
    ldy #0
nextcolumn:
    sty count
    lda x+1                     // tile = x / 4
    sta high
    lda x
    lsr high
    ror
    lsr high
    ror
    tay
    lda (from),y
    tax
    lda y                       // table = y & 3, x & 3
    and #3
    asl
    asl
    sta table
    lda x
    and #3
    ora table
    tay
    lda tables,y
    sta read+1
    lda tables+16,y
    sta read+2
    lda tables+32,y
    sta one+1
    lda tables+48,y
    sta one+2
    ldy count
read:
    lda $ffff,x
char:
    sta $ffff,y
    php
one:
    lda $ffff,x
    sta want
    lda char
    cmp #$d9
    bne !+
    lda color+1                 // compare: only the lower half of a color can be read
    sta color2+1
    lda color+2
    sta color2+2
    plp
    beq color2
    jmp wrong
color2:
    lda $ffff,y
    and #15
    cmp want
    bne wrong
    beq ok
!:  plp
    lda want
color:
    sta $ffff,y
ok: inc x
    bne !+
    inc x+1
!:  iny
    cpy #40
    beq !+
    jmp nextcolumn
!:  inc y
    lda char+1
    clc
    adc #40
    sta char+1
    sta color+1
    bcc !+
    inc char+2
    inc color+2
!:  dec rows
    beq !+
    jmp nextrow
!:  rts
wrong:                          // white border: the picture is not the map
    lda #1
    sta $d020
    jmp wrong
x:     .word 0
y:     .byte 0
high:  .byte 0
rows:  .byte 0
count: .byte 0
table: .byte 0
want:  .byte 0
}
// In every 16th frame: compare everything, then wait for the next frame
test: {
    lda steps
    and #15
    bne done
    lda steps
    cmp tested
    beq done
    sta tested
    lda #$d9
    jsr everything
checked:
    lda frames
    sta last
    lda #0
    sta moved
    pla
    pla
    jmp loop
done:
    rts
tested: .byte 0
}

* = $3000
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

// Characters: 8 lines each, and a color
.const chars = List()
.macro Char(lines) {
    .for (var i = 0; i < 8; i++) .eval chars.add(lines.get(i))
}
Char(List().add($00,$00,$00,$00,$00,$00,$00,$00))   // 0 sky
Char(List().add($24,$6d,$ff,$ff,$df,$fb,$7e,$f7))   // 1 grass
Char(List().add($ff,$ff,$fb,$ff,$ff,$ff,$bf,$ff))   // 2 earth
Char(List().add($ff,$c7,$83,$bb,$ff,$fd,$ef,$ff))   // 3 earth with a stone
Char(List().add($fe,$fe,$fe,$00,$ef,$ef,$ef,$00))   // 4 bricks
Char(List().add($00,$00,$1c,$3e,$7f,$ff,$ff,$ff))   // 5 cloud, left
Char(List().add($18,$7e,$ff,$ff,$ff,$ff,$ff,$ff))   // 6 cloud, middle
Char(List().add($00,$00,$30,$fc,$fe,$ff,$ff,$ff))   // 7 cloud, right
Char(List().add($3c,$3c,$34,$3c,$2c,$3c,$3c,$34))   // 8 trunk
Char(List().add($3c,$7e,$df,$ff,$fb,$bf,$ff,$7e))   // 9 leaves
Char(List().add($18,$3c,$7e,$ff,$ff,$7e,$3c,$18))   // 10 gem
Char(List().add($42,$42,$7e,$42,$42,$42,$7e,$42))   // 11 ladder


// Tiles: 16 character numbers
.const tiles = List()
.macro Tile(rows) {
    .eval tiles.add(rows)
}
Tile(List().add(0,0,0,0,  0,0,0,0,  0,0,0,0,  0,0,0,0))     // 0 sky
Tile(List().add(1,1,1,1,  2,2,3,2,  2,2,2,2,  3,2,2,2))     // 1 grass
Tile(List().add(2,2,2,3,  2,3,2,2,  2,2,2,2,  2,2,3,2))     // 2 earth
Tile(List().add(4,4,4,4,  4,4,4,4,  4,4,4,4,  4,4,4,4))     // 3 bricks
Tile(List().add(0,0,0,0,  0,5,7,0,  5,6,6,7,  0,0,0,0))     // 4 cloud
Tile(List().add(0,9,9,0,  9,9,9,9,  9,9,9,9,  0,9,9,0))     // 5 top of a tree
Tile(List().add(0,8,8,0,  0,8,8,0,  0,8,8,0,  0,8,8,0))     // 6 trunk
Tile(List().add(0,0,0,0,  0,0,0,0,  0,10,0,10,  0,0,0,0))   // 7 gems
Tile(List().add(0,11,11,0,  0,11,11,0,  0,11,11,0,  0,11,11,0)) // 8 ladder
Tile(List().add(2,3,2,2,  2,2,2,3,  3,2,2,2,  2,2,3,2))     // 9 rock
.errorif tiles.size() != TILES, "number of tiles"

// The colors: from the character, and for some from the place in the tile too
.var greens = List().add(GREEN, LIGHT_GREEN, GREEN, GREEN)
.var earth = List().add(BROWN, BROWN, ORANGE, BROWN, DARK_GRAY)
.var bricks = List().add(RED, LIGHT_RED, ORANGE, RED, LIGHT_RED)
.function color(tile, p) {
    .var c = tiles.get(tile).get(p)
    .if (c == 1) .return greens.get(mod(p, 4))
    .if (c == 2 || c == 3) .return tile == 9 ? (mod(p * 5, 3) == 0 ? GRAY : DARK_GRAY) : earth.get(mod(p * 3, 5))
    .if (c == 4) .return bricks.get(mod(p + floor(p / 4), 5))
    .if (c == 5 || c == 7) .return LIGHT_GRAY
    .if (c == 8) .return p < 8 ? ORANGE : BROWN
    .if (c == 9) .return greens.get(mod(p * 3, 4))
    .if (c == 10) .return p == 9 ? YELLOW : CYAN
    .return c == 11 ? LIGHT_GRAY : WHITE
}

// One table for each place in a tile: up to 256 tiles, and no multiplication
tilechars: .for (var p = 0; p < 16; p++) .fill TILES, tiles.get(i).get(p)
tilecolors: .for (var p = 0; p < 16; p++) .fill TILES, color(i, p)
tables: .fill 16, <(tilechars + i * TILES)
        .fill 16, >(tilechars + i * TILES)
        .fill 16, <(tilecolors + i * TILES)
        .fill 16, >(tilecolors + i * TILES)
charset:   .fill 512, i < chars.size() ? chars.get(i) : 0

// The map: hills, clouds, trees, platforms and caves with gems
.function ground(x) .return 30 + round(5 * sin(x * 0.19) + 3 * sin(x * 0.43 + 1))
.function tile(x, y) {
    .var top = ground(x)
    .var bridge = ground(x - mod(x, 8) + 4) - 5
    .if (x == 0 || x == 255 || y == 63 || y == 0) .return 3
    .if (y > top && sin(x * 0.4) + sin(y * 0.7 + x * 0.1) > 1.2) .return mod(x * 7 + y * 5, 11) == 0 ? 7 : 0
    .if (y == top) .return 1
    .if (y > top) .return y > top + 9 + round(2 * sin(x * 0.3)) ? 9 : 2
    .if (mod(x, 8) == 2 && y >= bridge) .return 8
    .if (mod(x, 8) > 2 && mod(x, 8) < 7 && y == bridge) .return 3
    .if (mod(x, 8) > 3 && mod(x, 8) < 7 && y == bridge - 1) .return 7
    .if (y == top - 1 && mod(x, 4) == 1) .return 6
    .if (y == top - 2 && mod(x, 4) == 1) .return 5
    .if (y < bridge - 2 && mod(x * 5 + y * 7, 11) == 0) .return 4
    .return 0
}
* = MAP
    .for (var y = 0; y < 64; y++) .fill 256, tile(i, y)
