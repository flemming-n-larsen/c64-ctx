---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Two multicolor character sets in turn: 7 shades from 4 colors with 5 KB instead of 17."
keywords: [text interlace, multicolor text, flicker, mixed colors, charset, D018, D016]
---

## facts
- The VIC-II shows one character set in even frames and another in odd frames. The eye mixes the two colors of each dot.
- This is [interlace.md](interlace.md) for text mode. The screen and the colors stay the same, and only the shapes change.
- The second set is moved one hires pixel to the right with `$D016`. Edges can then lie on every pixel, although dots are two pixels wide.
- The work is two stores in each frame, below the picture.
- The program can put the characters anywhere, also more than once. So maps, large letters and scrolling work as in ordinary text mode.

## lookup
| shade | set A | set B |
|---:|---|---|
| 0 | background | background |
| 1 | `$D022` | background |
| 2 | `$D022` | `$D022` |
| 3 | `$D023` | `$D022` |
| 4 | `$D023` | `$D023` |
| 5 | color memory | `$D023` |
| 6 | color memory | color memory |

| memory | two character sets | two bitmaps |
|---|---:|---:|
| shapes | 4096 | 16,000 |
| screen | 1000 | 1000 |
| colors | 1000, in `$D800` | 1000, in `$D800` |

## pictures
| frame A | frame B | mean of both |
|---|---|---|
| ![A ring in three colors](../images/text-interlace-1.png) | ![The same ring with other borders between the colors](../images/text-interlace-2.png) | ![The ring with six shades](../images/text-interlace-eye.png) |

## examples
The program is complete.

```kickass
// Two multicolor character sets in turn, the second one pixel to the right: 7 shades from 4 colors.
BasicUpstart2(start)
//! run: cycles=9000000

.const SCREEN = $0400
.const setA   = $2000
.const setB   = $2800
.const LEFT   = 12              // the window of 16 x 16 characters
.const ROW    = 4

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #BLACK
    sta $d020
    sta $d021                   // pair 00
    lda #BLUE
    sta $d022                   // pair 01
    lda #LIGHT_BLUE
    sta $d023                   // pair 10
    ldx #0
!:  lda #0                      // character 0 is empty: it is a corner of the picture
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #CYAN + 8               // pair 11: color 0 to 7. +8 makes the character multicolor
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #15
!:  .for (var y = 0; y < 16; y++) {
        txa
        ora #y*16
        sta SCREEN + (ROW + y)*40 + LEFT,x
    }
    dex
    bpl !-
    lda #$18                    // multicolor, XSCROLL 0
    sta $d016
    lda #$18                    // screen $0400, characters $2000
    sta $d018
    lda #251                    // below the picture
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=251 hits>=200
                                //! image: pal=b3fcc2af25c9bbd0,aa6755c611a12bbc
                                //! picture: images/text-interlace-1.png frame=1
                                //! picture: images/text-interlace-2.png frame=2
                                //! blend: images/text-interlace-eye.png from=images/text-interlace-1.png,images/text-interlace-2.png
    asl $d019
    lda $d018
    eor #%00000010              // characters $2000 <-> $2800
    sta $d018
    lda $d016
    eor #%00000001              // XSCROLL 0 <-> 1
    sta $d016
    jmp $ea81

// A ring with light from the upper left. Shade 0 to 6 is the sum of the two pictures, 0 to 3 in each
.function Shade(x, y) {
    .var dx = x - 64
    .var dy = y - 64
    .var d = sqrt(dx*dx + dy*dy)
    .var h = (d - 40) / 20
    .if (h <= -1 || h >= 1) .return 0
    .var up = sqrt(1 - h*h)
    .var light = 0.6*up - (0.5*dx + 0.6*dy)/d*h
    .return max(1, min(6, 1 + floor(light*6)))
}
.for (var f = 0; f < 2; f++) {
    * = f == 0 ? setA : setB
    .for (var i = 0; i < 256; i++) .for (var l = 0; l < 8; l++) {
        .var v = 0
        .for (var p = 0; p < 4; p++) {
            .var s = Shade(mod(i, 16)*8 + p*2 + f, floor(i/16)*8 + l)
            .eval v = v*4 + (f == 0 ? ceil(s/2) : floor(s/2))
        }
        .byte v
    }
}
```

## constraints
- The color of pair `11` comes from color memory and can only be 0 to 7. Gray and the other light colors must be in `$D021`, `$D022` or `$D023`.
- Three of the four colors are the same on the whole screen. They can change between rows with an interrupt.
- It flickers 25 times per second. Mix only neighbours in brightness. See [../colors/luma-clusters.md](../colors/luma-clusters.md).
- There are 256 characters in each set. A picture without repeats is at most 128 × 128 pixels; for more, use the next pair of sets further down the screen.
- Both sets MUST be in the same VIC bank, or `$DD00` must change too.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The hashes of both pictures are part of the test.
- `scripts/test-vice.ps1` runs the program. It compares the hashes of both pictures. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that moves the second picture 3 pixels.

## links
- two bitmaps in turn: [interlace.md](interlace.md)
- hires colors mixed: [hires-color-mixing.md](hires-color-mixing.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
