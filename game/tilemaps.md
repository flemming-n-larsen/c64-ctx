---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Build a level from tiles, and ask what is at a place, for collisions."
keywords: [tile map, tiles, level data, background collision, map]
---

# Build a level from tiles
A level built from tiles, small blocks of 4 × 4 characters, takes little memory. This page shows how to store one, draw it, and ask what is at a place when something moves there.

## facts
- A level stored as characters is large: 160 × 96 characters take 15360 bytes. With tiles of 4 × 4 characters, the map is only 40 × 24 = 960 bytes, plus 16 bytes for each kind of tile.
- When the level starts, `expand` writes the whole level as characters once. Drawing and collisions are then simple and fast, but this costs the 15360 bytes.
- `charat` tells you which character is at a place in pixels. Number the characters so that all solid ones come together. Then one `CMP` tells you if something is a floor.
- Each character has a fixed color here, so the map needs no color data.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `charat` | the character at a place in the level | `px`, `py`, two bytes each | A | 54 | 91–93 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| data | bytes here |
|---|---:|
| map, one byte per tile | 960 |
| 8 tiles of 16 characters | 128 |
| colors of 12 characters | 12 |
| 12 characters | 96 |
| the level as characters | 15360 |

## examples
![Hills with grass, trees, clouds and a ladder](../images/tilemap.png)

The whole program: [../examples/game/tilemaps.asm](../examples/game/tilemaps.asm)

The most important lines:

```kickass excerpt
.const TILES_X = 40             // the level: 40 x 24 tiles of 4 x 4 characters = 160 x 96 characters
.const TILES_Y = 24
.const WIDTH   = TILES_X * 4
.const LEVEL   = $4000          // 160 x 96 characters, up to $7bff
.const CHARSET = $2800
.const SCREEN  = $0400

.const px   = $f7               // a place in the level in pixels: two bytes each, low byte first
.const py   = $f9
.const from = $fb
.const to   = $fd
// ...
// Which character is at px, py? In A. For collisions: is it floor, wall or gem?
charat: {
    lda py+1                    // row = py / 8, 0 to 95
    sta high
    lda py
    lsr high
    ror
    lsr high
    ror
    lsr high
    ror
    tay
    lda rowlow,y
    sta from
    lda rowhigh,y
    sta from+1
    lda px+1                    // column = px / 8, 0 to 159
    sta high
    lda px
    lsr high
    ror
    lsr high
    ror
    lsr high
    ror
    tay
    lda (from),y
    rts
high: .byte 0
}
charat_end:
```

## constraints
- The level as characters MUST fit in free memory. If your level is larger, keep only the tiles, and draw just the new row or column from them: see [scroll-tiles.md](scroll-tiles.md).
- A tile number MUST be 0 to 15 in `expand`, because tile number × 16 has to fit in one byte.
- `px` MUST be under 1280 and `py` under 768: the routine does not check it.
- Tiles 4 characters wide make the calculation easy, with shifts instead of multiplications.

## verification
- Covers: the routines, their cycles and the picture, on PAL in VICE. Real hardware has not been run.
- For all 15360 characters, `charat` on the finished level gives the same as a separate way through the map and the tiles.
- The picture was compared with a separate model of map, tiles and characters: 0 wrong pixels.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that writes three of the four rows in each tile fails the test, as it should.

## links
- positions where the high byte is the tile: [positions.md](positions.md)
- move over the level: [scrolling.md](scrolling.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- sprites against the background: [../sprites/collisions.md](../sprites/collisions.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: Cadaver, [Rant 4: multidirectional scrolling and game world](https://codebase64.net/doku.php?id=base:rant4) — CC BY-NC-SA 4.0. The code and graphics are this repository's own.
