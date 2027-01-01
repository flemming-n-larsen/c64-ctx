---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "72 stars at any place from 8 sprites: one pixel each, used again in 9 bands of the screen."
keywords: [sprite stars, starfield, sprite multiplexer, parallax, stars over picture]
---

## facts
- Each sprite has one pixel. When the beam has passed it, the sprite gets a new place further down. With 9 bands of 22 lines, 8 sprites make 72 stars.
- All 8 sprites move down together. There are 15 shapes with the pixel in different lines, so the stars do not stand in rows.
- Every star has its own place, speed and color. Near stars are bright and move 4 pixels per frame, far stars are dark and move 1.
- The stars lie over any picture or text, and need no memory in the screen. With `$D01B` they go behind it.

## lookup
| event | raster line (PAL) |
|---|---:|
| one band is set | 69–74, and every 22 lines after that |
| below the picture: stars move | 249 |
| finished, with the first band set | 280–282 |

| table | bytes |
|---|---:|
| X, shape, color and speed of 72 stars | 288 |
| bit 8 of X, Y and next line for 9 bands | 27 |
| 15 shapes | 960 |

## pictures
| one moment | 10 frames later |
|---|---|
| ![White and gray dots on black](../images/sprite-stars-1.png) | ![The dots in new places, the bright ones moved most](../images/sprite-stars-2.png) |

## examples
The program is complete.

```kickass
// 72 stars with 8 sprites: each sprite has one pixel, and is used again in 9 bands of the screen.
BasicUpstart2(start)
//! run: cycles=8000000

.const BANDS = 9
.const STEP  = 22                       // lines from one band to the next
.const TOP   = 50                       // Y of the sprites in the first band
.const band  = $fb
.const SHAPES = $2000                   // 15 shapes, with the pixel in line 3 to 17

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx $d01c
    stx $d017
    stx $d01d
!:  lda #' '
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    lda #$ff
    sta $d015
    jsr move
    jsr first
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

first:                                  // band 0 is set up below the screen
    ldx #0
    stx band
    jmp set
irq:
    asl $d019
    ldx band
    inx
    cpx #BANDS
    beq below
    stx band
set_band:                               //! pal: line=69-223 hits>=1000
    jsr set
band_set:                               //! pal: line=74-229 hits>=1000
                                        //! picture: images/sprite-stars-1.png cycles=8000000
                                        //! picture: images/sprite-stars-2.png cycles=8200000
    jmp $ea81
below:                                  //! pal: line=249 hits>=100
    jsr move
    jsr first
moved:                                  //! pal: line=280-282 hits>=100
    jmp $ea81

set: {                                  // the 8 sprites of band X
    lda ys,x
    .for (var s = 0; s < 8; s++) sta $d001 + s*2
    lda high,x
    sta $d010
    .for (var s = 0; s < 8; s++) {
        lda low + s*BANDS,x
        sta $d000 + s*2
        lda shape + s*BANDS,x
        sta $07f8 + s
        lda color + s*BANDS,x
        sta $d027 + s
    }
    lda next,x
    sta $d012
    rts
}

move: {                                 // all stars to the left, each with its own speed
    .for (var s = 0; s < 8; s++) {
        ldx #BANDS - 1
star:   lda low + s*BANDS,x
        sec
        sbc speed + s*BANDS,x
        sta low + s*BANDS,x
        bcs same
        lda high,x                      // over 256, or out at the left
        eor #1 << s
        sta high,x
        and #1 << s
        beq same
        lda #<343                       // in again at the right
        sta low + s*BANDS,x
same:   dex
        bpl star
    }
    rts
}

.const r = List()
.var v = 4711
.for (var i = 0; i < 400; i++) { .eval v = mod(v * 69069 + 12345, 65536); .eval r.add(floor(v / 16)) }
.const x0 = List()
.for (var i = 0; i < 72; i++) .eval x0.add(mod(r.get(i), 344))
.function kind(i) .return mod(r.get(i + 200), 4)        // 0 = near and fast
ys:    .fill BANDS, TOP + i*STEP
next:  .fill BANDS, i < BANDS - 1 ? TOP + (i + 1)*STEP - 4 : 249
low:   .fill 72, <x0.get(i)
high:  .for (var b = 0; b < BANDS; b++) { .var h = 0; .for (var s = 0; s < 8; s++) .if (x0.get(s*BANDS + b) > 255) .eval h = h | (1 << s); .byte h }
speed: .fill 72, List().add(4, 2, 1, 1).get(kind(i))
color: .fill 72, List().add(1, 15, 12, 11).get(kind(i))
shape: .fill 72, SHAPES/64 + mod(r.get(i + 100), 15)

* = SHAPES
.for (var k = 0; k < 15; k++) { .fill 63, i == (k + 3)*3 ? $80 : 0; .byte 0 }
```

## constraints
- A band costs about 5 raster lines of CPU time: 9 bands take 45 lines of every frame. The sprites themselves take more cycles on every line of the screen.
- All 8 sprites are used. Other sprites must take the place of some stars.
- The pixel MUST be in line 3 to 17 of the shape. The lines around it are needed to set the next band.
- The interrupt at the edge of a band comes late when other interrupts are running, and then a star is cut or jumps.
- X goes from 0 to 343. Stars under 24 are behind the left border.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that reads the tables and places 72 pixels: 0 wrong pixels in 3 frames. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with everything one line lower.

## links
- dots that fly towards you: [3d-dots.md](3d-dots.md)
- stars in characters, without sprites: [starfield.md](starfield.md)
- sprites at any Y: [sprite-multiplexer.md](sprite-multiplexer.md)
- cycles that sprites take: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
