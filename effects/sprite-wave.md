---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A scroller of 15 large sprite letters on a wave, with 8 hardware sprites."
keywords: [sprite scroller, sprite letters, wave scroller, sine scroller, multiplexer, big letters]
---

## facts
- Sprite letters move to any pixel, in front of or behind other graphics, and without drawing anything. Only positions and pointers change.
- Eight sprites side by side cover 192 pixels. A line of 320 pixels needs 14 letters, and one more that comes in on the right.
- **The wave makes it possible.** With one whole wave over 16 letters, no raster line meets more than 8 letters. A hardware sprite is used again further down. This is the multiplexer of [sprite-multiplexer.md](sprite-multiplexer.md).
- Every letter has 24 pixels, so the text needs a new letter on the left only every 24 pixels. Then the wave steps one letter too, so each letter keeps its height.
- The letters come from the character ROM, 3 times larger. 7 lines of a character become the 21 lines of a sprite.

## lookup
The distance in lines between letters that use the same hardware sprite, the worst of all 256 positions of the wave. At least 29 lines are needed.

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
.const COUNT = 15               // letters on the screen: 14 whole ones, and one that comes in
.const LAST  = 251              // below the picture
.const TOP   = 70               // y of the highest letter
.const WAVE  = 64               // the letters move so many lines up and down from the middle
.const STEP  = 16               // from letter to letter, 256 is a whole wave
.const LETTERS = $2000          // 64 sprites
.const from  = $f7
.const to    = $f9
// ...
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
    ora with,y
    sta $d010
!:  tya
    asl
    tay
    lda objy,x
    sta $d001,y
    lda objx,x
    sta $d000,y
    inc next
    rts
```

## constraints
- A flat wave does not work: with 8 letters or more on one line, letters disappear. Check a new wave with the table first.
- X needs 9 bits. `$D010` is shared by all sprites, so each change MUST keep the other 7 bits.
- The message is 256 characters long here, so its index starts again by itself.
- All 8 hardware sprites are in use on the height of the wave.
- Each letter has one color, or three in multicolor with 12 dots across.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that places the letters of the character ROM: 0 wrong pixels of 64,000 in 8 moments. The test does not repeat this, because the picture changes every frame.
- The table of distances was calculated for all 256 positions of the wave, with the same sine and 15 letters.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts two lines earlier.

## links
- how the sprites are shared: [sprite-multiplexer.md](sprite-multiplexer.md)
- a wave of ordinary characters: [dycp.md](dycp.md)
- sprites on sine paths: [dysp.md](dysp.md)
- a plain text scroller: [scrolltext.md](scrolltext.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
