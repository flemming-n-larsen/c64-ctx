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
The whole program: [../examples/sprites/masking.asm](../examples/sprites/masking.asm)

The most important lines:

```kickass excerpt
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
