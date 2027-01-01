---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "A turning cube: 8 corners in 2050 cycles, perspective and hidden sides."
keywords: [3D, rotation, perspective, hidden sides, cube, wireframe]
---

## facts
- One small trick makes it fast: a × x / 64 = `quarter[a+x] - quarter[a-x]`, where `quarter[n]` = n² / 256. The numbers are so small that everything fits in bytes, also the result.
- The sine and cosine are the same for all corners. They are written once per picture into the addresses of the table reads. A multiplication is then `LDA`, `SEC`, `SBC`: 10 to 12 cycles.
- Turning around the upright axis: x' = x·cos − z·sin, z' = x·sin + z·cos. Turning around the other axis is the same with y and z'.
- Perspective needs no division. A table gives the size for each distance, and the size is one more factor.
- A side is visible when its corners still go clockwise on the screen. That is two multiplications for each side. A line is drawn when at least one of its two sides is visible.

![A cube of light green lines, seen from above, with the hidden lines left out](../images/cube.png)

The same, larger:

![The cube four times as large](../images/cube-zoom.png)

## lookup
| part | cycles |
|---|---:|
| turn 8 corners and make them flat | 2007–2046 |
| empty the picture, turn, find the visible sides, draw the lines | 23488–31002 |

The numbers are without bad lines and interrupts. A frame on PAL has 19656 cycles, so this cube needs two frames for each picture: 25 pictures per second.

| table | bytes | content |
|---|---:|---|
| `quarter` | 512 | n² / 256 for n = −128 to 127, twice |
| `size` | 256 | 64 × 128 / (192 + z) |
| `sine` | 320 | sine × 64, a full circle and a quarter more for cosine |

## examples
The routines stand first, then the object and the test. The test runs before the cube is shown.

```kickass
BasicUpstart2(start)
//! run: cycles=16000000

.const ptr = $fb
.const mask = $fd
.const error = $fe
.const dx = $f7
.const dy = $f8
.const x1 = $f3
.const y1 = $f4
.const x2 = $f5
.const y2 = $f6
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

* = $0810
// ---- multiply: X times a number that is in the program ----
// quarter[n] = n * n / 256, so quarter[a+x] - quarter[a-x] = a * x / 64
// Turn all corners and make them flat: the result is in screen_x and screen_y
rotate: {
    ldy turn_y
    lda sine,y
    jsr both
    sta s1a+1
    sta s1b+1
    stx s1c+1
    stx s1d+1
    lda sine+64,y
    jsr both
    sta c1a+1
    sta c1b+1
    stx c1c+1
    stx c1d+1
    ldy turn_x
    lda sine,y
    jsr both
    sta s2a+1
    sta s2b+1
    stx s2c+1
    stx s2d+1
    lda sine+64,y
    jsr both
    sta c2a+1
    sta c2b+1
    stx c2c+1
    stx c2d+1
    lda #CORNERS-1
    sta number
corner:
    ldy number
    ldx corner_x,y
    lda corner_z,y
    tay
    sec                         // x = corner_x * cos - corner_z * sin
c1a: lda quarter,x
c1c: sbc quarter,x
    sec
s1a: sbc quarter,y
    clc
s1c: adc quarter,y
    sta x
    sec                         // Y = z = corner_x * sin + corner_z * cos
s1b: lda quarter,x
s1d: sbc quarter,x
    clc
c1b: adc quarter,y
    sec
c1d: sbc quarter,y
    ldy number
    ldx corner_y,y
    tay
    sec                         // y = corner_y * cos - z * sin
c2a: lda quarter,x
c2c: sbc quarter,x
    sec
s2a: sbc quarter,y
    clc
s2c: adc quarter,y
    sta y
    sec                         // X = z = corner_y * sin + z * cos
s2b: lda quarter,x
s2d: sbc quarter,x
    clc
c2b: adc quarter,y
    sec
c2d: sbc quarter,y
    tax
    lda size,x                  // farther away is smaller
    jsr both
    sta fa+1
    sta fb+1
    stx fc+1
    stx fd+1
    ldy number
    ldx x
    sec
fa: lda quarter,x
fc: sbc quarter,x
    clc
    adc #64                     // the middle of the picture
    sta screen_x,y
    ldx y
    sec
fb: lda quarter,x
fd: sbc quarter,x
    clc
    adc #64
    sta screen_y,y
    dec number
    bmi !+
    jmp corner
!:  rts
both:                           // X = -A
    pha
    eor #$ff
    tax
    inx
    pla
    rts
}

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
half_x:
    sec
    sbc x1
    jmp half
half_y:
    sec
    sbc y1
half:                           // the sign is the opposite of carry
    ror
    eor #$80
    rts
}

// Lines between the corners. A line with no visible side is not drawn.
edges: {
    lda #EDGES-1
    sta number
edge:
    ldx number
    ldy edge_side1,x
    lda visible,y
    beq !+
    bpl draw
!:  ldy edge_side2,x
    lda visible,y
    beq skip
    bmi skip
draw:
    ldy edge_a,x
    lda screen_x,y
    sta x1
    lda screen_y,y
    sta y1
    ldy edge_b,x
    lda screen_x,y
    sta x2
    lda screen_y,y
    sta y2
    jsr line
skip:
    dec number
    bpl edge
    rts
}

// One picture in the buffer that is not shown
picture: {
    lda line.buffer
    cmp #>buffer1
    beq !+
    ldx #127
    lda #0
two:
    .for (var i = 0; i < 16; i++) sta buffer2+i*128,x
    dex
    bpl two
    jmp draw
!:  ldx #127
    lda #0
one:
    .for (var i = 0; i < 16; i++) sta buffer1+i*128,x
    dex
    bpl one
draw:
    jsr rotate
    jsr sides
    jmp edges
}

show: {                         // change buffers below the picture
    lda #232
!:  cmp $d012
    bne !-
    lda line.buffer
    lsr
    lsr
    ora #$10                    // screen $0400, characters $3000 or $3800
    sta $d018
    lda line.buffer
    eor #>(buffer1 ^ buffer2)
    sta line.buffer
    rts
}

// ---- the lines, from line.md ----
// A line from x1,y1 to x2,y2, both ends drawn. Changes x1, y1, x2, y2.
line: {
    lda x2
    cmp x1
    bcs !+                      // always from left to right
    ldx x1
    stx x2
    sta x1
    lda y2
    ldx y1
    stx y2
    sta y1
    lda x2
!:  sec
    sbc x1
    sta dx
    lda x1                      // column x1/8, 128 bytes each
    lsr
    lsr
    lsr
    lsr
    ora buffer: #>buffer1
    sta ptr+1
    lda #0
    ror
    sta ptr
    lda x1
    and #7
    tax
    lda bits,x
    sta mask
    ldx #INY
    lda y2
    sec
    sbc y1
    bcs !+
    eor #$ff
    adc #1
    ldx #DEY
!:  sta dy
    stx flat.step
    stx steep.step
    ldy y1
    cmp dx
    bcs steep
}
flat: {                         // one step to the right for each dot
    lda dx
    tax
    inx
    lsr
    sta error
dot:
    lda (ptr),y
    ora mask
    sta (ptr),y
    dex
    beq done
    lda error
    sec
    sbc dy
    bcs !+
    adc dx
step:
    iny                         // or DEY
!:  sta error
    lsr mask
    bcc dot
    ror mask                    // next column
    lda ptr
    eor #$80
    sta ptr
    bmi dot
    inc ptr+1
    bne dot
done:
    rts
}
steep: {                        // one step up or down for each dot
    tax
    inx
    lsr
    sta error
dot:
    lda (ptr),y
    ora mask
    sta (ptr),y
    dex
    beq done
step:
    iny                         // or DEY
    lda error
    sec
    sbc dx
    sta error
    bcs dot
    adc dy
    sta error
    lsr mask
    bcc dot
    ror mask
    lda ptr
    eor #$80
    sta ptr
    bmi dot
    inc ptr+1
    bne dot
done:
    rts
}
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1

// ---- the object: bit 0, 1, 2 of the corner number is right, down, back ----
corner_x: .fill CORNERS, (i & 1) != 0 ? SIZE : -SIZE
corner_y: .fill CORNERS, (i & 2) != 0 ? SIZE : -SIZE
corner_z: .fill CORNERS, (i & 4) != 0 ? SIZE : -SIZE
// three corners, clockwise seen from outside
                //  front, back, left, right, top, bottom
side_a:     .byte 0, 5, 4, 1, 4, 2
side_b:     .byte 1, 4, 0, 5, 5, 3
side_c:     .byte 3, 6, 2, 7, 1, 7
// from corner, to corner, and the two sides that meet there
edge_a:     .byte 0, 1, 3, 2, 4, 5, 7, 6, 0, 1, 2, 3
edge_b:     .byte 1, 3, 2, 0, 5, 7, 6, 4, 4, 5, 6, 7
edge_side1: .byte 0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 2, 3
edge_side2: .byte 4, 3, 5, 2, 4, 3, 5, 2, 4, 4, 5, 5
screen_x: .fill CORNERS, 0
screen_y: .fill CORNERS, 0
visible:  .fill SIDES, 0

.align $100
.function Signed(i) .return (i & $ff) < 128 ? (i & $ff) : (i & $ff) - 256
quarter: .fill 512, round(Signed(i) * Signed(i) / 256)
size:    .fill 256, round(64 * (FAR - 64) / (FAR + max(-64, min(64, Signed(i)))))
sine:    .fill 320, round(64 * sin(i * 2 * PI / 256))

start:
    sei
    lda #BLACK
    sta $d020
    sta $d021
    jsr window
    jsr test
    lda #0
    sta turn_y
    sta turn_x
    lda #$1b
    sta $d011
frame:
    jsr picture
    jsr show
    inc turn_y
    inc turn_y
    inc turn_x
    lda turn_x
    cmp #20
    bne frame
    jsr test_line
    jsr test_line
shot:                           //! image: pal=d7d72408b527c311
                                //! picture: images/cube.png
                                //! zoom: images/cube-zoom.png from=images/cube.png area=144,90,96,96 scale=4
    jsr test_line
passed:                         //! pal: line=100 hits>=1
    jmp frame

// 16 x 16 characters in the middle: character 0 to 15 is the first column
window: {
    ldx #0
!:  lda #BLACK                  // around the window: characters in the background color
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    ldx #15
!:  .for (var y = 0; y < 16; y++) {
        lda columns,x
        ora #y
        sta $0400+(y+4)*40+12,x
        lda #LIGHT_GREEN
        sta $d800+(y+4)*40+12,x
    }
    dex
    bmi !+
    jmp !-
!:  rts
columns: .fill 16, i * 16
}

// ---- test: 256 pictures. Every corner is at most 2 dots from the exact place ----
.const step = $02
test: {
    TestInit()
    lda #0
    sta step
all:
    lda step
    sta turn_x
    asl
    clc
    adc step
    sta turn_y
    Timed(rotate)
    ldx step
    .for (var c = 0; c < CORNERS; c++) {
        lda screen_x+c
        sec
        sbc exact_x+c*256,x
        clc
        adc #2
        cmp #5
        Less()
        lda screen_y+c
        sec
        sbc exact_y+c*256,x
        clc
        adc #2
        cmp #5
        Less()
    }
    jsr sides
    ldx step
    .for (var i = 0; i < SIDES; i++) {
        lda exact_side+i*256,x
        beq !+                  // too near the edge to say
        eor visible+i           // same sign: bit 7 is 0
        bmi wrong
!:
    }
    inc step
    beq !+
    jmp all
wrong:
    Fail()
!:  Cycles(2007, 2046)
all2:
    lda step
    sta turn_x
    asl
    clc
    adc step
    sta turn_y
    Timed(picture)
    inc step
    bne all2
    Cycles(23488, 31002)
    rts
}
.function Exact(corner, step, down) .return round(Place(corner, step, down))
.function Side(a, b, c, step) { // 1 visible, 255 not visible, 0 nearly seen from the edge
    .var ax = Place(a, step, false)
    .var ay = Place(a, step, true)
    .var turn = (Place(b, step, false) - ax) * (Place(c, step, true) - ay) - (Place(b, step, true) - ay) * (Place(c, step, false) - ax)
    .return turn > 350 ? 1 : (turn < -350 ? 255 : 0)
}
.function Place(corner, step, down) {
    .var a = 2 * PI * step * 3 / 256
    .var b = 2 * PI * step / 256
    .var px = (corner & 1) != 0 ? SIZE : -SIZE
    .var py = (corner & 2) != 0 ? SIZE : -SIZE
    .var pz = (corner & 4) != 0 ? SIZE : -SIZE
    .var x = px * cos(a) - pz * sin(a)
    .var z = px * sin(a) + pz * cos(a)
    .var y = py * cos(b) - z * sin(b)
    .eval z = py * sin(b) + z * cos(b)
    .return 64 + (down ? y : x) * (FAR - 64) / (FAR + z)
}
.const side_list = List().add(0,1,3, 5,4,6, 4,0,2, 1,5,7, 4,5,1, 2,3,7)
* = $4000
exact_x: .for (var c = 0; c < 8; c++) .fill 256, Exact(c, i, false)
exact_y: .for (var c = 0; c < 8; c++) .fill 256, Exact(c, i, true)
exact_side: .for (var n = 0; n < SIDES; n++) .fill 256, Side(side_list.get(n*3), side_list.get(n*3+1), side_list.get(n*3+2), i)

#import "measure.asm"
```

## constraints
- Every corner MUST be at most 64 from the middle of the object, or the sums do not fit in a byte.
- The result is at most 2 dots from the exact place. With corners at ±37 it was 3 dots in a few pictures.
- The way to find hidden sides works for objects without hollows, such as a cube. Others need their sides drawn from the back to the front.
- `quarter` MUST start on a page. A read past the page takes one cycle more.
- `show` waits for line 232, below the picture, so that a picture never changes while it is shown.
- The object can turn, but not move through the room.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 256 positions: every corner against the exact place, calculated by Kick Assembler.
- In the same positions, all six sides are visible or hidden as they should be, except when they are seen nearly from the edge; those are not compared.
- `image:` locks one picture.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong sign in the second turn.

## links
- the same cube with filled sides: [../effects/filled-3d.md](../effects/filled-3d.md)
- 144 dots in depth, 50 pictures per second: [../effects/3d-dots.md](../effects/3d-dots.md)
- the lines: [line.md](line.md)
- multiplication: [../math/multiply.md](../math/multiply.md)
- sine: [../math/trig.md](../math/trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [3D rotation](https://codebase64.net/doku.php?id=base:3d_rotation) — CC BY-NC-SA 4.0
- idea: codebase64.net, [Backface culling](https://codebase64.net/doku.php?id=base:backface_culling) — CC BY-NC-SA 4.0. The code is this repository's own.
