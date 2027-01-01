---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A background at half speed behind a scrolling level, drawn inside 16 characters."
keywords: [parallax, parallax characters, background layer, character animation, platform game]
---

# Parallax inside the characters
A level scrolls by, and the wall behind it moves at half the speed, even in the gaps between platforms. It looks like two screens on top of each other, but it is one screen where 16 characters change their shape.

## facts
- The background is a pattern of 4 × 4 characters that repeats over the whole level. Wherever the level is empty, it has one of these 16 characters.
- When the level scrolls, the background characters are carried along with it. To look slower, the pattern moves back inside them: for every 4 pixels to the left, 2 pixels to the right.
- All the same characters on the screen change at once. So the program only writes 128 bytes per frame, no matter how much background is seen.
- The pattern is stored in all its 16 places before the start. That takes 2 KB, and moving it is then a copy.
- In multicolor mode the colors come from `$D022`, `$D023` and one common color in the color RAM. The colors then never have to move with the level.
- The background can just as well stand still or go at any other speed. Only the calculation of the place changes.

## lookup
| work | bytes | raster lines, PAL |
|---|---:|---|
| the 16 background characters, every frame | 128 | 252 to 268 |
| the level, every fourth frame | 1,000 | 268 to 119–124 of the next frame |
| of this, the upper 13 rows | 520 | ready in line 37–40 |

| memory | bytes |
|---|---:|
| the pattern in 16 places | 2,048 |
| the 16 characters in use | 128 |

## examples
| early | later |
|---|---|
| ![Brown platforms on pillars in front of a blue pattern of diamonds](../images/parallax-chars-early.png) | ![The platforms and the pattern have moved by different distances](../images/parallax-chars.png) |

The whole program: [../examples/effects/parallax-chars.asm](../examples/effects/parallax-chars.asm)

```kickass excerpt
background:
    lda camera+1
    lsr
    lda camera
    ror
    clc
    adc #1                      // camera / 2, rounded up to an even number
    lsr
    and #15                     // the pattern repeats after 32 pixels = 16 steps
    tax
    .for (var i = 0; i < 128; i++) {
        lda SHIFTED + i * 16,x
        sta CHARSET + i
    }
    rts
```

The 16 places are made by Kick Assembler. Bytes of the same line in the character lie next to each other, one for each place, so that X can choose the place:

```kickass excerpt
    .for (var c = 0; c < 16; c++) .for (var l = 0; l < 8; l++) .for (var s = 0; s < 16; s++) {
        .var byte = 0
        .for (var i = 0; i < 4; i++) .eval byte = byte * 4 + Pattern(mod(c, 4) * 4 + i - s + 16, floor(c / 4) * 8 + l)
        .byte byte
    }
```

## constraints
- The pattern MUST repeat after as many characters as the block is wide, and the level must be built so that each background character stands in its right place: column and row `AND 3`.
- A character belongs either to the level or to the background. Gaps and round edges inside a level character show black, not the pattern.
- In multicolor mode the pattern can only move in steps of 2 pixels. With the level at 2 pixels per frame, the background moves 2 pixels in every second frame.
- XSCROLL, the characters and the screen MUST change in the same frame, below the picture. Here all three begin in line 252.
- The upper half of the level must be drawn first, or the beam overtakes the program.
- Only movement to the side was tested.

## verification
- Covers: the speed of both layers and the time, on PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model at six places of the camera: 0 wrong pixels. The background was at exactly half of the camera each time.
- `image:` locks the last picture.
- `scripts/test-vice.ps1` runs the program and checks the lines above. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy in which the pattern does not move inside the characters fails the test, as it should.

## links
- the other ways: [parallax.md](parallax.md)
- stars made in this way: [starfield.md](starfield.md)
- a level in all directions: [../game/scrolling.md](../game/scrolling.md)
- your own characters: [../charset/README.md](../charset/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code and graphics are this repository's own.
