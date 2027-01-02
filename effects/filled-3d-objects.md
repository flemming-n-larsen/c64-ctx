---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Three solid cubes that hide each other, 12 pictures per second: sort by distance, fill by line."
keywords: [filled 3D, painter's algorithm, depth sorting, hidden objects, polygon fill, scanline fill, dithering]
---

# Several solid objects that hide each other
Three cubes with filled sides turn around each other, and the nearest one covers the others. The page explains in which order to draw them and how to fill a side line by line.

## facts
- The cubes are drawn one after the other, the one farthest away first. Each side is painted over what is already there. This is called the painter's algorithm.
- The fill with EOR in [filled-3d.md](filled-3d.md) can't do this, because it mixes the colors of objects that overlap. Here each side is filled on its own.
- **The order of the cubes:** compare how far away their middles are. That is always right for objects of the same size whose surrounding balls don't touch.
- All middles here are equally far from the point they turn around. The z of the middle alone then gives the order. The sum of z at two opposite corners is twice that number.
- **The order of the sides:** the visible sides of one cube never cover each other, so they need no order.
- **The ends of each line:** the corners go around the side clockwise. An edge that goes down the screen gives the right end of each line, and an edge that goes up gives the left end.
- Every edge is followed from its top end, also when it goes up. Two sides that share an edge then get exactly the same dots, without gaps.
- **More colors:** each side has two bytes of color, one for even lines and one for odd lines. Patterns of 3 colors and the background give each cube its own look.

## lookup
| step for one picture | how |
|---|---|
| clear the hidden buffer | 2048 bytes, about 11,000 cycles |
| turn 24 corners | all around the same point, with the same sine and cosine |
| find the visible sides | 18 sides, up to 9 of them are drawn |
| sort | 3 distances |
| ends of the lines | up to 36 edges, with the slopes from a table |
| fill | line by line |
| **all** | 40,000–77,000 cycles, measured |

| one line of a side | |
|---|---|
| first byte and last byte | 21 cycles each to mix pattern and old picture |
| each byte between them | 9 cycles |

| seen in multicolor | |
|---|---|
| dots | 64 × 128, two pixels wide |
| pictures per second | 12.5 or more: 4 frames at most |

## pictures
| one moment | 3 times larger |
|---|---|
| ![Three small cubes, one in front of another](../images/filled-cubes.png) | ![The same cubes, larger](../images/filled-cubes-zoom.png) |

## examples
The whole program: [../examples/effects/filled-3d-objects.asm](../examples/effects/filled-3d-objects.asm)

The most important lines:

```kickass excerpt
// A = pattern where the mask has 0, the old picture where it has 1
.macro Mix(mask) {              // 21 cycles
    lda (ptr),y
    eor pattern
    and mask,x
    eor pattern
    sta (ptr),y
}
// ...
whole:
    .for (var c = 1; c < 17; c++) {
        dex
        beq !last+
        sta at + mod(c, 16)*128,y
    }
!last:
```

## constraints
- The order by distance fails when one object is long and another is small, or when two objects go through each other. Then you must sort and split the sides.
- Small sides need an exact test for what is visible. The test multiplies distances between corners. Here one factor is doubled first. With halved distances, as in the program for one large cube, narrow sides were missing.
- On a side that is seen almost from its edge, the left end can come after the right end. The fill MUST skip such a line.
- An edge can be at most 33 lines high and 18 dots wide, because the table of slopes ends there. Larger cubes need a larger table.
- The corners of all cubes MUST stay within 64 of the middle. Otherwise the multiplication gives wrong numbers.
- The time depends on how much can be seen. A program with fixed speed must wait for the slowest picture.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- 20 pictures were compared with cubes calculated exactly on a PC, sorted by their real distance. Dots nearer than 2.2 pixels to an edge were left out. Of 147,775 dots, 0 were wrong. The test does not repeat this.
- The time was measured for 256 pictures, in units of 256 cycles. The first and the last line of the buffer stay empty in all of them.
- `scripts/test-vice.ps1` runs the program. It compares the hash of one picture and the shortest and longest time. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that draws the nearest cube first fails the test, as it should.

## links
- one large cube, 16 pictures per second: [filled-3d.md](filled-3d.md)
- how the corners turn: [../algorithms/3d-math.md](../algorithms/3d-math.md)
- other ways to sort: [../algorithms/sort.md](../algorithms/sort.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
