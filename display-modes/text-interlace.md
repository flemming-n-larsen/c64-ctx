---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Two multicolor character sets in turn: 7 shades from 4 colors with 5 KB instead of 17."
keywords: [text interlace, multicolor text, flicker, mixed colors, charset, D018, D016]
---

# Seven shades in text mode: two character sets in turn
Switch between two multicolor character sets in every frame, and the eye mixes their colors: 4 colors become 7 shades. It needs much less memory than two bitmaps. This page shows the two writes it takes, where each shade comes from, and which colors you can use.

## facts
- The VIC-II shows one character set in even frames and another in odd frames. The eye mixes the two colors of each dot.
- This is the method of [interlace.md](interlace.md), used in text mode. The screen and the colors stay the same, and only the shapes change.
- `$D016` moves the second set one hires pixel to the right. Edges can then lie on every pixel, although dots are two pixels wide.
- The work is two stores in each frame, done below the picture.
- The program can put the characters anywhere, and use them more than once. So maps, large letters and scrolling work as in ordinary text mode.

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
The whole program: [../examples/display-modes/text-interlace.asm](../examples/display-modes/text-interlace.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
.const setA   = $2000
.const setB   = $2800
.const LEFT   = 12              // the window of 16 x 16 characters
.const ROW    = 4
// ...
irq:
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
- Three of the four colors are the same on the whole screen. An interrupt can change them between rows.
- The picture flickers 25 times per second. Mix only colors that are neighbors in brightness. See [../colors/luma-clusters.md](../colors/luma-clusters.md).
- There are 256 characters in each set. A picture without repeats is at most 128 × 128 pixels. For more, use the next pair of sets further down the screen.
- Both sets MUST be in the same VIC bank, or `$DD00` must change too.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The hashes of both pictures are part of the test.
- `scripts/test-vice.ps1` runs the program. It compares the hashes of both pictures. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that moves the second picture 3 pixels fails the test, as it should.

## links
- two bitmaps in turn: [interlace.md](interlace.md)
- hires colors mixed: [hires-color-mixing.md](hires-color-mixing.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
