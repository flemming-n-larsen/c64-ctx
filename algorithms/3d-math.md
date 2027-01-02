---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "A turning cube: 8 corners in 2050 cycles, perspective and hidden sides."
keywords: [3D, rotation, perspective, hidden sides, cube, wireframe]
---

# Turn and show an object in 3D
How to turn a cube around two axes, show it in perspective and leave out the lines you cannot see. The example does this with 8 corners and draws 25 pictures per second on PAL.

## facts
- Multiplication is fast because of one trick: a × x / 64 = `quarter[a+x] - quarter[a-x]`, where `quarter[n]` = n² / 256. The numbers are small enough that everything fits in bytes, even the result.
- All corners use the same sine and cosine. Once per picture, the program writes them into the addresses of the instructions that read the table. A multiplication is then just `LDA`, `SEC`, `SBC`: 10 to 12 cycles.
- To turn around the upright axis: x' = x·cos − z·sin, z' = x·sin + z·cos. The other axis works the same way, with y and z'.
- Perspective makes distant things smaller, and it needs no division. A table gives the size for each distance, and you multiply by that size.
- A side is visible when its corners still go clockwise on the screen. Checking this takes two multiplications per side. A line is drawn when at least one of its two sides is visible.

![A cube of light green lines, seen from above, with the hidden lines left out](../images/cube.png)

The same, larger:

![The cube four times as large](../images/cube-zoom.png)

## lookup
| part | cycles |
|---|---:|
| turn 8 corners and find their places on the screen | 2007–2046 |
| empty the picture, turn, find the visible sides, draw the lines | 23488–31002 |

The cycles are without bad lines and interrupts. A frame on PAL has 19656 cycles, so this cube needs two frames for each picture: 25 pictures per second.

| table | bytes | content |
|---|---:|---|
| `quarter` | 512 | n² / 256 for n = −128 to 127, twice |
| `size` | 256 | 64 × 128 / (192 + z) |
| `sine` | 320 | sine × 64, a full circle and a quarter more for cosine |

## examples
The test runs before the cube is shown.

The whole program: [../examples/algorithms/3d-math.asm](../examples/algorithms/3d-math.asm)

The most important lines:

```kickass excerpt
// A side is visible when its corners a, b, c still turn right on the screen
sides: {
    ldx #SIDES-1
side:
    stx number
    ldy side_a,x
    lda screen_x,y
    sta x1
    lda screen_y,y
    sta y1
    ldy side_b,x
    lda screen_x,y              // (b.x - a.x) * (c.y - a.y)
    jsr half_x
    sta p1+1
    eor #$ff
    clc
    adc #1
    sta m1+1
    lda screen_y,y
    jsr half_y
    sta p2+1
    eor #$ff
    clc
    adc #1
    sta m2+1
    ldy side_c,x
    lda screen_x,y              //  - (b.y - a.y) * (c.x - a.x)
    jsr half_x
    sta x
    lda screen_y,y
    jsr half_y
    tax
    ldy x
    sec
p1: lda quarter,x
m1: sbc quarter,x
    sec
p2: sbc quarter,y
    clc
m2: adc quarter,y
    ldx number
    sta visible,x               // 1 to 127: visible
    dex
    bpl side
    rts
// ...
```

## constraints
- Every corner MUST be at most 64 from the middle of the object. Otherwise the sums do not fit in a byte.
- A corner is at most 2 dots from its exact place. With corners at ±37 it was 3 dots off in a few pictures.
- This way to find hidden sides works for objects without hollows, such as a cube. For other objects, draw the sides from the back to the front.
- `quarter` MUST start on a page. A read that crosses into the next page takes one cycle more.
- `show` waits for line 232, below the picture, so the picture never changes while it is being shown.
- The object can turn around two axes, but not move through the room. [3d-matrix.md](3d-matrix.md) does both, with three axes.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 256 positions were run. Every corner was compared with its exact place, calculated by Kick Assembler.
- In the same positions, all six sides are visible or hidden as they should be. Sides seen nearly from the edge were not compared.
- `image:` locks one picture.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong sign in the second turn fails the test, as it should.

## links
- the same cube with filled sides: [../effects/filled-3d.md](../effects/filled-3d.md)
- 144 dots in depth, 50 pictures per second: [../effects/3d-dots.md](../effects/3d-dots.md)
- the lines: [line.md](line.md)
- multiplication: [../math/multiply.md](../math/multiply.md)
- sine: [../math/trig.md](../math/trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [3D rotation](https://codebase64.net/doku.php?id=base:3d_rotation), by Oswald and Bitbreaker — CC BY-NC-SA 4.0
- idea: codebase64.net, [Backface culling](https://codebase64.net/doku.php?id=base:backface_culling), by Bitbreaker, with a part by JackAsser — CC BY-NC-SA 4.0. The code is this repository's own.
