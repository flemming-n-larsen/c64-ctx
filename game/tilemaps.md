---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Build a level from tiles, and ask what is at a place, for collisions."
keywords: [tile map, tiles, level data, background collision, map]
---

## facts
- A level of characters is large: 160 × 96 is 15360 bytes. With tiles of 4 × 4 characters the map is 40 × 24 = 960 bytes, plus 16 bytes for each kind of tile.
- `expand` writes the whole level as characters once, when it starts. Drawing and collisions are then simple and fast. It costs the 15360 bytes.
- `charat` tells which character is at a place in pixels. Number the characters so that all solid ones stand together; then one `CMP` tells if something is a floor.
- Each character has a fixed color here, so the map needs no color data.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `charat` | the character at a place in the level | `px`, `py`, two bytes each | A | 54 | 91–93 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| data | bytes here |
|---|---:|
| map, one byte per tile | 960 |
| 8 tiles of 16 characters | 128 |
| colors of 12 characters | 12 |
| 12 characters | 96 |
| the level as characters | 15360 |

## examples
![Hills with grass, trees, clouds and a ladder](../images/tilemap.png)

The routines stand first, then the data of the level, then the test.

```kickass
BasicUpstart2(start)
//! run: cycles=13000000

.const TILES_X = 40             // the level: 40 x 24 tiles of 4 x 4 characters = 160 x 96 characters
.const TILES_Y = 24
.const WIDTH   = TILES_X * 4
.const LEVEL   = $4000          // 160 x 96 characters, up to $7bff
.const CHARSET = $2800
.const SCREEN  = $0400

.const px   = $f7               // a place in the level in pixels: two bytes each, low byte first
.const py   = $f9
.const from = $fb
.const to   = $fd

* = $0810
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

// Which character is at px, py? In A. For collisions: is it floor, wall or gem?
charat: {
    lda py+1                    // row = py / 8, 0 to 95
    sta high
    lda py
    lsr high
    ror
    lsr high
    ror
    lsr high
    ror
    tay
    lda rowlow,y
    sta from
    lda rowhigh,y
    sta from+1
    lda px+1                    // column = px / 8, 0 to 159
    sta high
    lda px
    lsr high
    ror
    lsr high
    ror
    lsr high
    ror
    tay
    lda (from),y
    rts
high: .byte 0
}
charat_end:
rowlow:  .fill 96, <(LEVEL + i * WIDTH)
rowhigh: .fill 96, >(LEVEL + i * WIDTH)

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

// ---- test: every character of the level, asked for with charat, against the map ----
.const n = $02
.const m = $03
.const want = $04
.const across = $06
.const VIEWX = 26               // the part that is shown at the end
.const VIEWY = 19
.errorif charat_end - charat != 54, "size"

start:
    TestInit()
    jsr expand
    lda #0
    sta m
allrows:
    lda #0
    sta n
allcolumns:
    lda #0                      // px = n * 8 + 5, py = m * 8 + 2
    sta px+1
    sta py+1
    lda n
    .for (var i = 0; i < 3; i++) {
        asl
        rol px+1
    }
    ora #5
    sta px
    lda m
    .for (var i = 0; i < 3; i++) {
        asl
        rol py+1
    }
    ora #2
    sta py
    Timed(charat)
    sta want
    lda m                       // map row = m / 4
    lsr
    lsr
    tax
    lda maplow,x
    sta across
    lda maphigh,x
    sta across+1
    lda n
    lsr
    lsr
    tay
    lda (across),y              // the tile there
    asl
    asl
    asl
    asl
    sta want+1
    lda m
    and #3
    asl
    asl
    ora want+1
    sta want+1
    lda n
    and #3
    ora want+1
    tax
    lda tilechars,x
    cmp want
    Equal()
    inc n
    lda n
    cmp #160
    beq !+
    jmp allcolumns
!:  inc m
    lda m
    cmp #96
    beq !+
    jmp allrows
!:  Cycles(91, 93)

    ldx #colors.size() * 8 - 1  // show a part of the level
!:  lda charset,x
    sta CHARSET,x
    dex
    cpx #$ff
    bne !-
    .for (var y = 0; y < 25; y++) {
        ldx #39
    !:  ldy LEVEL + (VIEWY + y) * WIDTH + VIEWX,x
        tya
        sta SCREEN + y * 40,x
        lda charcolor,y
        sta $d800 + y * 40,x
        dex
        bpl !-
    }
    lda #SCREEN / $0400 << 4 | CHARSET / $0800 << 1
    sta $d018
    lda #6
    sta $d021
    lda #$1b
    sta $d011
    jsr test_frame
    lda #0
    sta $d020
show:
    jsr test_line
passed:                         //! pal: line=100 hits>=100
    lda #251
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! image: pal=5973eb5250389ba4
                                //! picture: images/tilemap.png
    jmp show
maplow:  .fill TILES_Y, <(map + i * TILES_X)
maphigh: .fill TILES_Y, >(map + i * TILES_X)
charset: .fill chars.size(), chars.get(i)

#import "measure.asm"
```

## constraints
- A level as characters MUST fit in free memory. For larger levels, keep the tiles and draw only the new row or column from them.
- A tile number MUST be 0 to 15 in `expand`, because tile number × 16 has to fit in one byte.
- `px` MUST be under 1280 and `py` under 768: the routine does not check it.
- The width of 4 characters makes the numbers easy: shifts instead of multiplications.

## verification
- Covers: the routines, their cycles and the picture, on PAL in VICE. Real hardware has not been run.
- All 15360 characters: `charat` on the finished level gives the same as a separate way through the map and the tiles.
- The picture was compared with a separate model of map, tiles and characters: 0 wrong pixels.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that writes three of the four rows in each tile.

## links
- positions where the high byte is the tile: [positions.md](positions.md)
- move over the level: [scrolling.md](scrolling.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- sprites against the background: [../sprites/collisions.md](../sprites/collisions.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: Cadaver, [Rant 4: multidirectional scrolling and game world](https://codebase64.net/doku.php?id=base:rant4) — CC BY-NC-SA 4.0. The code and graphics are this repository's own.
