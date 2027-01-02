---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Scroll a level of many screens in all directions, with colors and a fixed panel."
keywords: [scrolling, multidirectional, double buffer, color RAM scroll, status panel]
---

# Scroll a large level in all directions
How to scroll a level of many screens up, down and sideways, with its colors, above a panel that stands still.

## facts
- `$D016` and `$D011` can move the picture 0 to 7 pixels. After that, the whole screen must move one character.
- There is no time to do that in the visible screen. So the program has two screens. It draws the next one while the other is shown, and one write to `$D018` changes them.
- There is only one color RAM, so the program must rewrite it in the frame that shows the new screen. Here every character has a fixed color. The program looks up the colors from the new screen, row by row from the top. It starts below the picture and stays ahead of the beam all the way down.
- The program copies the hidden screen from the level, not from the visible screen. This way all directions use the same code, and it does not have to draw edges.
- The panel needs a split: the program changes the VIC's settings at a fixed line. Black lines hide the uneven edge of the scrolling part.

## lookup
| frame | work | from line | done in line |
|---|---|---:|---:|
| the picture only moves inside a character | two registers | 248 | |
| before a new screen | draw 840 characters on the hidden screen | 248 | 76–78 of the next frame |
| with the new screen | 840 colors | 248 | 169 of the next frame |

| line | what the VIC does |
|---:|---|
| 55–215 | the level: 161 lines, 304 pixels wide |
| 216–222 | black: a forbidden mode, `$D011` = `$77` |
| 223–246 | the panel, three rows, YSCROLL 7, XSCROLL fixed |
| 248 | new scroll values and screen |

## examples
![Part of a level with hills and trees, and a panel with score, lives and time below it](../images/scrolling.png)

`movecamera` moves by itself here. In a game, let it follow the player.

The whole program: [../examples/game/scrolling.asm](../examples/game/scrolling.asm)

The most important lines:

```kickass excerpt
// ---- one round per frame ----
loop:
    lda last
!:  cmp frames                  // the panel has started
    beq !-
    inc last
    lda last
    cmp frames                  // is a frame lost?
    beq !+
    jmp late
!:  lda #248                    // the panel is over
!:  cmp $d012
    bne !-
swap:
    lda fine011                 // show the place that was calculated last time
    sta $d011
    lda fine016
    sta $d016
    lda which                   // $80 = screen A, $90 = screen B; both with the characters at $2800
    ora #CHARSET / $0400
    sta $d018
    lda #6
    sta $d021
    lda moved                   // another screen: it needs its colors
    beq nocolors
    jsr colors1
colored:
    lda #0                      // no new screen in the frame after a new screen
    sta moved
    jsr movecamera
    jsr place
    lda nextcolumn              // still inside the same character?
    cmp column
    bne hold
    lda nextrow
    cmp row
    bne hold
    jsr setfine
hold:                           // else the picture waits one frame
    jmp loop

nocolors:
    jsr movecamera
    jsr place
    jsr setfine
    lda nextcolumn
    cmp column
    bne !+
```

## constraints
- One frame is too short to show a new screen and also draw the next hidden one. So there are at least two frames from one new screen to the next. When the camera wants to go faster, the picture waits one frame and then catches up.
- The camera moves 2 pixels sideways and 1 up or down per frame here. For more speed see [scroll-tiles.md](scroll-tiles.md).
- You MUST change `$D011` between cycle 55 of line 215 and cycle 11 of line 216. If you do it later, line 216 can become a bad line, and the panel shows the wrong row.
- The last row of the level needs up to 7 lines after line 215. That is why the panel starts in line 223, and why the lines between are black.
- You MUST set 38 columns and 24 rows, so the border hides the edges that are being filled.
- The game itself, sprites and music must share the time that is left. The frame with colors has the least. Sprites also take cycles from the split.
- If every place in the level has a color of its own, the color table does not work, and you must copy the colors. [scroll-tiles.md](scroll-tiles.md) shows how, at up to 4 pixels per frame. With a [REU](../io/reu.md) there is more time.

## verification
- Covers: the scrolling, the split and the time, on PAL in VICE. NTSC, which has fewer lines, and real hardware have not been run.
- The camera moves over the level for 1500 frames, back and forth in both directions. The program stops with a red border if a frame is lost.
- The picture was compared with a separate model at 15 moments, 14 of them while it moved: 0 wrong pixels in the level, and 0 in the black lines.
- `image:` locks the last picture.
- `scripts/test-vice.ps1` runs the program. `swap:` must come in line 248 and `colored:` in line 169 every time. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the colors of the last two columns fails the test, as it should.

## links
- a bitmap in all directions, with less to draw, but not safe on all machines: [../effects/agsp.md](../effects/agsp.md)
- a level larger than memory, and up to 8 pixels per frame: [scroll-tiles.md](scroll-tiles.md)
- the level: [tilemaps.md](tilemaps.md)
- layers at different speeds: [../effects/parallax.md](../effects/parallax.md)
- one line of text: [../effects/scrolltext.md](../effects/scrolltext.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- the loop of a game: [../tasks/game-loop.md](../tasks/game-loop.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: Cadaver, [Rant 4: multidirectional scrolling and game world](https://codebase64.net/doku.php?id=base:rant4) — CC BY-NC-SA 4.0. The code and graphics are this repository's own.
