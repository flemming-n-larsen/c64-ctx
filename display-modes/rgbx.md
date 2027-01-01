---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "RGBX: 64 mixed colors in text mode, colored sprites seen through black characters."
keywords: [RGBX, XRGB, RGB mode, CMY, shadow mask, sprite underlay, frame blending, Colors demo]
---

## facts
- **The name:** this is the mode of the C64 demo *Colors* by Lethargy (X'2026). A viewer calls it "RGBX" on Pouët.
- Seven multicolor sprites lie **behind** the text and show a fixed pattern of three colors. Black hires characters lie in front. A `0` bit in a character is a hole that lets the color through; the number of holes sets the brightness of that color.
- One sprite pixel is 4 screen pixels wide (multicolor + double width), so each half of a character cell shows one color per line. A line holds two of the three colors, and the pair changes on every line with a period of 3.
- Each frame moves the colors one step. After 3 frames every pixel has shown all three colors, and the eye blends them.
- A character must know which color is behind each of its pixels. That depends on `(row + frame) mod 3`, so every mixed color needs 3 versions of its character.
- The CPU does no work per raster line. The example uses 11 short interrupts per frame: 9 to repeat the sprites downwards, 1 to change palette, 1 to start the next frame.
- 21 sprite rows are exactly 7 periods of 3, so sprites stacked every 21 lines continue the pattern without a seam.

## pictures
| frame 1 | frame 2 | frame 3 | mean of the three |
|---|---|---|---|
| ![Frame 1: thin colored lines seen through black characters](../images/rgbx-1.png) | ![Frame 2: thin colored lines seen through black characters](../images/rgbx-2.png) | ![Frame 3: thin colored lines seen through black characters](../images/rgbx-3.png) | ![The frames mixed: 64 even colors in two blocks](../images/rgbx-eye.png) |

One character cell where all three colors have full strength, twelve times larger:

| frame 1 | frame 2 | frame 3 | mean |
|---|---|---|---|
| ![Cell in frame 1](../images/rgbx-cell-1.png) | ![Cell in frame 2](../images/rgbx-cell-2.png) | ![Cell in frame 3](../images/rgbx-cell-3.png) | ![One even purple-gray color](../images/rgbx-cell-eye.png) |

The left half of that cell, line by line:

| line | frame 1 | frame 2 | frame 3 |
|---:|---|---|---|
| 0 | ![cyan](../images/color-3.png) 3 | ![orange](../images/color-8.png) 8 | ![purple](../images/color-4.png) 4 |
| 1 | ![purple](../images/color-4.png) 4 | ![cyan](../images/color-3.png) 3 | ![orange](../images/color-8.png) 8 |
| 2 | ![orange](../images/color-8.png) 8 | ![purple](../images/color-4.png) 4 | ![cyan](../images/color-3.png) 3 |

Each line shows all three colors once, in another order. The pattern repeats every 3 lines.

## lookup — setup
| item | value | why |
|---|---|---|
| `$D01B` | `$7F` | Sprites behind the characters. |
| `$D01C`, `$D01D` | `$7F` | Multicolor and double width: 7 × 48 = 336 pixels, enough for 320. |
| Color RAM | 0 | Black characters. A value below 8 also keeps cells hires when `$D016` bit 4 is set. |
| `$D021` | 0 | Not visible here, because the sprite pattern has no transparent pixels. |
| `$D025`, `$D027`+, `$D026` | the three colors | Rotated one step per frame. |
| `$D018` | one of 3 screens | Selects the character versions for this frame. |

## facts — two ways to pick the character version
| method | mixed colors | cost |
|---|---:|---|
| 3 screens, 1 charset (this page) | 64 (room for 85) | One `$D018` write per frame. |
| 1 screen, 3 charsets (the demo *Colors*) | up to 256 characters per charset | One `$D018` write every 8 lines, timed between two character rows. |

## facts — orange or yellow
The top half of the example mixes purple, cyan and **orange**. The bottom half shows the same picture with **yellow**. Measured on the block where all three colors are at full strength, using the colors of [../colors/palette.md](../colors/palette.md):

| palette | mean color (R, G, B) | brightness change between frames, per line (0–255) |
|---|---|---:|
| ![purple](../images/color-4.png) purple 4<br>![cyan](../images/color-3.png) cyan 3<br>![orange](../images/color-8.png) orange 8 | 134, 115, 131 (slightly purple) | 42 |
| ![purple](../images/color-4.png) purple 4<br>![cyan](../images/color-3.png) cyan 3<br>![yellow](../images/color-7.png) yellow 7 | 165, 169, 155 (nearly neutral) | 65 |

Orange has the same brightness as purple (94 and 95; cyan is 179, yellow 225). It gives less flicker than yellow, and a less neutral white. *Colors* uses orange.

## examples
The whole program: [../examples/display-modes/rgbx.asm](../examples/display-modes/rgbx.asm)

The most important lines:

```kickass excerpt
.const SCREEN  = $2000                  // three screens: $2000, $2400, $2800
.const CHARSET = $3000
.const SPRITE  = $3800
.const BLANK   = 192                    // solid black character
.const BOTTOM  = 147                    // first raster line of the black row 12
// ...
irq:    asl $d019
        ldx step
        lda ypos,x
        beq newpal
        jsr sety
        jmp next
newpal: ldy frame                       // row 12 is black: change palette unseen
        lda b0,y
        ldx b1,y
        sta $d025
        lda b2,y
        sta $d026
        jsr sprcol
next:   ldx step
        inx
        cpx #11
        bne !+
        ldx #0
!:      stx step
        cpx #0
        bne !+
// ...
sety:   .for (var i = 0; i < 7; i++) sta $d001 + i * 2
        rts
sprcol: .for (var i = 0; i < 7; i++) stx $d027 + i
        rts

step:   .byte 10
frame:  .byte 0
// Interrupt n runs at lines[n]. It writes the next sprite row, or the palette when ypos is 0.
lines:  .byte 58, 79, 100, 121, 142, BOTTOM, 163, 184, 205, 226, 251
ypos:   .byte 71, 92, 113, 134, 155, 0, 176, 197, 218, 239, 50
d018:   .fill 3, ((SCREEN / $400 + i) << 4) | (CHARSET / $400)
sprx:   .fill 7, [<(24 + i * 48), 0]
        .byte 0
```

- For red, green and blue, use `List().add(2, 5, 6)`.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. The pattern repeats 16.7 times per second on PAL.
- `scripts/test-vice.ps1` assembles and runs the example. `image:` locks the three frames the picture alternates between, and `line=` states where the interrupts run. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the images were locked, three consecutive PAL frames were compared with a separate model of the mode: 0 wrong pixels of 64,000 in each frame.
- The numbers under `orange or yellow` come from the same three frames. The test does not repeat them.
- The test was seen to fail on a copy with one palette color changed.
- *Colors*, side 1, was traced in VICE at three points (40, 70 and 100 million cycles). All three had seven sprites behind the text, multicolor and double width; color RAM 0 in all 1000 cells; one `$D021` write per frame; and `$D018` cycling through three charsets every 8 lines. The colors were 2, 5, 6 in two parts and 3, 4, 8 in one.

## links
- sprites under a bitmap: [ufli.md](ufli.md), [nufli.md](nufli.md)
- mixing in a hires bitmap: [hires-color-mixing.md](hires-color-mixing.md)
- color mixing: [../concepts/color-mixing.md](../concepts/color-mixing.md)
- sprite multiplexing: [../sprites/README.md](../sprites/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- A capture of *Colors* from a real C64 (6569R3), averaged over three successive frames to remove flicker, which fits the three-frame period measured here: [Michiel Boland on YouTube](https://www.youtube.com/watch?v=EDLYyN89HOo)
- The name "RGBX": comment by Herr_Irrtum, 7 June 2026, on [Pouët](https://www.pouet.net/prod.php?which=106373)
- *Colors* by Lethargy, #3 C64 demo at X'2026: [CSDb release 262141](https://csdb.dk/release/?id=262141)
