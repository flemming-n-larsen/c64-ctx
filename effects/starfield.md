---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Starfield with ROL: stars at four speeds move inside a few characters, with tested code."
keywords: [starfield, stars, ROL starfield, parallax, character animation]
---

## facts
- The stars move inside 16 characters. The screen does not change, so the cost is the same however many stars are seen.
- Each of the 8 pixel lines in the characters is a lane, 128 pixels long. `ROL` over the 16 bytes moves the whole lane one pixel to the left, and the pixel that leaves comes in again at the right.
- Lanes with different speeds (1–4 pixels per frame) give the feeling of depth.
- Every screen row starts at another place in the 16 characters, so the repeats are hard to see.

## lookup — cost
| event in the example | raster line (PAL) |
|---|---:|
| movement starts | 251 |
| movement is finished | 280 |

The eight lanes move 17 pixels together per frame. All of it happens in the bottom border.

## pictures
| one moment | later |
|---|---|
| ![White dots spread over a black screen](../images/starfield-1.png) | ![The dots in new places](../images/starfield-2.png) |

## examples
```kickass
// Starfield: eight star frames inside 16 characters, moved with ROL.
BasicUpstart2(start)
//! run: cycles=8000000

.const CHARS = $3000            // characters 0-15 are 128 pixels of sky, 8 lines high
.const frames = $c000            // frame counter

.var speed = List().add(1, 3, 2, 1, 4, 1, 2, 3)     // pixels per frame, one per line
.var first = List().add(20, 90, 55, 101, 7, 73, 120, 38)

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx frames
!:  lda codes,x                 // every row shows the same sky from another column
    sta $0400,x
    lda codes+$100,x
    sta $0500,x
    lda codes+$200,x
    sta $0600,x
    lda codes+$2e8,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    lda #$1c                    // screen $0400, characters $3000
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:
    asl $d019
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/starfield-1.png cycles=8000000
                                //! picture: images/starfield-2.png cycles=8500000
    .for (var y = 0; y < 8; y++) {
        ldx #speed.get(y)
!:      lda CHARS + y           // the left pixel comes in again at the right
        asl
        .for (var c = 15; c >= 0; c--) rol CHARS + c*8 + y
        dex
        bne !-
    }
    inc frames
done:                           //! pal: line=280 hits>=100
    jmp $ea81


codes:
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte (c + r*7 + (r*r)) & 15

* = CHARS
.for (var c = 0; c < 16; c++) .for (var y = 0; y < 8; y++)
    .byte floor(first.get(y)/8) == c ? $80 >> (first.get(y) & 7) : 0
```

## constraints
- The characters must change while they are not shown. The bottom border is a good place.
- Put more than one star in a lane by setting more bits in the 16 bytes.
- For stars at any place and speed, use sprites or draw pixels in a bitmap.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the lines where the movement starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the eight lanes: 0 wrong pixels of 64,000 after 75, 105 and 137 frames. The test does not repeat this, because the picture changes every frame.
- The test was seen to fail on a copy that starts one line later.

## links
- dots that fly towards you: [3d-dots.md](3d-dots.md)
- 72 stars from 8 sprites: [sprite-stars.md](sprite-stars.md)
- text scroller: [scrolltext.md](scrolltext.md)
- more than eight sprites: [sprite-multiplexer.md](sprite-multiplexer.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- technique: Richard Bayliss, [ROL Starfield using $D018](https://codebase64.net/doku.php?id=base:rol_starfield_using_d018) — CC BY-NC-SA 4.0
