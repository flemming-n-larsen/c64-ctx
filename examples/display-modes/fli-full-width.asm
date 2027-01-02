// Explained in display-modes/fli-full-width.md: Multicolor FLI in all 40 columns: one sprite covers the FLI bug.
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 232                  // measured: 231 to 233 give a correct picture
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first line of the picture
.const LINES = 192
.const SPRITE_Y = FIRST - 1
.const SCREENS = $4000              // eight matrices, 24 rows of each
.const BITMAP = $6000
.const SPRITES = $7e00              // under the picture: eight sprites for line 0 to 167
.const EXTRA = $43c0                // row 24 of matrix 0 and 1: two more for the last lines

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

// ---- the picture: 160 x 192, as a function. 0 is the background ----
.const HORIZON = 120
.var sky = List().add(BLUE, PURPLE, ORANGE, LIGHT_RED, YELLOW)
.var order = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.function color(x, y) {
    .if (y < HORIZON) {
        .if (x > 64 && y > HORIZON - min(1, (x - 64) / 24) * (14 + 9*sin(x / 9) + 4*sin(x / 3))) .return BLACK
        .if (pow(2*x - 40, 2) + pow(y - 88, 2) < 34*34) .return WHITE
        .var band = floor(y / 30)
        .if (band == 4) .return sky.get(4)
        .return sky.get(mod(y, 30) * 16 / 30 > order.get(mod(x, 4) + 4*mod(y, 4)) ? band + 1 : band)
    }
    .var deep = y - HORIZON
    .if (mod(deep, 3) == 1 && abs(x - 20) < 5 + mod(deep * 5, 11)) .return YELLOW
    .if (mod(x + deep*deep, 7) < 2) .return BLACK
    .return mod(y, 2) == 0 ? BLUE : sky.get(4 - floor(deep / 15))
}

// ---- the sprite: what the program writes before each line ----
// A line needs at most 3 colors here. A new one takes the place of the one that is not needed for the longest time
.function next_use(c, y) {
    .for (var n = y; n < LINES; n++) .for (var x = 0; x < 12; x++) .if (color(x, n) == c) .return n
    .return LINES
}
.var reg = List().add($d025, $d027, $d026)          // bit pair 01, 10, 11
.var held = List().add(sky.get(0), WHITE, sky.get(1))
.var first_colors = List().add(held.get(0), held.get(1), held.get(2))
.var place = List()                                 // for each line and color: the bit pair
.var target = List()                                // for each line: address and value to write
.var value = List()
.for (var y = 0; y < LINES; y++) {
    .var needed = Hashtable()
    .for (var x = 0; x < 12; x++) .if (color(x, y) != 0) .eval needed.put(color(x, y), 1)
    .var new = -1
    .for (var c = 1; c < 16; c++) {
        .if (needed.containsKey(c) && held.get(0) != c && held.get(1) != c && held.get(2) != c) {
            .if (new >= 0) .error "two new colors on line " + y
            .eval new = c
        }
    }
    .if (new >= 0) {
        .var j = 0
        .for (var i = 1; i < 3; i++) .if (next_use(held.get(i), y) > next_use(held.get(j), y)) .eval j = i
        .if (next_use(held.get(j), y) == y) .error "four colors on line " + y
        .eval held.set(j, new)
        .eval target.add(reg.get(j))
        .eval value.add(new)
    } else {
        .eval target.add(0)
        .eval value.add(0)
    }
    .var pair = Hashtable()
    .for (var j = 0; j < 3; j++) .eval pair.put(held.get(j), j + 1)
    .eval pair.put(0, 0)
    .eval place.add(pair)
}
// Free lines move the sprite down, 42 lines at a time
.for (var block = 1; block < 5; block++) {
    .var y = block*42 - 38
    .while (target.get(y) != 0) .eval y++
    .eval target.set(y, $d001)
    .eval value.set(y, SPRITE_Y + block*42)
}
// and change each pointer after its last line below 168
.var changed = List().add(0, 0, 0, 0, 0, 0, 0, 0)
.for (var last = 160; last < 168; last++) {
    .var y = last
    .while (target.get(y) != 0) .eval y++
    .if (y > last + 7) .error "no free line for a pointer"
    .var k = mod(last + 7, 8)
    .eval target.set(y, SCREENS + k*$400 + $3f8)
    .eval value.set(y, (EXTRA + mod(k, 2)*$400 - SCREENS) / 64)
    .eval changed.set(k, y)
}
// The VIC reads the pointer at the end of the line before, from the matrix of that line
.function sprite(y) {
    .var k = mod(y + 7, 8)
    .return y > changed.get(k) ? EXTRA + mod(k, 2)*$400 : SPRITES + k*64
}

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d021
    sta $d01b                       // the sprite in front of the picture
    sta $d010
    ldx #0
!:  lda colors,x                    // bit pair 11
    sta $d800,x
    lda colors+$100,x
    sta $d900,x
    lda colors+$200,x
    sta $da00,x
    lda colors+$300,x
    sta $db00,x
    inx
    bne !-
    lda #1                          // one sprite, multicolor, double height
    sta $d015
    sta $d01c
    sta $d017
    lda #24
    sta $d000
    lda #SPRITE_Y
    sta $d001
    lda #$18                        // multicolor
    sta $d016
    lda #$3c                        // bitmap on; YSCROLL 4 keeps line 51 free
    sta $d011
    jsr prepare
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $0500,x
    jmp main
count:  .byte 0
nmi:
    rti
prepare:                            // everything the lines will change, back to the start
    lda #SPRITE_Y
    sta $d001
    .for (var i = 0; i < 3; i++) {
        lda #first_colors.get(i)
        sta reg.get(i)
    }
    .for (var k = 0; k < 8; k++) {
        lda #(SPRITES + k*64 - SCREENS) / 64
        sta SCREENS + k*$400 + $3f8
    }
    rts

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                             //! pal: line=47 cycle=3 hits>=200
    lda #$78                        // the pointer for the first line comes from matrix 7
    sta $d018
    wait(DELAY)
lines:
    .for (var y = 0; y < LINES; y++) {      // 18 cycles: a bad line and one sprite leave no more
        .if (target.get(y) != 0) {
            lda #value.get(y)               // a color of the sprite, its Y, or a pointer
            sta target.get(y)
        } else {
            .fill 3, $ea
        }
        lda #mod(y, 8) << 4 | $08           // the colors of this line
        sta $d018
        lda #$38 | mod(FIRST + y, 8)        // a bad line
        sta $d011
    }
    wait(10)
    lda #$7b                        // a forbidden mode: black below the picture
    sta $d011
    lda #0                          // the rest of the sprite goes under the left border
    sta $d000
frameend:                           //! pal: line=244 hits>=200
                                    //! image: pal=076a7f686b13cd9b
                                    //! picture: images/fli-full-width.png
                                    //! zoom: images/fli-full-width-zoom.png from=images/fli-full-width.png area=32,90,64,40 scale=8 grid=24x40
    jsr prepare
!:  lda $d012                       // the lower border
    cmp #252
    bne !-
    lda #$3c
    sta $d011
    lda #24
    sta $d000
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti

// ---- the same picture as bitmap, matrices, colors and sprites ----
.function row_color(row) .return row < HORIZON / 8 ? WHITE : YELLOW
colors: .for (var i = 0; i < 1024; i++) .byte row_color(floor(i / 40))
.for (var row = 0; row < LINES/8; row++) .for (var c = 3; c < 40; c++) .for (var k = 0; k < 8; k++) {
    .var y = row*8 + k
    .var one = 0
    .var two = 0
    .var b = 0
    .for (var x = 0; x < 4; x++) {
        .var v = color(c*4 + x, y)
        .var n = 0
        .if (v != 0) {
            .if (v == row_color(row)) .eval n = 3
            else .if (one == 0 || one == v) {
                .eval one = v
                .eval n = 1
            } else .if (two == 0 || two == v) {
                .eval two = v
                .eval n = 2
            } else .error "too many colors"
        }
        .eval b = b*4 + n
    }
    * = BITMAP + row*320 + c*8 + k "bitmap"
    .byte b
    * = SCREENS + k*$400 + row*40 + c "matrix"
    .byte one << 4 | two
}
.for (var y = 0; y < LINES; y++) .for (var c = 0; c < 3; c++) {
    .var b = 0
    .for (var x = 0; x < 4; x++) .eval b = b*4 + place.get(y).get(color(c*4 + x, y))
    * = sprite(y) + floor(mod(y, 42) / 2)*3 + c "sprite"
    .byte b
}
