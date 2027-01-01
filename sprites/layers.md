---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Depth from sprites behind and in front of text, with different speeds; tested."
keywords: [parallax, sprite layers, depth illusion, foreground sprites, background sprites, X wrap]
---

# Depth with sprites behind and in front of text
How to make a flat text screen look deep. Some sprites fly behind the text and some in front of it, each layer at its own speed.

## facts
- The C64 has only one text screen. With sprites behind it and in front of it, it looks like a room with several layers.
- Four things tell the eye how far away an object is:

| sign | far | near |
|---|---|---|
| speed | slow | fast |
| size | normal | double (`$D017`, `$D01D`) |
| color | close to the background | bright |
| covered by | text and all nearer sprites | nothing |

- `$D01B` puts each sprite behind or in front of the text. The sprite numbers give the order between sprites: the nearest object has the lowest number.
- Slow layers move less than one pixel per frame. Keep the fraction of X in a second byte, and you can use any speed.

## pictures
| one moment | 36 frames later |
|---|---|
| ![White, light blue and blue balloons between lines of green text](../images/sprite-layers-1.png) | ![The white balloons have moved most](../images/sprite-layers-2.png) |

| layer | sprites | color | size | pixels per frame | moved in 36 frames |
|---|---|---|---|---:|---:|
| near | 0–2 | ![white](../images/color-1.png) white | double | 2 | 72 |
| text | — | ![green](../images/color-5.png) green | — | 0 | 0 |
| middle | 3–4 | ![light blue](../images/color-e.png) light blue | normal | 1 | 36 |
| far | 5–7 | ![blue](../images/color-6.png) blue | normal | ½ | 18 |

## facts — around the edge
- A PAL line has 504 sprite X positions, 0–503. After 503 comes 0 again, so X = 500 is 4 pixels to the left of X = 0.
- A sprite that leaves on the right can therefore go on to 503 and come in on the left, also with double width. You do not need a special case at the edge.

## constraints
- All sprites that go behind the text MUST have higher numbers than those in front. A sprite behind the text with a lower number cuts a hole in them; see [priority.md](priority.md) and [masking.md](masking.md).

## examples
The whole program: [../examples/sprites/layers.asm](../examples/sprites/layers.asm)

The most important lines:

```kickass excerpt
frame:
    lda #LAST
!:  cmp $d012
    bne !-
finished:
    jsr move
    jsr show
    jmp frame

move:                                   // X = X + speed, in 1/256 pixels
    ldx #7
!:  clc
    lda part,x
    adc speedlo,x
    sta part,x
    lda xlow,x
    adc speedhi,x
    sta xlow,x
    lda xhigh,x
    adc #0
    sta xhigh,x
    beq ok
    lda xlow,x                          // a PAL line has 504 X positions: after 503 comes 0
    cmp #<504
    bcc ok
    sbc #<504
    sta xlow,x
    lda #0
    sta xhigh,x
ok: dex
    bpl !-
    rts

show:
    ldx #7
!:  txa
    asl
    tay
    lda xlow,x
    sta $d000,y
    lda xhigh,x
    lsr
    rol msb
    dex
    bpl !-
    lda msb
    sta $d010
    rts
msb:    .byte 0
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws all sprites at the positions in memory: 0 wrong pixels at 9 moments, also with sprites on their way over the edge. The test does not repeat this, because the picture moves.
- A copy with `LAST` = 252 fails the test, as it should.

## links
- a landscape with several speeds: [../effects/parallax.md](../effects/parallax.md)
- the rules: [priority.md](priority.md)
- hide a part of a sprite: [masking.md](masking.md)
- sprites as an extra layer of color: [../display-modes/ufli.md](../display-modes/ufli.md), [../display-modes/sh.md](../display-modes/sh.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
