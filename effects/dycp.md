---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "DYCP scroller: every character of the text has its own height, drawn into a charset."
keywords: [DYCP, different Y character position, sine scroller, wobble scroller, character graphics]
---

# DYCP: a scroller where each letter has its own height
The letters of a scrolling text ride up and down on a wave. The page explains how the program draws them into a character set in every frame, and how long that takes.

## facts
- DYCP means Different Y Character Position. Each character of a scrolling text has its own vertical position, usually from a sine table, so the text moves like a wave.
- DYCP is not a color effect. The VIC-II cannot move single characters up or down, so the program draws the text again at new heights in every frame.
- The program uses the screen area as a small bitmap. Each column has its own character codes, and the program draws the glyphs (the shapes of the letters) into those characters.
- A glyph covers two characters when its height is not a multiple of 8. Two characters per column are therefore enough: 80 for 40 columns.

## sequence
1. Wait for a raster line below the scroll area, so that nobody sees the drawing.
2. Move the fine scroll in `$D016` one step. After 8 pixels, go to the next character of the text and move the sine phase by one column, so each letter keeps its height.
3. Clear the 80 characters.
4. For each column, get the height from the sine table. `height / 8` picks the screen row, and `height and 7` is the offset inside the character.
5. Write the column's two character codes to the screen. Put an empty character above and below them to erase the old position.
6. Copy the 8 bytes of the glyph into the two characters, starting at the offset.

## constraints
- The wave may move at most one character row per frame. Otherwise the empty character above and below does not erase the old position.
- The area needs one more row than the glyphs can reach, because the row below is cleared too. The example uses 6 rows for heights 0–31.
- All drawing MUST finish before the raster reaches the scroll area again.
- The message in the example is 256 characters long, so its index starts again at the beginning by itself.

## facts — timing
| event in the example | raster line (PAL) |
|---|---:|
| drawing starts | 116 |
| drawing is finished | 60, in the next frame |
| scroll area starts | 67 |

- Drawing 40 columns this way takes most of a PAL frame. For music and more effects, unroll the copy loop or use fewer columns.

## pictures
| one moment | later |
|---|---|
| ![White text shaped like a wave](../images/dycp-1.png) | ![The text moved to the left, on the same kind of wave](../images/dycp-2.png) |

## examples
The whole program: [../examples/effects/dycp.asm](../examples/effects/dycp.asm)

The most important lines:

```kickass excerpt
column:
    txa                         // y = sine[phase + 4*column], 0-31
    asl
    asl
    clc
    adc phase
    tay
    lda sine,y
    sta height
    lsr
    lsr
    lsr
    tay
    lda rowlo,y
    sta ptr
    lda rowhi,y
    sta ptr+1
    txa                         // blank above, two glyph cells, blank below
    tay
    lda #BLANK
    sta (ptr),y
    tya
    clc
    adc #120
    tay
    lda #BLANK
    sta (ptr),y
    tya
    sec
    sbc #80
    tay
    txa
    asl
    sta (ptr),y
    ora #1
    sta cell
    tya
    clc
    adc #40
    tay
    lda cell
    sta (ptr),y

    txa                         // source glyph = message[first + column]
    clc
    adc first
    tay
    lda message,y
    asl
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster lines where drawing starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places the ROM font at the expected heights: 0 wrong pixels in the scroll area in 6 frames with different fine scroll and text position. The test does not repeat this, because the picture changes every frame.
- Both checks fail when they should: the raster test on a copy that starts one line earlier, and the picture check on a copy that uses a wrong offset inside the character.

## links
- a logo that bends in both directions: [bent-picture.md](bent-picture.md)
- large letters as sprites: [sprite-wave.md](sprite-wave.md)
- the same idea for sprites: [dysp.md](dysp.md)
- plain text scroller: [scrolltext.md](scrolltext.md)
- interrupt setup: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 6](http://www.ffd2.com/fridge/chacking/c=hacking6.txt), "DYCP - Horizontal Scrolling"
- codebase64.net, which points to that article: [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
