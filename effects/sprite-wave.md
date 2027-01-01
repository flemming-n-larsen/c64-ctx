---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A scroller of 15 large sprite letters on a wave, with 8 hardware sprites."
keywords: [sprite scroller, sprite letters, wave scroller, sine scroller, multiplexer, big letters]
---

# A scroller with large letters on a wave
Large sprite letters move across the screen on a wave. The page shows how 8 hardware sprites can show 15 letters, and which waves make this possible.

## facts
- Letters made of sprites can move to any pixel, in front of or behind other graphics. Nothing has to be drawn: only positions and pointers change.
- Eight sprites side by side cover 192 pixels. A line of 320 pixels needs 14 letters, plus one more that comes in on the right.
- **The wave makes it possible.** With one whole wave over 16 letters, there are never more than 8 letters on the same raster line. Each hardware sprite can then be used again further down. [sprite-multiplexer.md](sprite-multiplexer.md) explains this technique, the multiplexer.
- Every letter is 24 pixels wide, so the program only has to go to the next letter of the text every 24 pixels. The wave then moves on by one letter too, so each letter keeps its height.
- The letters come from the character ROM, made 3 times larger. 7 lines of a character become the 21 lines of a sprite.

## lookup
The table shows the distance in lines between letters that use the same hardware sprite. Each number is the worst of all 256 positions of the wave. At least 29 lines are needed.

| lines up and down from the middle | `STEP` 12 | 14 | 16 | 20 | 24 | 32 |
|---:|---:|---:|---:|---:|---:|---:|
| 40 | 25 | 32 | 40 | 34 | 25 | 40 |
| 48 | 30 | 39 | 48 | 41 | 30 | 48 |
| 64 | 40 | 52 | 64 | 55 | 40 | 64 |

| event | raster line (PAL) |
|---|---:|
| work for the next frame starts | 251 |
| first 8 letters are ready | 301–308 |

## pictures
| one moment | 46 frames later |
|---|---|
| ![Large letters in many colors on a wave](../images/sprite-wave-1.png) | ![The text has moved to the left](../images/sprite-wave-2.png) |

## examples
The whole program: [../examples/effects/sprite-wave.asm](../examples/effects/sprite-wave.asm)

The most important lines:

```kickass excerpt
more:                           // one or more hardware sprites are free: use them again
    asl $d019
again:
    jsr place
    lda next
    cmp #COUNT
    beq all
    jsr aim
    bcc again                   // the next line is already here
    jmp $ea81
all:
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #LAST
    sta $d012
    asl $d019
    jmp $ea81

aim:                            // interrupt when the sprite 8 places earlier has ended
    ldy next
    ldx order-8,y
    lda objy,x
    clc
    adc #22                     // y + 21 is its last line
    sta $d012
    asl $d019                   // forget an interrupt from the old line
    sec
    sbc #1                      // carry clear: the line is already here
    cmp $d012
    rts

place:                          // letter order[next] goes to hardware sprite next & 7
    ldy next
    ldx order,y
    tya
    and #7
    tay
    lda letter,x
    sta $07f8,y
    lda color,x
    sta $d027,y
    lda $d010                   // bit 8 of x
    and without,y
    sta $d010
    lda objhigh,x
    beq !+
    lda $d010
```

## constraints
- A flat wave does not work. Letters that share a hardware sprite then come too close to each other, and some disappear. Check a new wave with the table first.
- X needs 9 bits. All sprites share `$D010` for the highest bit, so each change MUST keep the other 7 bits.
- The message is 256 characters long here, so its index starts again at the beginning by itself.
- All 8 hardware sprites are in use over the whole height of the wave.
- Each letter has one color. In multicolor it can have three, but then it is only 12 dots wide.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that places the letters of the character ROM: 0 wrong pixels of 64,000 in 8 moments. The test does not repeat this, because the picture changes every frame.
- The table of distances was calculated for all 256 positions of the wave, with the same sine and 15 letters.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that starts two lines earlier fails the test, as it should.

## links
- how the sprites are shared: [sprite-multiplexer.md](sprite-multiplexer.md)
- a wave of ordinary characters: [dycp.md](dycp.md)
- sprites on sine paths: [dysp.md](dysp.md)
- a plain text scroller: [scrolltext.md](scrolltext.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
