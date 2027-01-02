---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "A level of 1024 x 256 characters from 16 KB of tiles, up to 8 pixels per frame any way."
keywords: [scrolling, tile map, large level, fast scrolling, color RAM scroll, double buffer]
---

# Scroll a level that is larger than memory
A level of 1024 × 256 characters is 262,144 bytes as characters, four times the memory of a C64. As tiles it is 16 KB. This page scrolls it up to 8 pixels per frame in all directions, with colors and a fixed panel. A second program gives every character in a tile its own color, at up to 4 pixels per frame.

## facts
- The level stays in memory as tiles of 4 × 4 characters. The program never writes it out as characters. Each new column or row at the edge of the screen comes from the tiles.
- As on [scrolling.md](scrolling.md) there are two screens. The program makes the hidden one by copying the visible one, moved by one character, and then adds the new column and the new row.
- Each tile has one color. The colors then only change where one tile ends and the next begins. In a step to the side that is one column in four, and in a step up or down it is one row in four. The other colors in color RAM are right already.
- The program moves the colors inside color RAM itself: it reads the neighbor and writes it. No copy of the colors is needed.
- There is time for a new screen in every frame, so the picture can move 8 pixels per frame, sideways and up or down at once. It can also turn at any moment, because the next screen is made only after the camera has moved.
- The map is 256 tiles wide, so each row of tiles is one page. The high byte of the address is the row, and no multiplication is needed.
- The 16 characters of a tile lie in 16 tables with the tile number as index. This allows 256 different tiles.

- **Every character its own color:** the program then moves all 840 colors in each step, still inside color RAM. One color takes 9 cycles, which is less than looking it up from its character.
- The colors are moved in two halves, the upper one first. It is ready before the beam reaches the level, and the lower half before the beam gets that far.
- When the picture moves down, each row needs the row above it. The rows are then done from the bottom up, and row 10 is saved first, because the lower half needs it after the upper half has overwritten it.

## lookup
| work | starts | done |
|---|---|---|
| colors of the new screen | line 248, below the picture | line 11 of the next frame or before |
| camera, and the next hidden screen | after the colors | line 78–188 |

The level starts in line 55, so the colors are done long before the beam gets there. The second row of the table is from frames where a new screen was made. The latest line, 188, belongs to frames with a step in both directions.

| every character its own color | done at the latest | the beam is there |
|---|---|---|
| rows 0–10 of the colors | line 11 | line 55 |
| rows 11–20 of the colors | line 77 | line 143 |
| camera, and the next hidden screen | line 245 | line 248: the next frame begins |

| data | bytes |
|---|---:|
| map, 256 × 64 tiles | 16384 |
| each kind of tile, 16 characters and a color | 17 |
| each kind of tile with 16 colors | 32 |
| two screens | 2048 |

| | this page | [scrolling.md](scrolling.md) |
|---|---|---|
| level in memory | tiles | characters |
| largest level in 16 KB | 1024 × 256 characters | 128 × 128 characters |
| fastest speed tested | 8 pixels per frame | 2 sideways, 1 up or down |
| color | one for each tile | one for each character |

## examples
![Hills with grass, a tree and a ladder, rock to the left, and a panel with score, lives and time](../images/scroll-tiles.png)

The camera follows a list of speeds here. In a game, let it follow the player.

The whole program: [../examples/game/scroll-tiles.asm](../examples/game/scroll-tiles.asm)

The hidden screen is made from the visible one. There is one copy of this code for each of the 8 directions and for both screens:

```kickass excerpt
.macro Shift(screen, hidden, dx, dy) {
    ldx #38
next:
    .for (var r = max(0, -dy); r < ROWS - max(0, dy); r++) {
        lda screen + (r + dy) * 40 + max(0, dx),x
        sta hidden + r * 40 + max(0, -dx),x
    }
    dex
    bmi done
    jmp next
```

The colors, for a step to the right:

```kickass excerpt
    lda #0                      // to the right: columns where a tile begins
    sec
    sbc subx
    and #3
    tax
!:  .for (var r = 0; r < ROWS; r++) {
        lda C + r * 40 + 1,x
        sta C + r * 40,x
    }
    txa
    clc
    adc #4
    tax
    cpx #39
    bcs !+
    jmp !-
```

Every character has its own color here: [../examples/game/scroll-colors.asm](../examples/game/scroll-colors.asm). The stones, the grass and the bricks mix colors inside one tile.

![Grass with light and dark green, earth with orange stones, bricks in three colors and a gray ladder](../images/scroll-colors.png)

One half of the colors. There is one copy of this code for each direction:

```kickass excerpt
.macro Half(from, to, dx, dy) { // the rows from ... to-1
    ldx #dx > 0 ? 0 : 39
next:
    .for (var i = from; i < to; i++) {
        .var r = dy < 0 ? from + to - 1 - i : i     // never overwrite a row that is still needed
        .if (r + dy >= 0 && r + dy < ROWS) {
            .if (dy < 0 && r == HALF) lda saved + dx,x
            else lda C + (r + dy) * 40 + dx,x
            sta C + r * 40,x
        }
    }
```

## constraints
- With a color for every character, the camera MUST NOT move more than 4 pixels per frame each way. In the slowest frame, with a step to the side right after a step up, only 3 lines are left for the game.
- The camera MUST NOT move more than 8 pixels per frame in any direction. The screen is moved by one character at most.
- At 8 pixels per frame there is a new screen in every frame, and little time is left for the game. At 4 pixels per frame every second frame is free of this work.
- In the first program each tile MUST have one color only. If each kind of character always has the same color, [scrolling.md](scrolling.md) shows another way.
- A level of this width MUST start at a page boundary.
- The first screen MUST be drawn completely. `everything` does it, one character at a time. It is slow, so call it before the picture is shown.
- A change in the level, such as a gem that was taken, MUST be written to the map, to both screens and to color RAM.
- The panel, the black lines and the time of the split follow the same rules as on [scrolling.md](scrolling.md).

## verification
- Covers: the scrolling, its speed and the time, on PAL in VICE. NTSC and real hardware have not been run.
- The camera moves for 2000 frames with 20 different speeds, also against the edges of the level. The program stops with a red border if a frame is lost.
- After every 16th frame the program compares all 840 characters and colors with the map, one by one, and stops with a white border at a difference.
- A separate program in Python read the map, the screen and color RAM from VICE at the end: no differences.
- The program with a color for every character is tested in the same way, for 2000 frames with speeds up to 4. With 8 pixels per frame upwards, a frame was lost.
- `image:` locks the last picture.
- `scripts/test-vice.ps1` runs the program and checks the lines in the table. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that moves the wrong rows of colors and one that takes the new column from the wrong tile both fail the test, as they should. So does a copy of the second program that moves the rows in the wrong order.

## links
- the split, the panel and a level stored as characters: [scrolling.md](scrolling.md)
- what is at a place, for collisions: [tilemaps.md](tilemaps.md), [positions.md](positions.md)
- pack the map: [../algorithms/packers.md](../algorithms/packers.md)
- layers at different speeds: [../effects/parallax.md](../effects/parallax.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: Cadaver, [Rant 4: multidirectional scrolling and game world](https://codebase64.net/doku.php?id=base:rant4) — CC BY-NC-SA 4.0. The code and graphics are this repository's own.
