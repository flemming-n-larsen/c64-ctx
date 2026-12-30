---
type: reference
domain: concepts
granularity: atomic
verified: vice
summary: "Where the picture and the borders are, in raster lines and sprite coordinates; tested."
keywords: [screen geometry, border, raster lines, visible area, display window, sprite position]
---

## lookup — the picture
| setting | lines | sprite X | size |
|---|---|---|---|
| 25 rows, 40 columns | 51–250 | 24–343 | 320 × 200 |
| 24 rows (`$D011` bit 3 = 0) | 55–246 | | 192 lines |
| 38 columns (`$D016` bit 3 = 0) | | 31–334 | 304 pixels |

Everything outside is border. 24 rows take 4 lines away at the top and 4 at the bottom. 38 columns take 7 pixels away at the left and 9 at the right.

## lookup — sprites
A sprite with Y = n is seen on lines n + 1 to n + 21. X is the same as in the table above.

| place, normal size sprite | X | Y |
|---|---:|---:|
| top left corner | 24 | 50 |
| top right corner | 320 | 50 |
| bottom left corner | 24 | 229 |
| bottom right corner | 320 | 229 |
| last column seen at the left edge | 1 | |
| first column seen at the right edge | 343 | |
| last line seen at the top | | 30 |
| first line seen at the bottom | | 249 |

Cell (column, row) of the text screen starts at X = 24 + 8 × column, Y = 50 + 8 × row.

## pictures
![White screen; four sprites fill its corners, four more show thin lines at the edges](../images/screen-geometry.png)

| sprite | X, Y | seen |
|---|---|---|
| ![red](../images/color-2.png) red | 24, 50 | whole, top left |
| ![green](../images/color-5.png) green | 320, 50 | whole, top right |
| ![blue](../images/color-6.png) blue | 24, 229 | whole, bottom left |
| ![yellow](../images/color-7.png) yellow | 320, 229 | whole, bottom right |
| ![orange](../images/color-8.png) orange | 1, 100 | one column at the left |
| ![light red](../images/color-a.png) light red | 343, 100 | one column at the right |
| ![light green](../images/color-d.png) light green | 100, 30 | one line at the top |
| ![purple](../images/color-4.png) purple | 200, 249 | one line at the bottom |

## examples
```kickass
// Where the picture starts and ends, shown with sprites.
BasicUpstart2(start)
//! run: cycles=15000000

.const D011 = $1b               // $13: 24 rows
.const D016 = $08               // $00: 38 columns

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0
!:  lda #$a0                    // screen full of solid characters
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    lda #$ff                    // sprite: solid block
    sta $3000,x
    inx
    bne !-
    lda #D011
    sta $d011
    lda #D016
    sta $d016
    ldx #15
!:  lda pos,x
    sta $d000,x
    dex
    bpl !-
    lda msb
    sta $d010
    ldx #7
!:  lda #$c0
    sta $07f8,x
    lda cols,x
    sta $d027,x
    dex
    bpl !-
    lda #$ff
    sta $d015
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=500
                                //! image: pal=1ee4cb1db704dda9
                                //! picture: images/screen-geometry.png
    nop
!:  cmp $d012
    beq !-
    jmp frame
// Four sprites in the corners, and four that show one column or one line
.var xs = List().add(24, 320, 24, 320, 1, 343, 100, 200)
.var ys = List().add(50, 50, 229, 229, 100, 100, 30, 249)
pos: .for (var i = 0; i < 8; i++) .byte xs.get(i) & 255, ys.get(i)
.var m = 0
.for (var i = 0; i < 8; i++) .eval m = m | (xs.get(i) >> 8) << i
msb: .byte m
cols: .byte 2, 5, 6, 7, 8, 10, 13, 4
```

## constraints
- X above 255 needs the sprite's bit in `$D010`.
- How much border is seen depends on the television or monitor. Do not put anything important there.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The numbers were read from the pixels of the picture, and from a second run with 24 rows and 38 columns.
- The test was seen to fail on a copy with one sprite moved by one pixel.

## links
- lines per frame for PAL and NTSC: [../vic/variants.md](../vic/variants.md)
- sprites in the border: [../effects/open-borders.md](../effects/open-borders.md)
- sprite setup: [../tasks/sprite-display.md](../tasks/sprite-display.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
