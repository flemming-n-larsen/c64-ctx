---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Open the top, bottom and side borders and show sprites there, with tested code."
keywords: [open borders, border removal, side border, sprites in border, 24 rows, 38 columns]
---

## facts
- The VIC-II closes the bottom border on raster line 251 with 25 rows (`$D011` bit 3 = 1) and on line 247 with 24 rows (bit 3 = 0).
- Switch from 25 to 24 rows after line 247 and before line 251, and neither comparison closes the border. The bottom border stays open, and so does the top border of the next frame.
- The side borders work the same way with 40 and 38 columns (`$D016` bit 3), but the switch must be made on every line, at an exact cycle.
- An open border shows sprites. Text and bitmaps do not continue there: the VIC-II shows the byte at the last address of its bank (`$3FFF` in bank 0) in black. Set it to 0 for an empty border.

## lookup — which lines work for the top and bottom borders
Raster interrupt line where `$D011` is changed, measured with the first example:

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
- Sprite Y has 8 bits, and a PAL frame has 312 lines. A sprite with a low Y in the top border therefore comes again at the bottom: Y = 20 also starts on line 277. Switch it off or move it before line 256.

## pictures
| top and bottom open | side borders open too, on the sprite lines |
|---|---|
| ![A white sprite in the top border and a yellow one in the bottom border](../images/open-borders-top-bottom.png) | ![Eight colored sprites form a band across the full width, below the screen](../images/open-borders-sides.png) |

In the left picture the white sprite can be seen again at the bottom edge. That is the second match of its Y value.

## examples
Top and bottom border:

```kickass
// Open the top and bottom borders and show a sprite in each.
BasicUpstart2(start)
//! run: cycles=8000000

.const OPEN  = 249              // select 24 rows on this line
.const CLOSE = 252              // back to 25 rows on this line

* = $0810
start:
    sei
    lda #0
    sta $3fff                   // the VIC shows this byte in the open border
    ldx #62
    lda #$ff
!:  sta $3000,x                 // solid sprite
    dex
    bpl !-
    lda #$c0
    sta $07f8
    sta $07f9
    lda #100
    sta $d000
    sta $d002
    lda #20                     // sprite 0: top border
    sta $d001
    lda #253                    // sprite 1: bottom border
    sta $d003
    lda #0
    sta $d010
    sta $d017
    sta $d01d
    lda #1
    sta $d027
    lda #7
    sta $d028
    lda #3
    sta $d015
    lda #$7f                    // CIA interrupt off, raster interrupt on
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #OPEN
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=249 hits>=100
    asl $d019
    lda #$13                    // 24 rows: line 251 no longer closes the border
    sta $d011
!:  lda $d012
    cmp #CLOSE
    bne !-
    lda #$1b                    // 25 rows again, before line 247 of the next frame
    sta $d011
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=13eeeb364371b54e
                                //! picture: images/open-borders-top-bottom.png
    jmp $ea81
```

Side borders, inside the open bottom border. Eight sprites cover the full width:

```kickass
// Eight sprites across all of the opened bottom and side borders.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 247              // stable raster: irq1 here, irq2 on the next line
.const SPRY  = 253              // sprite rows are shown on lines SPRY+1 to SPRY+21
.const DELAY = 58

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #0
    sta $3fff
    sta $d017
    sta $d020
    ldx #62
    lda #$ff
!:  sta $3000,x
    dex
    bpl !-
    ldx #7
!:  lda #$c0
    sta $07f8,x
    txa
    clc
    adc #1
    sta $d027,x
    dex
    bpl !-
    ldx #15
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #%11000001              // sprites 0, 6 and 7 have x above 255
    sta $d010
    lda #$ff
    sta $d01d
    sta $d015
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

positions:
    .for (var i = 0; i < 8; i++) .byte <(i == 0 ? 480 : i*48-24), SPRY

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=249 cycle=3 hits>=100
    lda #$13                    // line 249: 24 rows, opens the bottom border
    sta $d011
    ldx #DELAY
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
    lda #$1b
    sta $d011
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
finished:                       //! pal: line=275 hits>=100
                                //! image: pal=5c32873d13957157
                                //! picture: images/open-borders-sides.png
    pla
    tax
    pla
    rti
```

## constraints
- The side border loop must take exactly one raster line. Eight sprites use 17 of the 63 cycles, so the loop above has 46. Another number of sprites needs another loop.
- The first `DEC $D016` must also start at the right cycle. With `DELAY` 57 or 59 the side borders are not open on all lines.
- Beside text, at most four sprites can be used: [../sprites/open-sides-over-text.md](../sprites/open-sides-over-text.md).
- There are no bad lines below line 247, so the bottom border is the easiest place. In the text area, bad lines must be moved away first; see [fld.md](fld.md).
- The timing is for PAL.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the examples. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The pictures were checked pixel by pixel before they were locked: background and sprites in the open areas, and sprites in both side borders on lines 254–274.
- The tables come from runs of changed copies. The test does not repeat them.
- The tests were seen to fail on copies with `OPEN` = 251 and `DELAY` = 59.

## links
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- sprites at different heights in the side border: [dysp.md](dysp.md)
- a large object from many sprites: [../sprites/big-objects.md](../sprites/big-objects.md)
- sprite setup: [../sprites/display.md](../sprites/display.md)
- screen geometry: [../concepts/screen-geometry.md](../concepts/screen-geometry.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples on this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 6](http://www.ffd2.com/fridge/chacking/c=hacking6.txt), "Opening the borders"
- Christian Bauer: [The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
