---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "MUFLI: like UFLI, but sprites switch between hires and multicolor every two lines."
keywords: [MUFLI, MUIFLI, multicolor underlayed FLI, D01C per line, multicolor underlay]
---

## facts
- MUFLI is [UFLI](ufli.md) where each of the six sprites gets a new color **and** a new mode, hires or multicolor, every two lines.
- A multicolor sprite adds three colors instead of one: its own, and `$D025` and `$D026`, which all sprites share. Its pixels are four pixels wide, because the sprites are doubled.
- A group of 8 × 2 pixels can then show five colors: two from the matrix and three from the sprite.
- There is no sprite over the FLI bug: the picture is 296 pixels wide.

| sprite pixels | in hires | in multicolor |
|---|---|---|
| `00` | bitmap color `0` | bitmap color `0` |
| `01` | own color in the right half | `$D025` |
| `10` | own color in the left half | own color |
| `11` | own color | `$D026` |

## pictures
![Test pattern in all colors](../images/mufli.png)

Columns 7–10, lines 0–15, eight times larger. Column 9 begins sprite 2. The two sprites are in different modes, and change mode every two lines:

![Dots of two and four pixels in different colors](../images/mufli-zoom.png)

Sprite 1, columns 3–8. `$D025` is ![white](../images/color-1.png) white and `$D026` ![black](../images/color-0.png) black:

| lines | mode | own color |
|---|---|---|
| 0 | hires | ![cyan](../images/color-3.png) cyan |
| 1–2 | multicolor | ![purple](../images/color-4.png) purple |
| 3–4 | hires | ![green](../images/color-5.png) green |
| 5–6 | multicolor | ![blue](../images/color-6.png) blue |

## facts — two cycles for the right numbers
- The six sprites have numbers 1–6, not 0–5. The VIC-II reads sprite 1 two cycles later than sprite 0, so the CPU gets cycles 55 and 56 between the bad line and the sprites.
- The cycles are moved, not won: see [../sprites/cost.md](../sprites/cost.md). With them, the `$D01C` write is done before the beam reaches the first sprite.

| work in 50 cycles | cycles |
|---|---:|
| `$D01C` | 6 |
| six sprite colors | 36 |
| `$D018` | 6 |
| padding | 2 |

## lookup — MUFLI file, `.muf`, 21,826 bytes
From the RECOIL decoder. Offsets include the 2-byte load address.

| offset | content |
|---|---|
| `$1202` | sprite modes, one byte per pair of lines |
| `$0302` and on | sprite colors, one byte per pair of lines |
| `$1EF2`, `$1EF3` | shared sprite colors |
| `$3F02` | bitmap for lines 0–127 |

MUIFLI, `.mui`, 44,034 bytes, is two MUFLI pictures in turn.

## examples
```kickass
// MUFLI: hires bitmap with new colors every two lines, over six wide sprites. Each of them gets
// a new color, and can change between hires and multicolor, every two lines (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 196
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
    lda #1                          // shared sprite colors: white and black
    sta $d025
    lda #0
    sta $d026
    lda #%01000000                  // sprite 6 starts at X = 288
    sta $d010
    lda #%01111110                  // sprites 1-6, columns 3-38
    sta $d015
    sta $d017                       // double height: every row is shown on two lines
    sta $d01b                       // under the picture
    sta $d01d                       // double width
    lda #modes(0)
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
rows:                               // line 51 has its normal bad line now//! pal: line=51 cycle=11 hits>=200
    .for (var p = 0; p < 100; p++) {
        // Second line of pair p: 50 cycles: 55 and 56 of the line before, and 9-56.
        // The sprite colors are written just before the beam reaches each sprite.
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 8; i++) sta $d001 + i*2
            lda #matrix(p + 1) << 4 | $08
            sta $d018
            wait(10)
        } else {
            lda #modes(p + 1)
            sta $d01c               // hires or multicolor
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
        // First line of pair p + 1: only 6 cycles before the VIC-II takes the bus.
        .if (p >= 98) {
            wait(2 + 46)            // no bad line after line 247
        } else .if (p == 63) {
            lda #$00
            nop
            sta $dd00               // writes in cycle 56, after the last character: bank $c000
            wait(3)
        } else .if (mod(p, 4) == 3) {
            wait(2 + 3)
        } else {
            .if (newy(p) == 0) wait(2)
            lda #$38 | mod(FIRST + 2*p + 2, 8)
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=b20e82486d56bfaf
                                //! picture: images/mufli.png
                                //! zoom: images/mufli-zoom.png from=images/mufli.png area=88,35,32,16 scale=8 grid=8x2
    lda #modes(0)
    sta $d01c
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
    .byte 0, 0, 0, 0, 0, 0, 0, 0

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

// ---- picture ----
.function modes(q)          { .return mod(q, 2) == 0 ? %01010100 : %00101010 }
.function high(col, p)      { .return mod(col + p, 16) }
.function low(col, p)       { .return mod(col + p + 8, 16) }
.function spritecol(q, c)   { .return mod(q + 2*c + 1, 16) }
.var dots = List().add(%00010001, %00110011, %00100010, %00010001)
.function under(c, y, i)    { .return dots.get(mod(y, 4)) }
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
.function bitmap(i) { .return mod(floor(i / 8), 40) < 3 ? 0 : %11110000 }
* = $6000
    .fill 5120, bitmap(i)
* = $e000 + 5120
    .fill 2880, bitmap(5120 + i)
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- The test was seen to fail on a copy with `DELAY` = 199.

## links
- one mode, one color per sprite: [ufli.md](ufli.md)
- the FLI bug covered: [nufli.md](nufli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeMuf`, `DecodeMui` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
