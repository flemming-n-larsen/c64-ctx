---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "More than eight sprites: use each hardware sprite again further down, with tested code."
keywords: [sprite multiplexer, more than 8 sprites, sprite reuse, y sort, 24 sprites]
---

# Show more than eight sprites
The C64 has eight hardware sprites, but you can use each one again further down the screen. The example shows 24 objects this way. The page also tells how far apart the objects must be.

## facts
- The VIC-II can show only eight sprites on one raster line. When the 21 lines of a hardware sprite are finished, you can use that sprite again.
- The program sorts all objects by Y. The first eight get hardware sprites 0–7. Object 8 then uses the hardware sprite of object 0, object 9 that of object 1, and so on.
- A raster interrupt after each finished sprite writes the new Y, X, color and image pointer.
- Objects move little from frame to frame, so the list is almost sorted already. Insertion sort, which puts each object in its place one by one, is fast on such a list.

## sequence
1. Below the picture: move the objects, sort them by Y, and set up the first eight.
2. Set the raster interrupt to the line after object 0 ends: its Y + 22.
3. In the interrupt, give that hardware sprite to the next object.
4. If the line for the next change is already here, make that change at once. Otherwise set the interrupt for it.
5. After the last object, set the interrupt for the bottom of the picture again.

## pictures
| one moment | later |
|---|---|
| ![Three waves of eight colored squares](../images/multiplexer-1.png) | ![The same squares in new positions](../images/multiplexer-2.png) |

24 objects from eight hardware sprites. The color shows the object number, so each color appears three times.

## examples
The whole program: [../examples/effects/sprite-multiplexer.asm](../examples/effects/sprite-multiplexer.asm)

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

place:                          // object order[next] goes to hardware sprite next & 7
    ldy next
    ldx order,y
    tya
    and #7
    asl
    tay
    lda objy,x
    sta $d001,y
    lda objx,x
    sta $d000,y
    tya
    lsr
    tay
    txa
```

## constraints
- You cannot have more than eight objects on any raster line.
- The Y distance between an object and the one eight places later in the list must be large enough. In the example 29 lines worked, and 26 did not. With 26, the program had no time to change all the sprites that ended at about the same line.
- After you write a new `$D012` value, clear `$D019`. Without that, an interrupt from the old line was still waiting. It came at once and moved a sprite that was still being shown.
- The example keeps X below 256. To use the full width, also update `$D010`.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks that the picture ends on the same line each frame. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws all 24 objects at the positions in memory: 0 wrong pixels in 6 frames. The test does not repeat this, because the picture changes every frame.
- The smallest distance was found by running copies with other values of `STEP`.
- A copy with `LAST` = 252 fails the test, as it should.

## links
- a scroller of 15 sprite letters: [sprite-wave.md](sprite-wave.md)
- sprite setup: [../sprites/display.md](../sprites/display.md)
- one large object instead of many loose ones: [../sprites/big-objects.md](../sprites/big-objects.md)
- sprites at different heights: [dysp.md](dysp.md)
- interrupt setup: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
