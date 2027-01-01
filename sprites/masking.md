---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Cut other sprites off with a sprite: rise from nowhere, or fly through a frame; tested."
keywords: [sprite mask, masking, clipping, invisible sprite, hide behind, fly through]
---

## facts
- A mask is a sprite nobody notices. It hides a part of another sprite, so the object looks cut off, or seems to go behind something.
- The mask needs a **lower number** than the object: the lowest number wins between sprites.
- **Mask in the background color**, in front (`$D01B` bit 0): the object disappears behind an edge that is not there.
- **Mask behind the picture** (`$D01B` bit 1) with the shape of a part of the picture: the object goes behind that part, and stays in front of all the rest.
- The object is not changed. Only the positions move.

## pictures
![Balloons over gray blocks, the same without blocks, and balloons flying through white frames](../images/sprite-mask.png)

From left to right: three moments of one movement.

| row | mask | what is seen |
|---|---|---|
| top | ![medium gray](../images/color-c.png) medium gray<br>in front | the masks themselves |
| middle | ![blue](../images/color-6.png) blue<br>in front, the background color | the balloon rises from nowhere |
| bottom | ![red](../images/color-2.png) red<br>behind the picture | the balloon flies in over the left post and out behind the right one. The red is never seen. |

## facts — why the frame works
| on the right post | result |
|---|---|
| 1. mask and balloon meet | the mask has the lower number and wins |
| 2. the mask meets the post | the mask is behind, so the post is seen |

- The mask must lie on foreground pixels only. Where it covers background, its own color shows.

## lookup — use
| goal | mask |
|---|---|
| object comes out of a hole, a pipe or the ground | background color, under the edge |
| object walks through a door | behind the picture, shape of the front post |
| object disappears behind a line in the air | background color |

## examples
```kickass
// Sprite masks. Top: masks in gray. Middle: the same in the background color, so the balloons
// rise from nowhere. Bottom: the balloon flies through a frame, in front of the left post
// and behind the right one.
BasicUpstart2(start)
//! run: cycles=6000000

.const MASKY1 = 90                      // top edge of the masks: here the balloons are cut
.const MASKY2 = 155
.const FRAMEY = 211

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                            // empty screen, white text
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #23
!:  lda text1,x
    sta $0400 + 1*40 + 5,x
    lda text2,x
    sta $0400 + 9*40 + 5,x
    lda text3,x
    sta $0400 + 17*40 + 5,x
    dex
    bpl !-
    .for (var f = 0; f < 3; f++) {      // three frames of solid characters
        ldx #3
    !:  lda #$a0
        sta $0400 + 19*40 + 5 + f*12,x
        sta $0400 + 23*40 + 5 + f*12,x
        dex
        bpl !-
        .for (var r = 20; r < 23; r++) {
            sta $0400 + r*40 + 5 + f*12
            sta $0400 + r*40 + 8 + f*12
        }
    }
    lda #0
    sta $d020
    sta $d017
    sta $d01c
    sta $d01d
    lda #6
    sta $d021
    lda #%00100100                      // sprites 2 and 5 have X above 255
    sta $d010
    lda #%00111111
    sta $d015
    ldx #2
!:  lda #BALLOON/64
    sta $07f8 + 3,x                     // balloons: sprites 3-5
    lda colors,x
    sta $d027 + 3,x
    dex
    bpl !-

frame:
    lda #40
    ldx #0
    jsr row
    lda #113
    ldx #1
    jsr row
    lda #178
    ldx #2
    jsr row
    lda #250
    jsr line
finished:                       //! pal: line=250 hits>=100
                                //! image: pal=49f03c4efd084506
                                //! picture: images/sprite-mask.png
    nop
!:  bit $d011
    bpl !-
    jmp frame

row:                                    // A = line to wait for, X = row number
    jsr line
    lda maskshape,x
    sta $07f8
    sta $07f9
    sta $07fa
    lda maskcolor,x
    sta $d027
    sta $d028
    sta $d029
    lda behind,x
    sta $d01b
    lda first,x                         // twelve positions for the six sprites
    tax
    ldy #0
!:  lda positions,x
    sta $d000,y
    inx
    iny
    cpy #12
    bne !-
    rts

line:
!:  cmp $d012
    bne !-
!:  bit $d011
    bmi !-
    rts

colors:     .byte 1, 7, 13
maskshape:  .byte BLOCK/64, BLOCK/64, POST/64
maskcolor:  .byte 12, 6, 2
behind:     .byte 0, 0, %00000111       // bottom: the masks go behind the frame
first:      .byte 0, 12, 24
positions:                              // X and Y: masks 0-2, then balloons 3-5
    .byte 68, MASKY1, 164, MASKY1, <260, MASKY1
    .byte 68, MASKY1 - 4, 164, MASKY1 - 12, <260, MASKY1 - 21
    .byte 68, MASKY2, 164, MASKY2, <260, MASKY2
    .byte 68, MASKY2 - 4, 164, MASKY2 - 12, <260, MASKY2 - 21
    .byte 88, FRAMEY, 184, FRAMEY, <280, FRAMEY
    .byte 54, FRAMEY, 164, FRAMEY, <274, FRAMEY
    .encoding "screencode_upper"
text1: .text "MASKS IN GRAY           "
text2: .text "THE SAME MASKS IN BLUE  "
text3: .text "THROUGH THE FRAME       "

* = $3000
BLOCK:
    .fill 63, $ff
    .align 64
POST:                                   // exactly the right post of the frame
    .fill 63, mod(i, 3) == 0 ? $ff : 0
    .align 64
BALLOON:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
```

## constraints
- A mask is a real sprite: it counts among the eight on a line, and costs cycles like the others.
- A mask in the background color also covers text and bitmap under it, because it is in front of them.
- On a background with a pattern or raster colors, a mask in one color is seen.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- The test was seen to fail on a copy where the bottom masks are in front of the picture.

## links
- the rules: [priority.md](priority.md)
- more depth: [layers.md](layers.md)
- cost of a sprite: [cost.md](cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
