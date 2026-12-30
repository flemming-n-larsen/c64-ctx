---
type: reference
domain: colors
granularity: concept
verified: vice
summary: "The 9 brightness levels of the 16 colors (5 on 6569R1), and a tested fade table."
keywords: [luma levels, brightness, luma clusters, gradient, fade to black, contrast, color mixing, 6569R1]
---

## facts
- A color on the C64 has a brightness (luma) and a hue (chroma). The 16 colors have only **9 brightness levels**: black, white, and seven levels with two colors each.
- The two colors of a level differ only in hue. On a black and white screen they are the same gray.
- The very first VIC-II, 6569R1, has only **5 levels**. All later ones have 9. The 6569R1 is rare.
- The three grays are levels 10, 15 and 20, so every other level can be compared with them.

## lookup — 9 levels
The usual VIC-II, all revisions after 6569R1. Scale 0–32.

| level | without color | colors |
|---:|---|---|
| 0 | ![gray](../images/rgb-000000.png) `#000000` | ![black](../images/rgb-000000.png) `#000000` `COL_BLACK` (`$0`) |
| 8 | ![gray](../images/rgb-373737.png) `#373737` | ![blue](../images/rgb-2e2c9b.png) `#2E2C9B` `COL_BLUE` (`$6`)<br>![brown](../images/rgb-553800.png) `#553800` `COL_BROWN` (`$9`) |
| 10 | ![gray](../images/rgb-4a4a4a.png) `#4A4A4A` | ![red](../images/rgb-813338.png) `#813338` `COL_RED` (`$2`)<br>![dark gray](../images/rgb-4a4a4a.png) `#4A4A4A` `COL_DARK_GRAY` (`$B`) |
| 12 | ![gray](../images/rgb-5d5d5d.png) `#5D5D5D` | ![purple](../images/rgb-8e3c97.png) `#8E3C97` `COL_PURPLE` (`$4`)<br>![orange](../images/rgb-8e5029.png) `#8E5029` `COL_ORANGE` (`$8`) |
| 15 | ![gray](../images/rgb-7b7b7b.png) `#7B7B7B` | ![medium gray](../images/rgb-7b7b7b.png) `#7B7B7B` `COL_MEDIUM_GRAY` (`$C`)<br>![light blue](../images/rgb-706deb.png) `#706DEB` `COL_LIGHT_BLUE` (`$E`) |
| 16 | ![gray](../images/rgb-868686.png) `#868686` | ![green](../images/rgb-56ac4d.png) `#56AC4D` `COL_GREEN` (`$5`)<br>![light red](../images/rgb-c46c71.png) `#C46C71` `COL_LIGHT_RED` (`$A`) |
| 20 | ![gray](../images/rgb-b2b2b2.png) `#B2B2B2` | ![cyan](../images/rgb-75cec8.png) `#75CEC8` `COL_CYAN` (`$3`)<br>![light gray](../images/rgb-b2b2b2.png) `#B2B2B2` `COL_LIGHT_GRAY` (`$F`) |
| 24 | ![gray](../images/rgb-e0e0e0.png) `#E0E0E0` | ![yellow](../images/rgb-edf171.png) `#EDF171` `COL_YELLOW` (`$7`)<br>![light green](../images/rgb-a9ff9f.png) `#A9FF9F` `COL_LIGHT_GREEN` (`$D`) |
| 32 | ![gray](../images/rgb-ffffff.png) `#FFFFFF` | ![white](../images/rgb-ffffff.png) `#FFFFFF` `COL_WHITE` (`$1`) |

The steps are uneven: 8, 2, 2, 3, 1, 4, 4, 8. Levels 15 and 16 are almost equal; the largest steps are black to 8 and 24 to white.

## lookup — 5 levels
Only the first VIC-II, 6569R1.

| level | without color | colors |
|---:|---|---|
| 0 | ![gray](../images/rgb-000000.png) `#000000` | ![black](../images/rgb-000000.png) `#000000` `COL_BLACK` (`$0`) |
| 8 | ![gray](../images/rgb-373737.png) `#373737` | ![red](../images/rgb-813338.png) `#813338` `COL_RED` (`$2`)<br>![blue](../images/rgb-2e2c9b.png) `#2E2C9B` `COL_BLUE` (`$6`)<br>![brown](../images/rgb-553800.png) `#553800` `COL_BROWN` (`$9`)<br>![dark gray](../images/rgb-4a4a4a.png) `#4A4A4A` `COL_DARK_GRAY` (`$B`) |
| 16 | ![gray](../images/rgb-868686.png) `#868686` | ![purple](../images/rgb-8e3c97.png) `#8E3C97` `COL_PURPLE` (`$4`)<br>![green](../images/rgb-56ac4d.png) `#56AC4D` `COL_GREEN` (`$5`)<br>![orange](../images/rgb-8e5029.png) `#8E5029` `COL_ORANGE` (`$8`)<br>![light red](../images/rgb-c46c71.png) `#C46C71` `COL_LIGHT_RED` (`$A`)<br>![medium gray](../images/rgb-7b7b7b.png) `#7B7B7B` `COL_MEDIUM_GRAY` (`$C`)<br>![light blue](../images/rgb-706deb.png) `#706DEB` `COL_LIGHT_BLUE` (`$E`) |
| 24 | ![gray](../images/rgb-e0e0e0.png) `#E0E0E0` | ![cyan](../images/rgb-75cec8.png) `#75CEC8` `COL_CYAN` (`$3`)<br>![yellow](../images/rgb-edf171.png) `#EDF171` `COL_YELLOW` (`$7`)<br>![light green](../images/rgb-a9ff9f.png) `#A9FF9F` `COL_LIGHT_GREEN` (`$D`)<br>![light gray](../images/rgb-b2b2b2.png) `#B2B2B2` `COL_LIGHT_GRAY` (`$F`) |
| 32 | ![gray](../images/rgb-ffffff.png) `#FFFFFF` | ![white](../images/rgb-ffffff.png) `#FFFFFF` `COL_WHITE` (`$1`) |

## lookup — use in demos and games
| task | rule |
|---|---|
| smooth gradient | One color from each level, in order. This one has all nine:<br>![black](../images/color-0.png) `$0`<br>![blue](../images/color-6.png) `$6`<br>![red](../images/color-2.png) `$2`<br>![purple](../images/color-4.png) `$4`<br>![light blue](../images/color-e.png) `$E`<br>![green](../images/color-5.png) `$5`<br>![cyan](../images/color-3.png) `$3`<br>![yellow](../images/color-7.png) `$7`<br>![white](../images/color-1.png) `$1` |
| gray gradient | Levels 0, 10, 15, 20, 32:<br>![black](../images/color-0.png) `$0`<br>![dark gray](../images/color-b.png) `$B`<br>![medium gray](../images/color-c.png) `$C`<br>![light gray](../images/color-f.png) `$F`<br>![white](../images/color-1.png) `$1` |
| text, players, bullets | Choose colors far apart in level. Two colors of one level are told apart by hue only. |
| mixing two colors | Take both from one level: then only the hue changes from line to line or frame to frame, and brightness stays the same. |
| colored shadow or light on an object | Move one or more levels down or up, and choose the nearest hue. |
| fade to black | Replace each color with a darker one a few times; see the table in the example. |
| 6569R1 | Red, blue, brown and dark gray have the same brightness, and so do six of the middle colors. Contrast between them is lost. |

On PAL, the screen averages the hue of neighboring lines. Two colors of one level on alternate lines therefore give one even mixed color.

## lookup — fades
The fade table of the example, followed to black:

| from bright to black |
|---|
| ![white](../images/color-1.png) `$1` → ![light gray](../images/color-f.png) `$F` → ![medium gray](../images/color-c.png) `$C` → ![dark gray](../images/color-b.png) `$B` → ![black](../images/color-0.png) `$0` |
| ![yellow](../images/color-7.png) `$7` → ![orange](../images/color-8.png) `$8` → ![red](../images/color-2.png) `$2` → ![brown](../images/color-9.png) `$9` → ![black](../images/color-0.png) `$0` |
| ![light green](../images/color-d.png) `$D` → ![green](../images/color-5.png) `$5` → ![medium gray](../images/color-c.png) `$C` → ![dark gray](../images/color-b.png) `$B` → ![black](../images/color-0.png) `$0` |
| ![cyan](../images/color-3.png) `$3` → ![green](../images/color-5.png) `$5` → ![medium gray](../images/color-c.png) `$C` → ![dark gray](../images/color-b.png) `$B` → ![black](../images/color-0.png) `$0` |
| ![purple](../images/color-4.png) `$4` → ![red](../images/color-2.png) `$2` → ![brown](../images/color-9.png) `$9` → ![black](../images/color-0.png) `$0` |
| ![light blue](../images/color-e.png) `$E` → ![blue](../images/color-6.png) `$6` → ![black](../images/color-0.png) `$0` |

Each step takes the color with the nearest hue that is darker by at most 12. Every color is black after four steps or fewer.

## pictures
![Sixteen color bars from dark to bright, and four rows below in which they fade to black](../images/luma-fade.png)

The top row has all 16 colors in order of brightness. Each row below is the row above after one step in the fade table. After the fourth step everything is black.

## examples
```kickass
// All 16 colors in order of brightness, and four fade steps below.
BasicUpstart2(start)
//! run: cycles=6000000

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    tax
!:  lda #$20                    // clear the screen
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    ldx #15
column:
    ldy order,x
    .for (var step = 0; step < 5; step++) {
        txa                     // X is kept in the stack while it is an index
        pha
        asl                     // two characters for each color
        tax
        tya
        .for (var r = 0; r < 4; r++) {
            sta $d804 + (step*5 + r)*40,x
            sta $d805 + (step*5 + r)*40,x
        }
        lda #$a0                // solid block
        .for (var r = 0; r < 4; r++) {
            sta $0404 + (step*5 + r)*40,x
            sta $0405 + (step*5 + r)*40,x
        }
        pla
        tax
        lda darker,y            // one step darker
        tay
    }
    dex
    bmi frame
    jmp column
frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=4ef5a5b5898136b0
                                //! picture: images/luma-fade.png
    nop
!:  lda $d012
    cmp #252
    beq !-
    jmp frame

order:                          // dark to bright
    .byte 0, 6, 9, 2, 11, 4, 8, 12, 14, 5, 10, 3, 15, 7, 13, 1
darker:                         // the next color in a fade, for colors 0-15
    .byte 0, 15, 9, 5, 2, 12, 0, 8, 2, 0, 2, 0, 11, 5, 6, 12
```

## constraints
- The levels are the author's idealized values. He writes that single chips differ a little.
- A fade in needs the same steps in the opposite order: count how many times `darker` is used, from four down to none.
- The value read from color RAM has random upper bits. Use `AND #$0F` before it becomes an index in `darker`.

## verification
- Covers: PAL in VICE. No real VIC-II was measured.
- `scripts/test-vice.ps1` runs the example in x64sc and compares the picture. The expected picture was calculated by a separate model before the program was run.
- `scripts/test-sources.ps1` compares both level tables with mist64/c64ref at commit `d9e288a9`, and the grays with the Colodore formula.
- The test was seen to fail on a copy with one number of `darker` changed.

## links
- the 16 colors: [palette.md](palette.md)
- palettes: [palettes.md](palettes.md)
- mixing colors, tested code: [../display-modes/hires-color-mixing.md](../display-modes/hires-color-mixing.md)
- color RAM: [../io/color-ram.md](../io/color-ram.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The fade table is this repository's own.
- c64ref: [colors/script.js](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/colors/script.js) for the levels, [colors/index.html](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/colors/index.html) for 6569R1 and the PAL delay line
- Philip Timmermann: [Calculating the color palette of the VIC II](https://www.pepto.de/projects/colorvic/), 2017
