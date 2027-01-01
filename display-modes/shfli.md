---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "SHFLI: hires FLI under two sprite layers, eight sprites and a bad line on every line."
keywords: [SHFLI, SHIFLI, SHF-XL, super hires FLI, FLI with sprites, late bad line]
---

## facts
- SHFLI is [Super Hires](sh.md) with a bitmap in hires FLI, [AFLI](afli.md). Two of the four colors are new on every line.
- Eight sprites and a whole bad line leave the CPU 1 cycle per line. SHFLI starts the bad line **late**, at column 12, so the VIC-II reads only the last 28 characters and the CPU gets 16 cycles.
- 16 cycles are just enough: `LDA #` + `STA` for `$D018` and `$D011` take 12, and one `STY` moves one sprite down for the next row.
- The price: nothing new can be shown left of column 12, and columns 12–14 have the FLI bug. That leaves room for a picture of 96 pixels, from column 15.

| | free cycles | from–to |
|---|---:|---|
| line with 8 sprites | 44 | 11–54 |
| the same with a bad line from column 12 | 16 | 11–26 |

## pictures
![A gray ball in front of a sky with thin color lines, and a gray bar at the left](../images/shfli.png)

The gray bar is the FLI bug. The edge of the ball, eight times larger:

![Fine gray dots of the ball, and a new sky color on every line](../images/shfli-zoom.png)

The ball has one color from each source. The sky is the `0` pixels of the bitmap:

| pixel | color from | in the example |
|---|---|---|
| upper sprites | `$D027`–`$D02A` | ![white](../images/color-1.png) white |
| lower sprites | `$D02B`–`$D02E` | ![medium gray](../images/color-c.png) medium gray |
| bitmap `1` | matrix of the line, high nibble | ![dark gray](../images/color-b.png) dark gray |
| bitmap `0` | matrix of the line, low nibble | line 60 ![purple](../images/color-4.png) purple<br>61 ![red](../images/color-2.png) red |

## facts — 64 sprites without writing a pointer
- FLI shows another matrix on each of 8 lines, and every matrix has its own eight sprite pointers. So eight sets of sprites are shown in turn.
- Sprite rows repeat after 21 lines, matrices after 8. Together they repeat only after 168 lines: no row of a sprite is needed twice before that.
- One line is lost because pointers are read at the end of the line before. The picture has 167 lines.
- The 64 sprites lie in parts of the bitmap and of the matrices that are not seen.

## lookup — formats
From the RECOIL decoders:

| file | size | content |
|---|---|---|
| `.shf` | 96 × 167 | SHFLI; one color for each sprite layer |
| `.sif`, SHIFLI | 96 × 167 | two SHFLI pictures in turn |
| `.shx`, SHF-XL | 144 × 168 | six sprites side by side, one layer |

## constraints
- Every cycle between the lines is used. A program can do nothing else while the picture is drawn.

## examples
```kickass
// SHFLI: hires FLI with two layers of hires sprites on top, 96 x 167 pixels (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 220
.const COL   = 15                   // left column of the picture
.const LINES = 167
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 52                   // first line of the picture
.const SPRY  = FIRST - 1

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
    lda #%11111111                  // 0-3 are the upper layer, 4-7 the lower, at the same places
    sta $d015
    lda #0
    sta $d010
    sta $d017
    sta $d01b                       // in front of the picture
    sta $d01c                       // hires
    sta $d01d
    .for (var i = 0; i < 8; i++) {
        lda #24 + COL*8 + mod(i, 4)*24
        sta $d000 + i*2
        lda #i < 4 ? 1 : 12         // upper layer white, lower layer medium gray
        sta $d027 + i
    }
    lda #$3b                        // bitmap on; line 51 is a normal bad line
    sta $d011
    lda #$08                        // matrix 0
    sta $d018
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
    lda #$3b
    sta $d011
    lda #SPRY
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:                           //! pal: line=51 cycle=11 hits>=200
    .for (var y = 0; y < LINES; y++) {      // 16 cycles per line are free, 11-26
        lda #matrix(y + 1) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + y, 8)
        .if (sprite(y) >= 0) {
            sty $d001 + sprite(y)*2 // one sprite per line is moved 21 lines down
        } else .if (mod(y, 21) == 0) {
            ldy #SPRY + 21 + y
            nop
        } else {
            wait(4)
        }
        sta $d011                   // the bad line starts here, at column 12
    }
    lda #$7b                        // ECM with bitmap: black below the picture
    sta $d011
    lda #$08
    sta $d018
frameend:                       //! pal: line=219 hits>=200
                                //! image: pal=86b63e176e48db97
                                //! picture: images/shfli.png
                                //! zoom: images/shfli-zoom.png from=images/shfli.png area=216,66,32,24 scale=8 grid=8x8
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


.function matrix(y) { .return mod(y, 8) }
.function sprite(y) { .var n = mod(y, 21) - 1; .return n >= 0 && n < 8 && y < 147 ? n : -1 }

// ---- memory: 64 sprites in the parts of the bitmap and of matrix 1-7 that are not seen ----
.var blocks = List()
.for (var m = 1; m < 8; m++) .eval blocks.add(m*16 + 14)
.for (var b = $80; b < $100; b++) {
    .var a = (b - $80)*64
    .var ok = true
    .for (var i = a; i < a + 64; i++) {
        .var c = mod(floor(i / 8), 40)
        .if (i >= 8000 || (i < 21*320 && c >= COL && c < COL + 12)) .eval ok = false
    }
    .if (ok && blocks.size() < 64) .eval blocks.add(b)
}
.errorif blocks.size() < 64, "no room for the sprites"

// ---- picture: a gray ball in front of an evening sky with a color per line ----
.var bayer = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.function level(x, y) {
    .var dx = (x - 47.5) / 46
    .var dy = (y - 83.5) / 46
    .var d = dx*dx + dy*dy
    .if (d >= 1) .return 0
    .var light = max(0, -0.45*dx - 0.55*dy + 0.7*sqrt(1 - d))
    .return min(3, 1 + floor(light*1.9 + bayer.get(mod(y, 4)*4 + mod(x, 4)) / 16))
}
.function bits(col, y, wanted) {
    .var v = 0
    .for (var x = 0; x < 8; x++) .eval v = v*2 + (level(col*8 + x, y) == wanted ? 1 : 0)
    .return v
}
.var dusk = List().add(0, 6, 4, 2, 8, 10, 7, 1)
.function sky(y) { .return dusk.get(min(7, floor(y / 21 + mod(y*3, 4) / 4))) }

.var bank = List()
.for (var i = 0; i < $4000; i++) .eval bank.add(0)
.for (var m = 0; m < 8; m++) .for (var i = 0; i < 8; i++) .eval bank.set(m*$400 + $3f8 + i, blocks.get(m*8 + i))
.for (var y = 0; y < LINES; y++) .for (var c = 0; c < 12; c++) {
    .var row = floor((y + 1) / 8)
    .eval bank.set(matrix(y + 1)*$400 + row*40 + COL + c, $b0 | sky(y))
    .eval bank.set($2000 + row*320 + (COL + c)*8 + mod(y + 1, 8), bits(c, y, 1))
    .var o = matrix(y)*8 + floor(c / 3)                     // sprite pointers come from the line before
    .eval bank.set(blocks.get(o)*64 + mod(y, 21)*3 + mod(c, 3), bits(c, y, 3))
    .eval bank.set(blocks.get(o + 4)*64 + mod(y, 21)*3 + mod(c, 3), bits(c, y, 2))
}
* = $4000
    .fill $4000, bank.get(i)
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. That includes the gray bar.
- The test was seen to fail on a copy with `DELAY` = 219.

## links
- without FLI: [sh.md](sh.md)
- sprites under the bitmap instead: [xfli.md](xfli.md)
- FLI and its bug: [fli.md](fli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeShf`, `DecodeC64Sif`, `DecodeShx` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
