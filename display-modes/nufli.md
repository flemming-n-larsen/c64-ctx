---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "NUFLI: 320 x 200 hires with three free colors in 8 x 2 pixels, no flicker; tested code."
keywords: [NUFLI, NUIFLI, MUIFLI, new underlayed FLI, racing the beam, FLI bug cover, 320x200]
---

## facts
- NUFLI shows 320 × 200 hires pixels with three colors in every group of 8 × 2, without flicker. It is [UFLI](ufli.md) with two improvements:
- **New sprite colors every two lines.** `LDA #` + `STA` takes 6 cycles. In 6 cycles the beam draws 48 pixels: the width of one double sprite. So the program writes each sprite's color just before the beam gets there.
- **The FLI bug is covered.** Two normal sprites lie over columns 0–2: sprite 0 in hires, sprite 7 in multicolor behind it. Together they give four colors there.

| sprites | columns | mode |
|---|---|---|
| 0 | 0–2 | hires, 24 pixels |
| 1–6 | 3–38 | hires, 48 pixels each |
| 7 | 0–2 | multicolor, 24 pixels |

Column 39 has the bitmap only.

## pictures
![A striped sun in a dotted evening sky, over a purple grid. Colored bars at the left](../images/nufli.png)

The sun is in the sprites and changes color down the picture. The sky and the ground are the bitmap. The bars at the left are the two sprites that cover the FLI bug.

The right edge of the sun, eight times larger, with lines around each 8 × 2 group:

![Sky pixels are narrow, sun pixels are two wide](../images/nufli-zoom.png)

| lines | bitmap `1` | bitmap `0` | sprite |
|---|---|---|---|
| 60–61 | ![orange](../images/color-8.png) orange | ![red](../images/color-2.png) red | ![light red](../images/color-a.png) light red<br>![light red](../images/color-a.png) light red |
| 62–63 | ![orange](../images/color-8.png) orange | ![red](../images/color-2.png) red | ![light red](../images/color-a.png) light red<br>![light red](../images/color-a.png) light red |

Sprite colors change on the second line of a pair, so the two layers are one line apart.

## lookup — 44 cycles
Eight sprites leave cycles 11–54 of the second line, and 11–14 of the first.

| work | cycles |
|---|---:|
| six sprite colors, `LDA #` + `STA` | 36 |
| `$D018` for the next pair | 6 |
| `LDA #` for `$D011` | 2 |
| **second line** | **44** |
| `STA $D011` on the first line: the bad line starts after cycle 14 | 4 |

Nothing is left. Other work takes the place of colors:

| pair | other work | colors written |
|---|---|---:|
| before each character row | `$D011`, so the row starts with a normal bad line | 5 |
| once in 42 lines | Y of eight sprites | 0 |
| before line 128 | `$D011` and `$DD00` | 4 |

## facts — why 128 lines
- The picture needs 16 KB for matrices and bitmap alone, so the VIC bank changes at line 128.
- Each bank shows 8 matrices in turn, 16 lines for one round. Sprite rows repeat after 42 lines. No row of a sprite is needed twice in 128 lines, so 64 sprites are enough and no pointer is ever written.
- `$DD00` is written in cycle 55. The last character has been read then, and the sprite pointers have not.

## lookup — NUFLI file, `.nuf`, 23,042 bytes
From the RECOIL decoder. Offsets include the 2-byte load address.

| offset | content |
|---|---|
| `$2002` | 8 matrices for lines 0–127, in reverse order |
| `$4002` | bitmap for lines 0–127 |
| `$0002` | 4 matrices for lines 128–199 |
| `$1402` | bitmap for lines 128–199 |
| `$0402`, `$0482`, `$0802`, `$0882`, `$0C02`, `$0C82` | color table for sprites 1–6, one byte per pair of lines |
| `$1FF2`, `$1FF3`, `$1FF8`, `$1FF9` | colors over the FLI bug |

The high nibble of a table byte can choose another color register: one write of a pair can change a color over the FLI bug instead. NUIFLI is two such pictures in turn.

## examples
```kickass
// NUFLI: hires bitmap with new colors every two lines, over six wide sprites that also get
// new colors every two lines. Two more sprites cover the FLI bug area (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 187
.var glow  = List().add(1, 7, 10, 8, 2, 4, 6)    // the sun, from the top
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first line of the picture
.const SPRY  = 49                   // sprite rows change on lines 50, 52, 54, ...

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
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
    lda #$08                        // hires
    sta $d016
    ldx #15
!:  lda spritex,x
    sta $d000,x
    dex
    bpl !-
    ldx #7
!:  lda spritecolor,x
    sta $d027,x
    dex
    bpl !-
    lda #6
    sta $d025
    lda #7
    sta $d026
    lda #$3d
    sta $02                         // YSCROLL 5, see below
    lda #%01000000                  // sprite 6 starts at X = 288
    sta $d010
    lda #%11111111
    sta $d015
    sta $d017                       // double height: every row is shown on two lines
    sta $d01b                       // under the picture
    lda #%01111110                  // 1-6: 48 pixels wide, columns 3-38
    sta $d01d
    lda #%10000000                  // 0 (hires) and 7 (multicolor) cover columns 0-2
    sta $d01c
    lda #$3b                        // bitmap on, YSCROLL 3: line 51 is a normal bad line
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $3000,x
    jmp main
count:  .byte 0
nmi:
    rti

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
stable:                         //! pal: line=47 cycle=3 hits>=200
    lda #SPRY                       // set here: earlier, the sprites would also start in line 305
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now//! pal: line=50 cycle=54 hits>=200
    .for (var p = 0; p < 100; p++) {
        // Second line of pair p: 44 cycles, from cycle 11 to 54.
        // The sprite colors are written just before the beam reaches each sprite.
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 8; i++) sta $d001 + i*2
            lda #matrix(p + 1) << 4 | $08
            sta $d018
            wait(2)
        } else {
            .for (var c = 1; c <= colors(p); c++) {
                lda #spritecol(p + 1, c)
                sta $d027 + c
            }
            .if (mod(p, 4) == 3) {
                lda #$3b            // the next line gets a normal bad line
                sta $d011
            }
            lda #matrix(p + 1) << 4 | $08
            sta $d018               // colors and sprite pointers for the next pair
        }
        // First line of pair p + 1: only 4 cycles before the VIC-II takes the bus.
        .if (p >= 98) {
            wait(2 + 44)            // no bad line after line 247
        } else .if (p == 63) {
            lda #$00
            wait(3)
            sta $dd00               // writes in cycle 55, after the last character: bank $c000
        } else .if (mod(p, 4) == 3) {
            wait(2)
        } else {
            .if (mod(p, 4) == 0) {
                lda $02             // 1 cycle more, because the normal bad line came 1 earlier
            } else {
                lda #$38 | mod(FIRST + 2*p + 2, 8)
            }
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=07ad4848dbff3481
                                //! picture: images/nufli.png
                                //! zoom: images/nufli-zoom.png from=images/nufli.png area=236,91,32,24 scale=8 grid=8x2
    lda #$08
    sta $d018
    lda #$02
    sta $dd00
    .for (var c = 1; c <= 6; c++) {
        lda #spritecol(0, c)
        sta $d027 + c
    }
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

spritex:
    .byte 24, 0, 48, 0, 96, 0, 144, 0, 192, 0, 240, 0, <288, 0, 24, 0
spritecolor:
    .byte 2, 0, 0, 0, 0, 0, 0, 5

// ---- memory ----
// Bank $4000 holds lines 0-127, bank $c000 lines 128-199. Each has 8 matrices, a part of the
// bitmap, and 64 sprites. In 128 lines no row of a sprite is needed twice.
.function matrix(p) { .return mod(p, 8) }
.function top(n)    { .return n < 40 ? floor(n / 5)*16 + 10 + mod(n, 5) : $d0 + n - 40 }
.function bottom(n) { .return $80 + n }
// Sprite colors changed in this pair, from the left. Pairs with other work have no time for all.
.function colors(p) { .return p == 63 ? 4 : mod(p, 4) == 3 ? 5 : 6 }
// The Y registers move 42 lines down in these pairs. No color changes there.
.function newy(p) {
    .if (p == 5)  .return SPRY + 42
    .if (p == 26) .return SPRY + 84
    .if (p == 49) .return SPRY + 126
    .if (p == 69) .return SPRY + 168
    .return 0
}

// ---- picture: a sun in the sprites, sky and ground in the bitmap ----
.var bayer = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.var dusk  = List().add(0, 6, 4, 2, 8, 10, 7, 7)
.const HORIZON = 140
.function high(col, p) {            // color of 1 bits
    .return p < HORIZON / 2 ? dusk.get(floor(p / 10) + 1) : p < 80 ? 4 : 14
}
.function low(col, p)  { .return p < HORIZON / 2 ? dusk.get(floor(p / 10)) : 0 }
.function spritecol(q, c) {         // from white to blue, with mixed lines between
    .if (c == 0) .return 2
    .if (c == 7) .return 5
    .return glow.get(max(0, min(6, floor((q - 12) / 9 + mod(q*3, 4) / 4))))
}
.function sun(x, y) {
    .var dx = x - 168
    .var dy = y - 78
    .if (dx*dx + dy*dy > 3600 || y >= HORIZON) .return false
    .return y < 90 || mod(y - 90, 10) >= (y - 80) / 10      // gaps that grow
}
.function pixel(x, y) {
    .if (x < 24) .return 0
    .if (y < HORIZON) .return !sun(x - mod(x, 2), y) && mod(y, 20)*0.8 > bayer.get(mod(y, 4)*4 + mod(x, 4)) ? 1 : 0
    .var d = y - HORIZON + 4
    .if (y == HORIZON || y == 143 || y == 148 || y == 156 || y == 168 || y == 186) .return 1
    .return mod(floor((x - 168)*40 / d + 4000), 40) < 40 / d ? 1 : 0
}
.function under(c, y, i) {          // byte i of row y of sprite c
    .if (c == 0) .return mod(y, 2) == 0 ? %11000000 : %00000011
    .if (c == 7) .return %01101101
    .var v = 0
    .for (var b = 0; b < 8; b++) .eval v = v*2 + (sun(24 + (c - 1)*48 + i*16 + b*2, y) ? 1 : 0)
    .return v
}
.function spritedata(first, last) {
    .var l = List()
    .for (var i = 0; i < 64*64; i++) .eval l.add(0)
    .for (var p = first; p < last; p++) .for (var c = 0; c < 8; c++) .for (var y = 0; y < 2; y++) .for (var i = 0; i < 3; i++) {
        .eval l.set((matrix(p)*8 + c)*64 + mod(p + y, 21)*3 + i, under(c, 2*p + y, i))
    }
    .return l
}
.macro Matrices(bank, first, last, isTop) {
    .for (var m = 0; m < 8; m++) {
        .for (var p = first; p < last; p++) .if (matrix(p) == m) {
            * = bank + m*$400 + floor(p / 4)*40
            .fill 40, high(i, p) << 4 | low(i, p)
        }
        * = bank + m*$400 + $3f8
        .fill 8, isTop ? top(m*8 + i) : bottom(m*8 + i)
    }
}
.var data = spritedata(0, 64)
.for (var n = 0; n < 64; n++) {
    * = $4000 + top(n)*64
    .fill 64, data.get(n*64 + i)
}
.eval data = spritedata(64, 100)
* = $c000 + bottom(0)*64
    .fill 64*64, data.get(i)
Matrices($4000, 0, 64, true)
Matrices($c000, 64, 100, false)
.function bitmap(i) {
    .var x = mod(floor(i / 8), 40)*8
    .var y = floor(i / 320)*8 + mod(i, 8)
    .var v = 0
    .for (var b = 0; b < 8; b++) .eval v = v*2 + pixel(x + b, y)
    .return v
}
* = $6000
    .fill 5120, bitmap(i)
* = $e000 + 5120
    .fill 2880, bitmap(5120 + i)
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. That is all 320 × 200, with the covered columns.
- The test was seen to fail on a copy with `DELAY` = 190.

## links
- the simpler version: [ufli.md](ufli.md)
- sprites that change between hires and multicolor: [mufli.md](mufli.md)
- programs that make NUFLI pictures: [../tools/graphics-converters.md](../tools/graphics-converters.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeNuf` — MIT
- c64-wiki.com: [NUFLI](https://www.c64-wiki.com/wiki/NUFLI) — GFDL
