---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Super Hires: hires bitmap plus two layers of hires sprites, four colors at full resolution."
keywords: [SH, super hires, SHI, ISH, hires sprite overlay, sprite layers, sprite rows]
---

# Super Hires: a bitmap with two layers of sprites
Super Hires gives every pixel one of four colors at full resolution, in a picture 96 pixels wide. It does not flicker. This page explains how the two sprite layers work, how to change all sprites between two lines, and which file formats use the method.

## facts
- Super Hires puts two layers of hires sprites on top of a hires bitmap. Every pixel is one of four colors, at full resolution, without FLI and without flicker.
- Four sprites side by side cover 96 pixels. The other four lie in the same places and form the second layer. That is why the picture is only 96 pixels wide.
- Each sprite has its own color, so the two layer colors can change every 24 pixels.
- Eight rows of 21 lines make 168 lines. Every row uses the same sprites again.

| pixel | color from | in the example |
|---|---|---|
| upper sprite has a `1` | `$D027`–`$D02A` | ![white](../images/color-1.png) white |
| else lower sprite has a `1` | `$D02B`–`$D02E` | ![light blue](../images/color-e.png) light blue |
| else bitmap has a `1` | matrix, high nibble | ![blue](../images/color-6.png) blue |
| else | matrix, low nibble | ![black](../images/color-0.png) black |

## pictures
![A shaded ball in white and blues, with fine dots](../images/sh.png)

A part of the ball, eight times larger. Every dot is one hires pixel:

![White, light blue, blue and black pixels mixed](../images/sh-zoom.png)

## facts — new sprites every 21 lines
- At the end of a row, eight new sprite pointers must be in place between two lines. There is no time to write them in between.
- The program has two matrices (screen RAM blocks) with the same colors. While one is shown, the program writes the next eight pointers into the other. On the last line of a row, one `$D018` write changes all pointers together.
- That write must come after the VIC-II has read the pointers for the line, cycle 11, and before it reads the next ones, cycle 58. With eight sprites on a [bad line](../concepts/vic-bad-lines.md) that is not possible.
- So no row may end on a bad line. Rows are 21 lines high and bad lines are 8 apart, so one of the eight rows always does. When the picture starts at line 60 it is the last row, where nothing follows.
- The program can write Y while a sprite is shown, because the sprite only looks at Y again when it has ended.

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
The whole program: [../examples/display-modes/sh.asm](../examples/display-modes/sh.asm)

The most important lines:

```kickass excerpt
.const COL   = 14                   // left column of the picture
.const FIRST = 60                   // first raster line. A row of sprites must not end on a bad
// ...
// On the last line of a row: change to the other matrix. It has the same colors, but other
// sprite pointers. Then prepare the row after, in the matrix that is not shown.
irq:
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
shown:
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
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels. 
- A copy with `FIRST` = 59, where a row ends on a bad line, fails the test, as it should.

## links
- with new colors on every line: [shfli.md](shfli.md)
- sprites used several times: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)
- two pictures in turn: [interlace.md](interlace.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeSh1`, `DecodeSh2`, `DecodeShs`, `DecodeShi`, `DecodeEsh`, `DecodeIsh` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
