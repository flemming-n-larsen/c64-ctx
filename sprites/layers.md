---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Depth from sprites behind and in front of text, with different speeds; tested."
keywords: [parallax, sprite layers, depth illusion, foreground sprites, background sprites, X wrap]
---

## facts
- The C64 has one text screen. Sprites behind it and in front of it make it look like a room with several layers.
- Four things tell the eye how far away an object is:

| sign | far | near |
|---|---|---|
| speed | slow | fast |
| size | normal | double (`$D017`, `$D01D`) |
| color | close to the background | bright |
| covered by | text and all nearer sprites | nothing |

- `$D01B` puts each sprite behind or in front of the text. The sprite numbers give the order between sprites: nearest object, lowest number.
- Slow layers need less than one pixel per frame. A second byte for the fraction gives any speed.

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
- A PAL line has 504 sprite X positions, 0–503. After 503 comes 0 again: X = 500 is 4 pixels to the left of X = 0.
- So a sprite that leaves on the right can go on to 503 and come in on the left, also with double width. No special case is needed at the edge.

## constraints
- All sprites that go behind the text MUST have higher numbers than those in front. A sprite behind the text with a lower number cuts a hole in them; see [priority.md](priority.md) and [masking.md](masking.md).

## examples
```kickass
// Three layers of balloons and one of text. Far balloons are dark and slow and go behind the text.
// The near ones are large, light and fast and go in front (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const LAST = 251                       // below the picture

* = $0810
start:
    sei
    ldx #0
!:  lda #$20
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #5
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #39
!:  .for (var r = 2; r < 24; r += 5) {
        lda text,x
        sta $0400 + r*40,x
        lda text + 40,x
        sta $0400 + (r + 1)*40,x
    }
    dex
    bpl !-
    lda #0
    sta $d020
    sta $d021
    sta $d01c
    lda #%00000111                      // near: twice as large
    sta $d017
    sta $d01d
    lda #%11111000                      // far and middle: behind the text
    sta $d01b
    ldx #7
!:  lda #BALLOON/64
    sta $07f8,x
    lda colors,x
    sta $d027,x
    txa
    asl
    tay
    lda ypos,x
    sta $d001,y
    dex
    bpl !-
    jsr show
    lda #$ff
    sta $d015

frame:
    lda #LAST
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/sprite-layers-1.png cycles=8800000
                                //! picture: images/sprite-layers-2.png cycles=9500000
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

//             near           middle    far
colors:  .byte 1,   1,   1,   14,  14,  6,   6,   6
ypos:    .byte 64,  122, 180, 90,  160, 75,  130, 200
speedhi: .byte 2,   2,   2,   1,   1,   0,   0,   0
speedlo: .byte 0,   0,   0,   0,   0,   128, 128, 128
part:    .byte 0,   0,   0,   0,   0,   0,   0,   0
xlow:    .byte 60,  200, <300, 120, 220, 40, 160, <270
xhigh:   .byte 0,   0,   >300, 0,   0,   0,  0,   >270
    .encoding "screencode_upper"
text:    .text "  ONE FLAT SCREEN   AND FOUR LAYERS     "
         .text "        OF TEXT     AND BALLOONS        "

* = $3000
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

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws all sprites at the positions in memory: 0 wrong pixels at 9 moments, also with sprites on their way over the edge. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `LAST` = 252.

## links
- the rules: [priority.md](priority.md)
- hide a part of a sprite: [masking.md](masking.md)
- sprites as an extra layer of color: [../display-modes/ufli.md](../display-modes/ufli.md), [../display-modes/sh.md](../display-modes/sh.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
