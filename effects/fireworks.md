---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Letters of the BASIC screen become sprites, fly away in a curve and burst like fireworks."
keywords: [fireworks, sprite explosion, burst, letters to sprites, BASIC screen, demo start, particles, transition]
---

# Fireworks from the BASIC screen
One letter after the other jumps off the blue screen, flies in a curve, bursts in colors and is gone. Each letter in the air is a sprite. Like the falling letters on [basic-start.md](basic-start.md), this is a way to begin a demo, and it uses the same copy of the screen and the same black at the end.

## facts
- A letter becomes a sprite in three steps in one frame, below the picture: copy its eight bytes to a sprite block, take it away from the bitmap, and turn the sprite on in the same place. The sprite has the same pixels and the same color, so the change cannot be seen.
- The text is in the upper third of the screen, and a rocket has no room above it. So the letters jump up a little, fly toward the middle and fall. They burst lower down, where the screen is empty.
- The burst is an animation of 8 pictures. While a letter bursts, its sprite is twice as large in both directions. Then 24 × 21 dots cover 48 × 42 pixels.
- The color makes the burst: white first, then yellow, and then darker and darker in one of four rows of colors.
- Gravity is one addition per frame. The speed grows by 1/4 pixel in each frame.

## lookup
### From a place on the screen to a sprite
| | |
|---|---|
| x | 24 + 8 × column. From column 29 it needs bit 8 in `$D010` |
| y | 50 + 8 × row |
| sprite block | the eight bytes go to bytes 0, 3, 6 … 21, the others are 0 |
| middle of the letter | 4 pixels right and down |
| middle of a sprite of double size | 24 pixels right and 21 down: so move it 20 left and 17 up |

### Numbers of this effect
| | |
|---|---:|
| letters in the air at a time | 8 |
| time in the air | 22 to 38 frames |
| time of the burst | 16 frames |
| the 66 letters of a screen with `RUN` | 9.8 s |
| until all is black | 10.5 s |
| work in the frame that takes most time | about 4,900 of 19,656 cycles |

### Memory
| address | what |
|---|---|
| `$5000`–`$51FF` | the letters of the 8 sprites |
| `$5200`–`$53FF` | 8 pictures of the burst |
| all others | as on [basic-start.md](basic-start.md) |

## pictures
| letters jump away | and burst |
|---|---|
| ![The BASIC screen with some letters missing and others in the air](../images/fireworks-1.png) | ![Bursts in several colors below the text that is left](../images/fireworks-2.png) |

## examples
The whole program: [../examples/effects/fireworks.asm](../examples/effects/fireworks.asm). It imports the copy of the screen from [../examples/effects/basic-copy.asm](../examples/effects/basic-copy.asm).

The letter goes from the bitmap to the sprite. `q` points to its eight bytes in the character set, and `p` to its place in the bitmap:

```kickass excerpt
!:  lda (q),y
    sta to: $ffff               // one byte in each line of the sprite
    eor (p),y
    sta (p),y                   // and away from the bitmap
    lda to
    clc
    adc #3
    sta to
    iny
    cpy #8
    bne !-
```

One step up and down. The speed has 8 bits after the point:

```kickass excerpt
    clc
    lda up_low,x
    adc #GRAVITY
    sta up_low,x
    bcc !+
    inc up_high,x
!:  clc
    adc y_low,x
    sta y_low,x
    lda y_pixel,x
    adc up_high,x
    sta y_pixel,x
```

The colors of the burst, one for each picture:

```kickass excerpt
colors:    .byte 1, 1, 7, 7, 10, 8, 2, 9        // from white to dark
           .byte 1, 1, 13, 13, 5, 5, 11, 11
           .byte 1, 1, 3, 3, 14, 14, 6, 6
           .byte 1, 1, 15, 10, 10, 4, 4, 11
```

The pictures of the burst are calculated by the assembler: 16 rays with up to three dots each, which grow, sink a little and lose dots.

## constraints
- The change from letter to sprite MUST be done while the beam is outside the picture, and bitmap and sprite in the same frame.
- All sprites MUST be off before black closes. They would move the writes to other cycles.
- With 8 sprites, 8 letters are the most that can be in the air. For more, use a [multiplexer](sprite-multiplexer.md).
- A full screen of 1000 letters would take more than two minutes at this speed. Let several letters go without fireworks then.
- Letters in the first row fly behind the upper border for some frames, and cannot be seen there.
- The other limits are those of [basic-start.md](basic-start.md).

## verification
- Covers: the whole effect from the BASIC screen to black, on PAL in VICE. Real hardware and NTSC have not been run.
- The program checks that no pixel is left in the bitmap at the end, and that the work in each frame ended before the first row of the picture.
- The change was compared in a copy where the letters become sprites but do not move. With eight letters as sprites, all 384 × 272 pixels were the same as on the BASIC screen.
- The times come from the cycle counter of VICE, in one run.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that leaves the letters in the bitmap fails the test, as it should.

## links
- the same start with falling letters: [basic-start.md](basic-start.md)
- more than 8 sprites: [sprite-multiplexer.md](sprite-multiplexer.md)
- more about sprites: [../sprites/README.md](../sprites/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The code is this repository's own.
