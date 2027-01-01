---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Super Hires: hires bitmap plus two layers of hires sprites, four colors at full resolution."
keywords: [SH, super hires, SHI, ISH, hires sprite overlay, sprite layers, sprite rows]
---

## facts
- Super Hires puts two layers of hires sprites on top of a hires bitmap. Every pixel is one of four colors, at full resolution, without FLI and without flicker.
- Four sprites side by side cover 96 pixels. The other four lie at the same places and form the second layer. That is why the picture is only 96 pixels wide.
- Each sprite has its own color, so the two layer colors can change every 24 pixels.
- Eight rows of 21 lines make 168 lines. The sprites are used again in every row.

| pixel | color from | in the example |
|---|---|---|
| upper sprite has a `1` | `$D027`–`$D02A` | ![white](../images/color-1.png) white |
| else lower sprite has a `1` | `$D02B`–`$D02E` | ![light blue](../images/color-e.png) light blue |
| else bitmap has a `1` | matrix, high nibble | ![blue](../images/color-6.png) blue |
| else | matrix, low nibble | ![black](../images/color-0.png) black |

## pictures
![A shaded ball in white and blues, with fine dots](../images/sh.png)

A part of the ball, eight times larger. All dots are one hires pixel:

![White, light blue, blue and black pixels mixed](../images/sh-zoom.png)

## facts — new sprites every 21 lines
- Eight new pointers must be in place between two lines. There is no time to write them there.
- The program has two matrices with the same colors. One is shown; the next eight pointers are written into the other. On the last line of a row, one `$D018` write changes all pointers together.
- That write must land after the pointers for the line are read, cycle 11, and before the next reading, cycle 58. With eight sprites on a bad line that is not possible.
- So no row may end on a bad line. Rows are 21 lines and bad lines 8 apart, so one of eight rows always does. With the picture from line 60 it is the last row, where nothing follows.
- Y can be written while a sprite is shown: it only looks at Y again when it has ended.

## lookup — formats
From the RECOIL decoders:

| file | size | sprite layers | frames |
|---|---|---:|---:|
| `.sh1` | 96 × 168 | 2 | 1 |
| `.sh2` | 192 × 168 | 1, eight sprites wide | 1 |
| `.shs` | 320 × 200, with sprites on 96 × 168 of it | 2 | 1 |
| `.shi`, SHI | 96 × 200 | 2 | 2 |
| `.esh` | 192 × 200 | 1 | 2 |
| `.ish` | 320 × 200, with sprites on 96 × 200 of it | 2 | 2 |

## examples
```kickass
// Super Hires: hires bitmap with two layers of hires sprites on top. 96 x 168 pixels (PAL).
.const COL   = 14                   // left column of the picture
.const FIRST = 60                   // first raster line. A row of sprites must not end on a bad
                                    // line; with 60, only the last row does, and there it is fine
.const SPRITES = $20                // pointer of the first sprite, $4800
.const ROWS  = 8                    // 8 rows of sprites, 21 lines each
.const EXTRA = FIRST + 3            // while row 0 is shown

BasicUpstart2(start)
//! run: cycles=9000000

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
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d010
    sta $d017
    sta $d01b                       // sprites in front of the picture
    sta $d01c                       // hires
    sta $d01d
    lda #$3b
    sta $d011
    lda #$08
    sta $d016
    ldx #7
!:  lda spritecolor,x
    sta $d027,x
    dex
    bpl !-
    .for (var i = 0; i < 8; i++) {  // 0-3 are the upper layer, 4-7 the lower, at the same places
        lda #24 + COL*8 + mod(i, 4)*24
        sta $d000 + i*2
    }
    lda #$ff
    sta $d015
    lda #EXTRA
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:
    inc count
    bne main
    inc $3000,x
    jmp main
count:  .byte 0
event:  .byte 0
nmi:
    rti

// On the last line of a row: change to the other matrix. It has the same colors, but other
// sprite pointers. Then prepare the row after, in the matrix that is not shown.
irq:                            //! pal: line=63-229 hits>=1000
    pha
    txa
    pha
    ldx event
    lda d018,x
    sta $d018                       // before cycle 58
    lda matrix,x
    sta target + 2
    lda firstsprite,x
    ldx #0
    clc
target:
    sta $43f8,x                     // eight pointers
    adc #1
    inx
    cpx #8
    bne target
    ldx event
    lda ypos,x                      // sprites that are running do not look at Y
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    inx
    cpx #ROWS + 1
    bne !+
    ldx #0
!:  stx event
    lda line,x
    sta $d012
shown:                          //! pal: line=66-232 hits>=1000
                                //! image: pal=b40be2f8fe27a0fe
                                //! picture: images/sh.png
                                //! zoom: images/sh-zoom.png from=images/sh.png area=196,104,40,32 scale=8 grid=8x8
    asl $d019
    pla
    tax
    pla
    rti

// Event 0 is the extra one, 1-7 show row 1-7, and 8 goes back to row 0.
line:        .fill ROWS + 1, i == 0 ? EXTRA : FIRST + i*21 - 1 + (i == ROWS ? 2 : 0)
d018:        .fill ROWS + 1, mod(i, 2) == 0 ? $08 : $18
matrix:      .fill ROWS + 1, mod(i, 2) == 0 ? $47 : $43
firstsprite: .fill ROWS + 1, SPRITES + mod(i + 1, ROWS)*8
ypos:        .fill ROWS + 1, FIRST - 1 + (i >= ROWS - 1 ? 0 : i + 1)*21
spritecolor: .byte 1, 1, 1, 1, 14, 14, 14, 14

// ---- picture: a ball with four brightness levels, mixed with a 4 x 4 pattern ----
.var bayer = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.function level(x, y) {
    .var dx = (x - 47.5) / 46
    .var dy = (y - 83.5) / 46
    .var d = dx*dx + dy*dy
    .if (d >= 1) .return 0
    .var light = max(0, -0.45*dx - 0.55*dy + 0.7*sqrt(1 - d))
    .return min(3, floor(light*2.9 + bayer.get(mod(y, 4)*4 + mod(x, 4)) / 16 + 0.15))
}
.function bits(col, y, wanted) {
    .var v = 0
    .for (var x = 0; x < 8; x++) .eval v = v*2 + (level(col*8 + x, y) == wanted ? 1 : 0)
    .return v
}
.var sprites = List()
.for (var i = 0; i < 64*64; i++) .eval sprites.add(0)
.for (var y = 0; y < ROWS*21; y++) {
    .var r = floor(y / 21)
    .for (var c = 0; c < 12; c++) {
        .var o = r*8*64 + floor(c / 3)*64 + mod(y, 21)*3 + mod(c, 3)
        .eval sprites.set(o, bits(c, y, 3))         // upper layer
        .eval sprites.set(o + 4*64, bits(c, y, 2))  // lower layer
    }
}
* = $4800 "Sprites"
    .fill sprites.size(), sprites.get(i)
* = $4000 "Matrix 0"
    .fill 1000, $60                 // 1 bits blue, 0 bits black
    .fill 24, i < 16 ? 0 : SPRITES + i - 16
* = $4400 "Matrix 1"
    .fill 1000, $60
* = $6000 "Bitmap"
    .for (var i = 0; i < 1000; i++) .for (var l = 0; l < 8; l++) {
        .var c = mod(i, 40) - COL
        .var y = floor(i / 40)*8 + l + 51 - FIRST
        .byte c >= 0 && c < 12 && y >= 0 && y < ROWS*21 ? bits(c, y, 1) : 0
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- The test was seen to fail on a copy with `FIRST` = 59, where a row ends on a bad line.

## links
- with new colors on every line: [shfli.md](shfli.md)
- sprites used several times: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)
- two pictures in turn: [interlace.md](interlace.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeSh1`, `DecodeSh2`, `DecodeShs`, `DecodeShi`, `DecodeEsh`, `DecodeIsh` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
