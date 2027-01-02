---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A turning cube with filled sides, 16 pictures per second: draw the edges, then fill with EOR."
keywords: [filled 3D, filled vectors, EOR fill, EOR filler, solid cube, polygon, multicolor]
---

# A turning cube with filled sides
A solid cube turns on the screen at 16 pictures per second. The page explains how to draw only the edges and let one pass over the picture fill the sides with color.

## facts
- The program never draws the sides one by one. It draws only the edges, and then one pass from top to bottom fills everything.
- **The fill:** each byte is combined with the byte above it by EOR. This copies a colored dot at the top of a side downwards, until the next dot changes it.
- **The dot at an edge** is the color on one side of the edge EOR the color on the other side. When the fill goes down over the edge, the first color changes to the second. Outside the cube, and for hidden sides, the color is 0.
- An edge needs exactly one dot in each column of dots, even when it is steep. An edge that goes straight up needs none.
- An edge runs from its left end up to, but not including, its right end. Each side then has an even number of dots in every column, so its color always ends again.
- Two sides share each edge, but each edge is drawn only once. Edges between two hidden sides are skipped.

## lookup
| part, for 128 × 128 pixels | cycles |
|---|---:|
| clear | about 11,000 |
| turn 8 corners and find the visible sides | about 2,800 |
| 9 edges or less | the rest |
| one dot of an edge | 33 |
| fill: 2048 bytes | about 20,000 |
| **all** | 38,210–44,989 |

| seen in multicolor | |
|---|---|
| dots | 64 × 128, two pixels wide |
| colors | 3 and the background |
| pictures per second | 16.7: every 3rd frame |

## pictures
| one moment | 4 times larger |
|---|---|
| ![A cube with sides in cyan, light blue and blue](../images/filled-cube.png) | ![The same cube, larger](../images/filled-cube-zoom.png) |

## examples
The whole program: [../examples/effects/filled-3d.asm](../examples/effects/filled-3d.asm)

The most important lines:

```kickass excerpt
.const ptr = $fb
.const color = $fd
.const buffer = $fe             // high byte of the picture that is drawn now
.const dx = $f7
.const x1 = $f3
.const y1 = $f4
.const x2 = $f5
.const y2 = $f6
.const slope = $f8              // dots down for each dot to the right: 16 bits
.const part = $fa               // the part of y after the point
.const turn_y = $e0             // angles: 256 steps is a full circle
.const turn_x = $e1
.const x = $e2
.const y = $e3
.const number = $e4
.const buffer1 = $3000          // two pictures of 16 x 16 characters
.const buffer2 = $3800
.const SIZE = 36                // corners at +-36: 62 from the middle, at most 64
.const FAR = 192                // from the eye to the middle
.const CORNERS = 8
.const SIDES = 6
.const EDGES = 12
// ...
dots: {                         // 33 cycles for each dot, x1 to x2-1
    .for (var k = 0; k < 4; k++) {
        lda (ptr),y
        eor #0                  // the color, written by edges
        sta (ptr),y
        dex
        beq done
        lda part
        clc
        adc slope
        sta part
        tya
        adc slope+1
        tay
    }
    lda ptr                     // next column
    eor #$80
    sta ptr
    bmi dots
    inc ptr+1
    jmp dots
done:
    rts
}
entry: .fill 4, <(dots + i*DOT)
```

## constraints
- The fill works for one object without holes that is seen from outside, such as a cube.
- Two objects that overlap mix their colors, because both are combined by EOR. How to draw several: [filled-3d-objects.md](filled-3d-objects.md).
- Three colors are enough for a cube, because you never see opposite sides together. Other objects need colors chosen so that neighbours are different. Two neighbours with the same color have no edge between them.
- If a dot is missing or drawn twice, you get a stripe down to the bottom of the picture. The test looks for that.
- Clearing and filling take the same time whatever the object is. To get more pictures per second, the best way is a smaller window.
- The picture MUST be built in a hidden buffer, because before the fill it is only dots.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- In 256 pictures, the first and the last line are empty in all 16 columns. The time was measured for each picture.
- Six pictures were compared with exact sides, leaving out dots nearer than 1.5 dots to an edge: 0 wrong dots. The test does not repeat this.
- `scripts/test-vice.ps1` runs the program. It compares the hash of one picture, and the lowest and highest number of cycles. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that also draws edges with no width fails the test, as it should.

## links
- how the corners turn, and the same cube drawn as lines: [../algorithms/3d-math.md](../algorithms/3d-math.md)
- dots in depth: [3d-dots.md](3d-dots.md)
- how to draw a line: [../algorithms/line.md](../algorithms/line.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
