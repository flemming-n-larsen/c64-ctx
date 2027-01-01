---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Starfield with ROL: stars at four speeds move inside a few characters, with tested code."
keywords: [starfield, stars, ROL starfield, parallax, character animation]
---

# A starfield in characters
Stars move across the whole screen at four speeds, which gives a feeling of depth. The page shows how to do this by moving the pixels inside 16 characters, without changing the screen.

## facts
- The stars move inside 16 characters. The screen does not change, so the cost is the same however many stars you see.
- Each of the 8 pixel lines in the characters is a lane for stars, 128 pixels long. `ROL` over the 16 bytes moves the whole lane one pixel to the left. The pixel that leaves comes in again at the right.
- Lanes with different speeds (1–4 pixels per frame) give the feeling of depth.
- Every screen row starts at a different place in the 16 characters, so it is hard to see that the stars repeat.

## lookup — cost
| event in the example | raster line (PAL) |
|---|---:|
| movement starts | 251 |
| movement is finished | 280 |

Together the eight lanes move 17 pixels per frame. All of this happens in the bottom border.

## pictures
| one moment | later |
|---|---|
| ![White dots spread over a black screen](../images/starfield-1.png) | ![The dots in new places](../images/starfield-2.png) |

## examples
The whole program: [../examples/effects/starfield.asm](../examples/effects/starfield.asm)

The most important lines:

```kickass excerpt
.const CHARS = $3000            // characters 0-15 are 128 pixels of sky, 8 lines high
.const frames = $c000            // frame counter
// ...
irq:
    asl $d019
finished:
    .for (var y = 0; y < 8; y++) {
        ldx #speed.get(y)
!:      lda CHARS + y           // the left pixel comes in again at the right
        asl
        .for (var c = 15; c >= 0; c--) rol CHARS + c*8 + y
        dex
        bne !-
    }
    inc frames
done:
    jmp $ea81

codes:
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte (c + r*7 + (r*r)) & 15

* = CHARS
.for (var c = 0; c < 16; c++) .for (var y = 0; y < 8; y++)
    .byte floor(first.get(y)/8) == c ? $80 >> (first.get(y) & 7) : 0
```

## constraints
- Change the characters only while they are not shown. The bottom border is a good place.
- To put more than one star in a lane, set more bits in the 16 bytes.
- For stars at any place and speed, use sprites or draw pixels in a bitmap.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the lines where the movement starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the eight lanes: 0 wrong pixels of 64,000 after 75, 105 and 137 frames. The test does not repeat this, because the picture changes every frame.
- A copy that starts one line later fails the test, as it should.

## links
- dots that fly towards you: [3d-dots.md](3d-dots.md)
- 72 stars from 8 sprites: [sprite-stars.md](sprite-stars.md)
- text scroller: [scrolltext.md](scrolltext.md)
- more than eight sprites: [sprite-multiplexer.md](sprite-multiplexer.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Richard Bayliss, [ROL Starfield using $D018](https://codebase64.net/doku.php?id=base:rol_starfield_using_d018) — CC BY-NC-SA 4.0
