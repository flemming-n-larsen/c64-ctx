---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "3D objects that turn around three axes and move: a matrix in 1,300 cycles, 320 per corner."
keywords: [3D, rotation matrix, three axes, perspective, several objects, wireframe]
---

# Turn around three axes and move in 3D
How to turn objects around all three axes and let them move towards you and away. The example shows a cube and a diamond that go around each other.

## facts
- Three turns after each other can be written as one matrix: nine numbers, calculated once for each object and picture. Each corner then needs nine multiplications, however it is turned.
- The nine numbers need no multiplication at all. A product of sines is a sum of sines: cos b · cos c = (cos(b − c) + cos(b + c)) / 2. The program adds and subtracts values from tables of 16 bits, so each number is right to half a step.
- The numbers go into the addresses of the instructions that read the table `quarter`, as in [3d-math.md](3d-math.md). One multiplication is then 10 cycles.
- A third axis costs little. A corner takes about 320 cycles here, also with movement. With two axes and no movement it is about 250.
- To move an object, add its distance to z before you look up the size. Its place sideways and up is multiplied by the same size and added. The object then gets smaller and comes nearer to the middle when it moves away.
- Both objects are one list of corners, sides and edges. Only the turn is done for each object separately.

![A light green diamond and a cube, drawn with lines; hidden lines are left out](../images/cube-diamond.png)

The same, larger:

![The diamond and the cube three times as large](../images/cube-diamond-zoom.png)

## lookup
| part | cycles |
|---|---:|
| `matrix`, for one object | 1295–1328 |
| `objects`: two matrices, 14 corners turned, moved and placed on the screen | 7218–7381 |
| a whole picture: empty it, `objects`, hidden sides, lines | 32779–40080 |

The cycles are without bad lines and interrupts. Two frames on PAL have 39312 cycles, so most pictures take two frames and a few take three.

With c for cosine and s for sine, and the angles a, b and c around x, y and z, the matrix is:

| | x | y | z |
|---|---|---|---|
| new x | cb·cc | −cb·sc | sb |
| new y | ca·sc + sa·sb·cc | ca·cc − sa·sb·sc | −sa·cb |
| new z | sa·sc − ca·sb·cc | sa·cc + ca·sb·sc | ca·cb |

The object turns around z first, then around y, and last around x.

## examples
Each entry in the program is a list of angle, sine or cosine, sign, and 1, 1/2 or 1/4. This is the first column of the second row: ca·sc + sa·sb·cc.

```text
List().add(AC,SIN,1,2,  A_C,SIN,-1,2,  A_B_C,COS,1,4,  A_BC,COS,1,4,  AB_C,COS,-1,4,  ABC,COS,-1,4)
```

The whole program: [../examples/algorithms/3d-matrix.asm](../examples/algorithms/3d-matrix.asm)

The corner, with the nine products:

```kickass excerpt
first:
    .for (var r = 0; r < 3; r++) {
        sec                     // matrix[r][0] * x + matrix[r][1] * y
    p0: lda quarter,x
    m0: sbc quarter,x
        clc
    p1: adc quarter,y
        sec
    m1: sbc quarter,y
        sta t0 + r
    }
    ldx back
second:
    .for (var r = 0; r < 3; r++) {
        lda t0 + r              // + matrix[r][2] * z
        clc
    p2: adc quarter,x
        sec
    m2: sbc quarter,x
        .if (r < 2) sta t0 + r
    }
    clc
    adc posz                    // the distance decides the size
    tax
    lda size,x
```

## constraints
- The distance of a corner from the middle of its object, plus the movement of the object, MUST be at most 64 in each direction. Here the corners are at most 31 away, and the objects move up to 32.
- A corner is at most 3 dots from its exact place, and 95 % of the coordinates are at most 1 dot off. The error comes from rounding each product to a whole number.
- The size table stops at ±64. An object that comes nearer needs a larger table and 16-bit sums.
- Hidden sides are found for each object alone. Where one object covers the other, both are drawn. To hide the one behind, its sides MUST be filled in the right order.
- `quarter` MUST start on a page.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 256 places were run with three different angles. All 14 corners were compared with their exact place, calculated by Kick Assembler with real numbers, and all 14 sides are visible or hidden as they should be. Sides seen nearly from the edge were not compared.
- The share of 95 % comes from a model of the routine in Python, over the same 256 places.
- `image:` locks one picture.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result and cycle number is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong sign in the matrix fails the test, as it should.

## links
- two axes, hidden sides and the table `quarter`: [3d-math.md](3d-math.md)
- filled sides: [../effects/filled-3d.md](../effects/filled-3d.md)
- many dots in depth: [../effects/3d-dots.md](../effects/3d-dots.md)
- the lines: [line.md](line.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [3D rotation](https://codebase64.net/doku.php?id=base:3d_rotation), by Oswald and Bitbreaker — CC BY-NC-SA 4.0. The code is this repository's own.
