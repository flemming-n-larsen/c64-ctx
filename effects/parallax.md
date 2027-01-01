---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A landscape in bands that each move at their own speed, with sprites in front."
keywords: [parallax, parallax scrolling, landscape, D016 split, depth, bands, layers]
---

# Parallax: a landscape with depth
When near things move faster than far ones, a flat picture looks deep. Here mountains, hills, trees and ground each have their own speed, and bushes rush past in front.

## facts
- The C64 has one screen and one value for XSCROLL. To get more speeds, give each part of the screen its own value at the right time. The landscape is made of horizontal bands, and an interrupt above each band writes its value to `$D016`.
- All bands follow one camera. The nearest band moves as far as the camera, the next one half as far, then a quarter and an eighth. Dividing by 2 is one shift, so this costs almost nothing.
- The bands seem to cover each other, but they do not. Above its hills, each band shows the color of the band behind it: the interrupt also writes `$D021`.
- The pattern of each band repeats after 16 or 32 characters. Only one pattern must be stored, with 40 characters more so that it can be read past its end.
- Each row has one color, so the color RAM never has to move.
- Sprites give one more layer. They can go at any speed and overlap the bands.

## lookup
### Three ways to get parallax
| way | good for | cost per frame | limit |
|---|---|---|---|
| bands, this page | landscapes seen from the side | 148 lines for 20 rows, and five short interrupts | layers cannot overlap inside a band |
| [inside the characters](parallax-chars.md) | a wall or pattern behind a level | 17 lines for 16 characters | the background must be a small pattern that repeats |
| [sprites](../sprites/layers.md) | single objects, near or far | a few writes, and the cycles of the sprites | 8 sprites on a line |

### The layers of the example
| layer | rows | color | pixels per frame |
|---|---|---|---:|
| sun, a sprite | 0–4 | ![yellow](../images/color-7.png) yellow | 0 |
| mountains | 5–9 | ![blue](../images/color-6.png) blue | ¼ |
| hills | 10–13 | ![dark gray](../images/color-b.png) dark gray | ½ |
| trees | 14–18 | ![green](../images/color-5.png) green | 1 |
| ground | 19–24 | ![brown](../images/color-9.png) brown | 2 |
| bushes, four sprites | in front of the ground | ![black](../images/color-0.png) black | 4 |

### Time in a PAL frame
| line | what |
|---:|---|
| 90, 130, 162, 202 | the interrupts above the four bands, in the last line of the row before |
| 252 | the interrupt below the picture: back to the sky |
| 253 to 89 of the next frame | all four bands are drawn |

## examples
| early | later |
|---|---|
| ![Blue mountains, gray hills, green trees and brown ground with two black bushes](../images/parallax-early.png) | ![The same landscape: each band has moved a different distance](../images/parallax.png) |

The whole program: [../examples/effects/parallax-bands.asm](../examples/effects/parallax-bands.asm)

Where each band is:

```kickass excerpt
        lda camera+1
        sta place+1
        lda camera
        .for (var i = 0; i < band.halved; i++) {
            lsr place+1
            ror
        }
        tax
        and #7
        eor #7                  // 38 columns, XSCROLL = 7 - place & 7
        sta fine + b
        txa                     // column = place / 8, inside the pattern
        .for (var i = 0; i < 3; i++) {
            lsr place+1
            ror
        }
        and #band.width - 1
        tax
        ldy #0
    !:  .for (var r = 0; r < band.rows; r++) {
            lda maps.get(b) + r * (band.width + 40),x
            sta SCREEN + (band.row + r) * 40,y
        }
        inx
        iny
        cpy #40
        bne !-
```

The interrupt above a band:

```kickass excerpt
    ldx next
    ldy fine,x
    lda colors,x
    .fill 9, NOP                // wait for the right border
split:
    sta $d021
    sty $d016
    asl $d019
```

## constraints
- The two writes MUST come in the right border, after the last pixel of the line and before the next line begins. Here `STA $D021` starts in cycle 52–58 of the last line above the band. Earlier, the end of that line gets the color of the next band.
- A new band can only begin where a new row of characters begins.
- No sprite may be on a line with a split, because it takes cycles at just that moment. Here the sun ends above the first split, and the bushes begin below the last one. The interrupt below the picture comes in line 252, when the bushes are over.
- Draw the bands from the top, and begin below the picture. Each band must be ready before the beam reaches it.
- The pattern width MUST be a power of 2 here, because the program finds the column with `AND`.
- The bushes use X positions 0–503 of a PAL line. NTSC has other numbers of cycles and lines, and was not tested.
- All bands are drawn in every frame, also when only XSCROLL has changed. That wastes time, but every frame takes equally long.

## verification
- Covers: all bands, their speeds and the time, on PAL in VICE. Real hardware has not been run.
- The camera moves for 500 frames. The program stops with a red border if a frame is lost.
- The picture was compared with a separate model at six places of the camera: 0 wrong pixels in the bands.
- `image:` locks the last picture.
- `scripts/test-vice.ps1` runs the program and checks the lines and cycles above. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that does not write `$D016` for the bands fails the test, as it should.

## links
- the background inside the characters: [parallax-chars.md](parallax-chars.md)
- layers of sprites: [../sprites/layers.md](../sprites/layers.md)
- a level in all directions: [../game/scrolling.md](../game/scrolling.md)
- where to write in a split: [../irq/screen-split.md](../irq/screen-split.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code and graphics are this repository's own.
