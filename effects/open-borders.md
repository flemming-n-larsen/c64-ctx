---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Open the top, bottom and side borders and show sprites there, on PAL and NTSC."
keywords: [open borders, border removal, side border, sprites in border, 24 rows, 38 columns]
---

# Open the borders
Remove the top, bottom and side borders and show sprites there. The page lists the raster lines that work and explains the timing that the side borders need.

## facts
- The VIC-II closes the bottom border on raster line 251 with 25 rows (`$D011` bit 3 = 1) and on line 247 with 24 rows (bit 3 = 0).
- Switch from 25 to 24 rows after line 247 and before line 251. Then neither of the two comparisons closes the border. The bottom border stays open, and so does the top border of the next frame.
- The side borders work the same way with 40 and 38 columns (`$D016` bit 3). Here you must make the switch on every line, at an exact cycle.
- You can show sprites in an open border, but text and bitmaps do not continue there. Instead the VIC-II shows the byte at the last address of its bank (`$3FFF` in bank 0) in black. Set that byte to 0 for an empty border.

## lookup — which lines work for the top and bottom borders
The tables show on which raster interrupt line `$D011` is changed. They were measured on PAL with the first example, which also works on NTSC:

| change to 24 rows on line | result |
|---|---|
| 246, 247 | closed |
| 248, 249, 250 | open |
| 251, 252 | closed |

| change back to 25 rows on line | result |
|---|---|
| 252, and 0 or 246 in the next frame | open |
| 247 or 251 | closed |

## facts — sprites
- A sprite with Y = `n` is shown on raster lines `n+1` to `n+21`: Y = 20 gives lines 21–41, and Y = 253 gives lines 254–274.
- Sprite Y has 8 bits, but a PAL frame has 312 lines and an NTSC frame 263. On PAL, a sprite with a low Y in the top border therefore appears again at the bottom: Y = 20 also starts on line 277. Switch that sprite off or move it before line 256.
- On NTSC, lines 0 to 11 come at the bottom of the picture, after line 262. A sprite at Y = 253 is complete there, as on PAL.

| sprite Y on NTSC | where it is seen in VICE |
|---|---|
| 0–6 | at the bottom only, from line Y + 257; the last rows are cut off |
| 7–10 | the first rows at the bottom, the last rows at the top |
| 11–26 | at the top, without its first rows |
| 27–253 | complete |
| 254, 255 | at the bottom, without its last rows |

## pictures
| top and bottom open | side borders open too, on the sprite lines |
|---|---|
| ![A white sprite in the top border and a yellow one in the bottom border](../images/open-borders-top-bottom.png) | ![Eight colored sprites form a band across the full width, below the screen](../images/open-borders-sides.png) |

In the left picture you can see the white sprite again at the bottom edge. That is the second match of its Y value.

## examples
The first program opens the top and bottom border.

The whole program: [../examples/effects/open-borders.asm](../examples/effects/open-borders.asm)

The most important lines:

```kickass excerpt
.const OPEN  = 249              // select 24 rows on this line
.const CLOSE = 252              // back to 25 rows on this line
// ...
irq:
    asl $d019
    lda #$13                    // 24 rows: line 251 no longer closes the border
    sta $d011
!:  lda $d012
    cmp #CLOSE
    bne !-
    lda #$1b                    // 25 rows again, before line 247 of the next frame
    sta $d011
finished:
    jmp $ea81
```
The second program opens the side borders, inside the open bottom border. Eight sprites cover the full width. It finds out if the machine is PAL or NTSC and has one loop for each.

The whole program: [../examples/effects/open-borders-sides.asm](../examples/effects/open-borders-sides.asm)

The most important lines:

```kickass excerpt
.const LINE  = 247              // stable raster: irq1 here, irq2 on the next line
.const SPRY  = 253              // sprite rows are shown on lines SPRY+1 to SPRY+21
// ...
    lda ntsc
    beq pal
    bit $02
    ldx #58
!:  dex
    bne !-
    ldx #22
open_ntsc:
    dec $d016                   // 6
    inc $d016                   // 6
    .fill 15, NOP               // 30
    dex                         // 2
    bne open_ntsc               // 3, total 47: eight sprites take the other 18
    beq closed
pal:
    nop
    nop
    ldx #56
!:  dex
    bne !-
    ldx #22
open:
    dec $d016                   // 6 cycles: 38 columns when the border would start
    inc $d016                   // 6: 40 columns again
    .fill 13, NOP               // 26
    bit $00                     // 3
    dex                         // 2
    bne open                    // 3, total 46: eight sprites take the other 17
closed:
```

## constraints
- One pass of the side border loop must take exactly one raster line. Eight sprites use 17 of the 63 cycles on PAL, so that loop has 46. On NTSC they use 18 of the 65 in this loop, and 47 are left. With another number of sprites you need another loop.
- The first `DEC $D016` must also start at the right cycle: cycle 50 here, on PAL and NTSC. On NTSC, one cycle earlier or later already leaves a border closed on the first line.
- X counts to 503 on PAL and to 511 on NTSC before it starts again at 0. For a sprite in the left border, subtract from 504 or 512.
- Next to text, you can use at most four sprites: [../sprites/open-sides-over-text.md](../sprites/open-sides-over-text.md).
- There are no bad lines below line 247, so the bottom border is the easiest place. In the text area you must move the bad lines away first. See [fld.md](fld.md).

## verification
- Covers: PAL and NTSC (6567R8) in VICE. Real hardware and the old NTSC chip with 64 cycles have not been run. A real screen can show more or fewer lines than VICE.
- `scripts/test-vice.ps1` assembles and runs the examples. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The pictures were checked pixel by pixel before they were locked: background and sprites in the open areas, and sprites in both side borders on lines 254–274.
- The tables come from runs of changed copies. The test does not repeat them. The table for NTSC was measured at ten values of Y, and the values between them follow from the lines that VICE shows: 28 to 262 and 0 to 11.
- A copy with `OPEN` = 251 fails the test, as it should.

## links
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- sprites at different heights in the side border: [dysp.md](dysp.md)
- a large object made of many sprites: [../sprites/big-objects.md](../sprites/big-objects.md)
- sprite setup: [../sprites/display.md](../sprites/display.md)
- where the screen and borders are: [../concepts/screen-geometry.md](../concepts/screen-geometry.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 6](http://www.ffd2.com/fridge/chacking/c=hacking6.txt), "Opening the borders"
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
