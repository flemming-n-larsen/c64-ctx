---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Keep positions as tile and place in the tile: collision lookup in 26 cycles, sprite X in 73."
keywords: [object position, world coordinates, map collision, subpixel, sprite position]
---

# Where things are in a level
How to store the position of an object in a level that is much wider than the screen. With this form you can quickly ask the map what is at a place, and still find where the sprite goes on the screen.

## facts
- A level is wider than a sprite register can hold, so an object needs 16 bits for each direction.
- The level is built from tiles. Choose the bits so that the high byte is the number of the tile. Then you can ask the map what is there without any shifting. With positions in pixels, the same question takes 91 to 93 cycles: see [tilemaps.md](tilemaps.md).
- With tiles of 32 pixels, the low byte has 5 bits for the pixel and 3 bits left over. Those 3 bits hold eighths of a pixel, so slow movement and acceleration come for free.
- A tile is 4 × 4 characters here. With tiles of 16 pixels, there are 4 bits for the pixel and 4 for parts of it, and `spritex` has to shift once more.
- You pay for this when you place the sprite. The routine subtracts the camera, which is the left edge of the screen, and shifts the result down to pixels.

## lookup
| bits | 15–8 | 7–3 | 2–0 |
|---|---|---|---|
| mean | the tile | the pixel in the tile, 0–31 | eighths of a pixel |

| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `tileat` | the tile at a place | `px`, `py` | A | 17 | 25–26 |
| `move` | move, in eighths of a pixel | `speed`, −128 to 127 | `px` | 18 | 24–25 |
| `spritex` | sprite X from the place and the camera | `px`, `camera` | A = X, carry = bit 8; Y = 0: outside | 49 | 39–73 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

A speed of 8 is one pixel per frame, and 127 is nearly 16 pixels.

## examples
The whole program: [../examples/game/positions.asm](../examples/game/positions.asm)

The most important lines:

```kickass excerpt
// A position is two bytes. High byte: the tile, 32 pixels wide.
// Low byte: 5 bits for the pixel inside the tile, and 3 bits for eighths of a pixel.
.const px = $f7
.const py = $f9
.const speed = $fb              // with sign, in eighths of a pixel
.const at = $fd
.const camera = $02             // the left edge of the screen, in the same form
.const MAPWIDTH = 40
.const MAPHEIGHT = 24
// ...
// The X of a sprite for an object at px: A = low byte, carry = bit 8.
// Y = 0 when it is outside the screen and must be switched off.
spritex: {
    lda px
    sec
    sbc camera
    tay
    lda px+1
    sbc camera+1
    tax
    tya
    clc
    adc #<(24 * 8)              // the left edge of the screen is X = 24
    tay
    txa
    adc #>(24 * 8)
    cmp #>(344 * 8)
    bcc visible
    bne outside
    cpy #<(344 * 8)             // the right border begins at 344
    bcs outside
visible:
    sta at+1
    tya
    lsr at+1
    ror
    lsr at+1
    ror
    lsr at+1                    // bit 8 of X is left in at+1 now
    ror
    lsr at+1
    ldy #1
    rts
outside:
    ldy #0
    rts
}
```

## constraints
- `px` MUST be inside the map in `tileat`: the routine does not check it. 40 × 24 tiles are 1280 × 768 pixels.
- `tileat` only looks at one point. To let a figure stand on a floor, ask for the point between its feet. To stop it at a wall, ask for its front edge.
- An object MUST NOT move more than the thickness of a wall in one step, or it can jump over the wall. Here a wall is 32 pixels thick.
- `spritex` says "outside" when the left edge of the sprite is more than 24 pixels left of the picture, or in the right border. A sprite of double width is then still partly visible at the left.
- `camera` is the left edge of the picture, in the same form as the positions. Its low 3 bits SHOULD be 0, so all objects are rounded in the same way.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `tileat` was tested with all 960 tiles, and `move` with all 256 speeds from 20 places. `spritex` was tested with 4096 places in a row, each an eighth of a pixel from the last, from outside on the left to outside on the right.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the left edge at 23 fails the test, as it should.

## links
- the map, and the level as characters: [tilemaps.md](tilemaps.md)
- moving the picture: [scrolling.md](scrolling.md)
- speed, jump and gravity: [../math/fixed-point.md](../math/fixed-point.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: Cadaver, [Rant 4: scrolling](https://cadaver.github.io/rants/scroll.html), which has a part on coordinates of game objects. The code is this repository's own.
