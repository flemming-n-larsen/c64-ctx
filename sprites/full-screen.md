---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Cover the whole width and nearly all lines, borders too, with 88 sprite fields; tested."
keywords: [sprites over whole screen, sprite wall, full width sprites, sprites in all borders, 88 sprites]
---

## facts
- Eight sprites with double width are 8 × 48 = 384 pixels: the whole width of the PAL picture in VICE, side borders included.
- The same eight sprites are used again every 21 lines. 11 rows cover 231 lines, from line 36 to 266: 88 fields.
- Every field has its own image, and could have its own color. The example gives each row one color.
- There is no text or bitmap behind the sprites, because the program removes all bad lines.

## pictures
![A balloon with the C= sign in 11 colors over the whole picture, divided by dotted lines into 8 x 11 fields](../images/sprite-full-screen.png)

| what | meaning |
|---|---|
| dotted lines | the edges of the 88 fields |
| solid frame | the normal 320 × 200 screen |
| striped area | the border on a normal screen |
| ![light blue](../images/color-e.png) light blue<br>above and below | the border color, on lines without sprites |

## sequence — one line, 46 cycles
Eight sprites take 17 of the 63 cycles.

| cycles | work |
|---:|---|
| 12 | `DEC $D016`, `INC $D016`: opens the side border |
| 34 | one of the jobs below, or waiting |

| line of the row | job |
|---:|---|
| 2 | Y of all sprites, for the next row |
| 3–4 | pointers of the next row, into the screen that is not in use |
| 20, the last | `$D018` changes all pointers with one write; then colors of sprites 0–3, just after the beam has passed them |
| 0 of the next row | colors of sprites 4–7, before the beam gets there |

| raster line | job |
|---:|---|
| 47 and 49 | display off and on again: no bad lines in this frame ([../effects/no-bad-lines.md](../effects/no-bad-lines.md)) |
| 249 | 24 rows: the bottom border stays open |

## constraints
- **No text and no bitmap** at the same time. On a bad line with eight sprites the CPU stands still at the moment when the side border must be opened.
- **The CPU is busy** on all 231 lines. Only the 34 cycles per line can be used, in fixed portions. The rest of the frame, about 70 lines, is free for music and movement.
- **Double width:** one dot is two pixels wide. With normal width eight sprites cover 192 pixels.
- **One color per field** in hires. Multicolor sprites give three, but with double width their dots are four pixels wide.
- Memory: 88 images take 5,632 bytes.
- The first `DEC $D016` must start on one exact cycle. Of the delays 323–330 only 328 gave a right picture.
- The timing is for PAL.

## examples
```kickass
// Sprites over the whole visible PAL width, 384 pixels, and 231 lines, borders included:
// 88 fields from eight hardware sprites.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 28                       // irq1; stable point two lines later
.const SPRY  = 35                       // the first sprite line is 36
.const ROWS  = 11
.const DELAY = 328
.const FRAME = 14                       // border color, also above and below the sprites
.const PTR   = IMAGES/64
.const colors = List().add(4, 14, 3, 13, 7, 1, 7, 10, 8, 2, 9)

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), NOP
}
.function matrix(row) {                 // two screens in turn, only their pointers are used
    .return mod(row, 2) == 0 ? $0400 : $0c00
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
    lda #0
    sta $3fff                           // shown in the open border
    sta $d017
    sta $d01b
    sta $d01c
    lda #FRAME
    sta $d020
    sta $d021
    ldx #7
!:  txa
    asl
    tay
    lda xpos,x                          // edge to edge, 48 pixels apart
    sta $d000,y
    dex
    bpl !-
    lda #%11000001                      // sprites 0, 6 and 7 have X above 255
    sta $d010
    lda #$ff
    sta $d01d                           // double width
    sta $d015
    jsr first
    lda #$1b
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                                   // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $3e00,x
    jmp main
nmi:
    rti

first:                                  // pointers and colors of the first row
    .for (var c = 0; c < 8; c++) {
        lda #PTR + c
        sta matrix(0) + $3f8 + c
    }
    lda #colors.get(0)
    .for (var c = 0; c < 8; c++) sta $d027 + c
    lda #$14
    sta $d018
    rts
xpos:   .fill 8, <(i == 0 ? 496 : i*48 - 8)

// What to do in the 34 free cycles of picture line v
.macro work(v) {
    .var row  = floor(v/21)
    .var r    = mod(v, 21)
    .var line = SPRY + 1 + v
    .var n    = 34
    .if (v == 0) {
        lda #0                          // black behind the sprites
        sta $d021
        .eval n -= 6
    }
    .if (v == ROWS*21 - 1) {
        lda #FRAME
        sta $d021
        .eval n -= 6
    }
    .if (line == 47 || line == 49 || line == 249 || line == 253) {
        // display off in line 48: no bad lines. 24 rows in line 249: open bottom border.
        lda #(line == 47 ? $0b : line == 249 ? $13 : $1b)
        sta $d011
        .eval n -= 6
    }
    .if (row < ROWS - 1) {
        .if (r == 2) {                  // Y of the next row
            lda #SPRY + (row + 1)*21
            .for (var c = 0; c < 8; c++) sta $d001 + c*2
            .eval n -= 34
        }
        .if (r == 3 || r == 4) {        // its pointers, in the screen that is not shown
            .for (var c = (r - 3)*4; c < (r - 2)*4; c++) {
                lda #PTR + (row + 1)*8 + c
                sta matrix(row + 1) + $3f8 + c
                .eval n -= 6
            }
        }
        .if (r == 20) {                 // last line: all pointers change with one write
            lda #(matrix(row + 1) >> 6) | 4
            sta $d018
            .eval n -= 6
            .for (var c = 0; c < 4; c++) {      // the beam has passed these sprites
                lda #colors.get(row + 1)
                sta $d027 + c
                .eval n -= 6
            }
        }
    }
    .if (row > 0 && r == 0) {           // and has not reached these
        .for (var c = 4; c < 8; c++) {
            lda #colors.get(row)
            sta $d027 + c
            .eval n -= 6
        }
    }
    wait(n)
}

* = $4000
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
    lda #SPRY
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    wait(DELAY)
lines:
    .for (var v = 0; v < ROWS*21; v++) {
        dec $d016                       // 38 columns just when the border would start
        inc $d016
        work(v)
    }
    dec $d016
    inc $d016
finished:                       //! pal: line=266 cycle=62 hits>=100
                                //! image: pal=0105c21b255975c6
                                //! picture: images/sprite-full-screen.png
    jsr first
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

// The picture: 192 x 231 dots, each two pixels wide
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
    .if (v == 0 || v == ROWS*21 - 1) .return 1                          // hides the change of $D021
    .var grid = (mod(u, 24) == 0 && mod(v, 2) == 0) || (mod(v, 21) == 0 && mod(u, 2) == 0) ? 1 : 0
    .var x = u*2 - 32                                                   // place on the normal screen
    .var y = v + SPRY + 1 - 51
    .var b = balloon((x + 0.5 - 160)/2.7 + 47.5, (v - 3)/2.7)
    .if (b == 1) .return 1 - grid
    .if (x < 0 || x >= 320 || y < 0 || y >= 200) .eval b = mod(u + v, 4) == 0 ? 1 : 0   // stripes
    .if ((x == 0 || x == 318) && y >= 0 && y < 200) .return 1            // edge of the normal screen
    .if ((y == 0 || y == 199) && x >= 0 && x < 320) .return 1
    .return max(b, grid)
}

* = $2000
IMAGES:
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
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- The test was seen to fail on a copy with `DELAY` = 329.

## links
- a large object that moves over text: [giant-object.md](giant-object.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
