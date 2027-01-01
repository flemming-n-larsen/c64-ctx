---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "72 stars at any place from 8 sprites: one pixel each, used again in 9 bands of the screen."
keywords: [sprite stars, starfield, sprite multiplexer, parallax, stars over picture]
---

# 72 stars from 8 sprites
White and gray stars move across the screen at different speeds, in front of a picture or behind it. The page shows how eight sprites become 72 stars, and how much CPU time that takes.

## facts
- Each sprite has one pixel. When the beam has passed it, the sprite gets a new place further down. The screen has 9 bands of 22 lines, so 8 sprites make 72 stars.
- All 8 sprites move down together. To keep the stars from standing in rows, there are 15 shapes with the pixel in different lines.
- Every star has its own place, speed and color. Near stars are bright and move 4 pixels per frame. Far stars are dark and move 1.
- The stars lie over any picture or text and need no screen memory. With `$D01B` they go behind it.

## lookup
| event | raster line (PAL) |
|---|---:|
| one band is set | 69–74, and every 22 lines after that |
| below the picture: stars move | 249 |
| finished, with the first band set | 280–282 |

| table | bytes |
|---|---:|
| X, shape, color and speed of 72 stars | 288 |
| bit 8 of X, Y and next line for 9 bands | 27 |
| 15 shapes | 960 |

## pictures
| one moment | 10 frames later |
|---|---|
| ![White and gray dots on black](../images/sprite-stars-1.png) | ![The dots in new places, the bright ones moved most](../images/sprite-stars-2.png) |

## examples
The whole program: [../examples/effects/sprite-stars.asm](../examples/effects/sprite-stars.asm)

The most important lines:

```kickass excerpt
.const BANDS = 9
.const STEP  = 22                       // lines from one band to the next
.const TOP   = 50                       // Y of the sprites in the first band
.const band  = $fb
.const SHAPES = $2000                   // 15 shapes, with the pixel in line 3 to 17
// ...
set: {                                  // the 8 sprites of band X
    lda ys,x
    .for (var s = 0; s < 8; s++) sta $d001 + s*2
    lda high,x
    sta $d010
    .for (var s = 0; s < 8; s++) {
        lda low + s*BANDS,x
        sta $d000 + s*2
        lda shape + s*BANDS,x
        sta $07f8 + s
        lda color + s*BANDS,x
        sta $d027 + s
    }
    lda next,x
    sta $d012
    rts
}

move: {                                 // all stars to the left, each with its own speed
    .for (var s = 0; s < 8; s++) {
        ldx #BANDS - 1
star:   lda low + s*BANDS,x
        sec
        sbc speed + s*BANDS,x
        sta low + s*BANDS,x
        bcs same
        lda high,x                      // over 256, or out at the left
        eor #1 << s
        sta high,x
        and #1 << s
        beq same
        lda #<343                       // in again at the right
        sta low + s*BANDS,x
same:   dex
        bpl star
    }
    rts
}

.const r = List()
.var v = 4711
```

## constraints
- Setting up one band takes about 5 raster lines of CPU time, so 9 bands take 45 lines of every frame. The sprites themselves take more cycles on every line of the screen.
- All 8 sprites are in use. If you need other sprites, they must take the place of some stars.
- The pixel MUST be in line 3 to 17 of the shape. The program needs the lines around it to set up the next band.
- If other interrupts are running, the interrupt at the edge of a band comes late. Then a star is cut or jumps.
- X goes from 0 to 343. Stars with X under 24 are behind the left border.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that reads the tables and places 72 pixels: 0 wrong pixels in 3 frames. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with everything one line lower fails the test, as it should.

## links
- dots that fly towards you: [3d-dots.md](3d-dots.md)
- stars in characters, without sprites: [starfield.md](starfield.md)
- more than eight sprites at any Y: [sprite-multiplexer.md](sprite-multiplexer.md)
- cycles that sprites take: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
