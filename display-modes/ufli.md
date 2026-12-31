---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "UFLI: hires bitmap with a bad line every two lines, over six wide sprites; tested code."
keywords: [UFLI, UIFLI, underlayed FLI, sprite underlay, FLI every two lines, 288 pixels]
---

## facts
- UFLI has a hires bitmap and a layer of six hires sprites **under** it. The sprites are twice as wide and twice as high, so six of them cover 288 pixels: columns 3–38.
- The bitmap gets new colors every two lines instead of every line. That leaves time for the sprites.
- A group of 8 × 2 pixels has three colors: two from the matrix, and the color of the sprite behind it.
- Sprite pixels are two pixels wide and one line high: the rows are doubled, but every second line shows another sprite pointer or row.

| bitmap pixel | sprite pixel | color from |
|---|---|---|
| `1` | any | matrix, high nibble |
| `0` | `1` | `$D027`–`$D02C`, one color per 48 pixels |
| `0` | `0` | matrix, low nibble |

## pictures
![Test pattern in all colors, with dotted columns](../images/ufli.png)

Columns 3 and 4, lines 0–7, sixteen times larger. The left half of each cell has bitmap `1`. The right half has `0`, and a dot from the sprite that moves on every line:

![Color blocks of two lines, with red dots two pixels wide](../images/ufli-zoom.png)

Column 3:

| lines | `1` | `0` | sprite 0 |
|---|---|---|---|
| 0–1 | ![cyan](../images/color-3.png) cyan | ![dark gray](../images/color-b.png) dark gray | ![red](../images/color-2.png) red |
| 2–3 | ![purple](../images/color-4.png) purple | ![medium gray](../images/color-c.png) medium gray | ![red](../images/color-2.png) red |
| 4–5 | ![green](../images/color-5.png) green | ![light green](../images/color-d.png) light green | ![red](../images/color-2.png) red |
| 6–7 | ![blue](../images/color-6.png) blue | ![light blue](../images/color-e.png) light blue | ![red](../images/color-2.png) red |

## lookup — two lines
Six sprites leave 48 cycles on a line, 7–54.

| line | cycles | work |
|---|---|---|
| second line of a pair | 7–54 | `$D018` for the next pair; sprite pointers or Y when needed |
| first line of a pair | 7–14 | `$D011`: bad line after cycle 14 |
| first line of a character row | — | normal bad line, so the row has no FLI bug here |

## lookup — file of UFLI, `.ufl`, 16,194 bytes unpacked
| offset, with the 2-byte load address | content |
|---|---|
| `$0002` | 60 sprites: 12 for every 40 lines |
| `$0FF1` | 1: each sprite has its own color, from `$0FF4`; otherwise one color, `$0FF2` |
| `$1002` | 4 matrices |
| `$2002` | bitmap |

UIFLI, `.uif`, is two UFLI pictures in turn.

## constraints
- Columns 0–2 have the FLI bug on three of four pairs, and no sprite. Column 39 has no sprite.
- Sprites need new Y registers every 42 lines, and new pointers every 40.

## examples
```kickass
// UFLI: hires bitmap, new colors every two lines, and six wide sprites under it (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 204
.const WINDOW = 48                  // free cycles on every second line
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
    ldx #11                         // six sprites side by side, 48 pixels each
!:  lda spritex,x
    sta $d000,x
    dex
    bpl !-
    ldx #5
!:  lda spritecolor,x
    sta $d027,x
    dex
    bpl !-
    lda #%00100000                  // sprite 5 starts at X = 288
    sta $d010
    lda #%00111111
    sta $d015
    sta $d017                       // double height: every row is shown on two lines
    sta $d01b                       // under the picture
    sta $d01d                       // double width
    lda #0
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
    .for (var i = 0; i < 6; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now//! pal: line=51 cycle=11 hits>=200
    .for (var p = 0; p < 100; p++) {
        // second line of pair p: 48 cycles
        .var free = WINDOW
        lda #matrix(p + 1) << 4 | $48
        sta $d018                   // colors and sprite pointers for the next pair
        .eval free -= 6
        .if (mod(p, 20) >= 16 && p < 96) {
            // Matrix of this pair is not needed for three pairs: next set of sprites
            .for (var c = 0; c < 6; c++) {
                lda #sprite(p + 4, c)
                sta $53f8 + matrix(p)*$400 + c
            }
            .eval free -= 36
        }
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 6; i++) sta $d001 + i*2
            .eval free -= 26
        }
        .if (mod(p, 4) == 3) {
            lda #$3b                // the next line gets a normal bad line
            sta $d011
            .eval free -= 6
        }
        wait(free)
        // first line of pair p + 1: 9 cycles before the VIC-II may take the bus
        .if (p >= 98) {
            wait(48)                // no bad line after line 247
        } else .if (mod(p, 4) == 3) {
            wait(5)
        } else {
            wait(2)
            lda #$38 | mod(FIRST + 2*p + 2, 8)
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=e5f04c9aad71818c
                                //! picture: images/ufli.png
                                //! zoom: images/ufli-zoom.png from=images/ufli.png area=56,35,16,8 scale=16 grid=8x2
    .for (var p = 0; p < 4; p++) .for (var c = 0; c < 6; c++) {
        lda #sprite(p, c)           // pointers for the top again
        sta $53f8 + matrix(p)*$400 + c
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

spritex:                            // columns 3-38
    .fill 12, mod(i, 2) == 0 ? <(48 + 24*i) : 0
spritecolor:
    .byte 2, 5, 6, 7, 4, 3

// ---- picture ----
.function matrix(p) { .return mod(p, 4) }
// 60 sprites: a new set of 12 every 40 lines. In a set, pairs use two groups of 6 in turn.
.function sprite(p, c) { .return floor(p / 20)*12 + mod(p, 2)*6 + c }
// The Y registers move 42 lines down in these pairs.
.function newy(p) {
    .if (p == 5)  .return SPRY + 42
    .if (p == 26) .return SPRY + 84
    .if (p == 48) .return SPRY + 126
    .if (p == 68) .return SPRY + 168
    .return 0
}
// One sprite byte is two characters wide. The dot moves on every line.
.function under(y) { .return mod(y, 2) == 0 ? %00010001 : %00100010 }

.var sprites = List()
.for (var i = 0; i < 60*64; i++) .eval sprites.add(0)
.for (var p = 0; p < 100; p++) .for (var c = 0; c < 6; c++) .for (var l = 0; l < 2; l++) .for (var i = 0; i < 3; i++) {
    .eval sprites.set(sprite(p, c)*64 + mod(p + l, 21)*3 + i, under(2*p + l))
}
* = $4000 "Sprites"
    .fill sprites.size(), sprites.get(i)
.for (var m = 0; m < 4; m++) {
    * = $5000 + m*$400 "Matrix"
    .for (var i = 0; i < 1000; i++) {
        .var c = mod(mod(i, 40) + floor(i / 40)*4 + m, 16)
        .byte c << 4 | mod(c + 8, 16)
    }
}
* = $6000 "Bitmap"
    .fill 8000, %11110000
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- The test was seen to fail on a copy with `DELAY` = 203.

## links
- new sprite colors too, and the full width: [nufli.md](nufli.md)
- hires or multicolor sprites: [mufli.md](mufli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeUfl`, `DecodeUif` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
