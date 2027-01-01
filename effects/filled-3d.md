---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A turning cube with filled sides, 16 pictures per second: draw the edges, then fill with EOR."
keywords: [filled 3D, filled vectors, EOR fill, EOR filler, solid cube, polygon, multicolor]
---

## facts
- The sides are never drawn one by one. Only the edges are drawn, and then one pass from top to bottom fills everything.
- **The fill:** each byte is EORed with the byte above it. A dot of color at the top of a side is then copied down, until the next dot changes it.
- **The dot at an edge** is the color on one side EOR the color on the other side. Going down over the edge changes the first color to the second. Outside the cube, and for hidden sides, the color is 0.
- An edge needs exactly one dot in each column of dots, also when it is steep. An edge that is straight up needs none.
- Edges run from the left end up to, but not including, the right end. Then every column has an even number of dots at each side, and the color always ends again.
- Two sides share each edge, and each edge is drawn once. Edges between two hidden sides are skipped.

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
The program is complete.

```kickass
BasicUpstart2(start)
//! run: cycles=19000000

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

* = $0810
// ---- turn the corners and find the visible sides, from ../algorithms/3d-math.md ----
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

.const DOT = 20                 // bytes of code for one dot
// ---- the outline: one dot for each edge in each column of dots ----
edges: {
    ldx #SIDES-1
side:
    ldy side_color,x
    lda visible,x               // 1 to 127: visible
    beq hidden
    bpl !+
hidden:
    ldy #0
!:  tya
    sta shade,x
    dex
    bpl side
    lda #EDGES-1
    sta number
edge:
    ldx number
    ldy edge_side1,x            // what changes at this edge: one side EOR the other side
    lda shade,y
    ldy edge_side2,x
    eor shade,y
    bne !+
skip:
    dec number
    bpl edge
    rts
!:  tay
    .for (var k = 0; k < 4; k++) {
        lda masks + k*4,y
        sta dots + k*DOT + 3
    }
    ldy edge_a,x
    lda screen_x,y
    lsr                         // a dot in multicolor is two pixels wide
    sta x1
    lda screen_y,y
    sta y1
    ldy edge_b,x
    lda screen_y,y
    sta y2
    lda screen_x,y
    lsr
    sta x2
    cmp x1
    beq skip                    // straight up: no dot
    bcs !+
    ldx x1                      // from left to right
    sta x1
    stx x2
    lda y1
    ldx y2
    sta y2
    stx y1
!:  lda x2
    sec
    sbc x1
    sta dx
    ldx #0
    stx slope
    lda y2
    sec
    sbc y1
    bcs !+
    eor #$ff
    adc #1
    dex
!:  sta slope+1
    lda #0                      // slope = 256 * height / dx
    ldy #16
divide:
    asl slope
    rol slope+1
    rol
    cmp dx
    bcc !+
    sbc dx
    inc slope
!:  dey
    bne divide
    txa                         // upwards: change the sign
    beq !+
    lda #0
    sec
    sbc slope
    sta slope
    lda #0
    sbc slope+1
    sta slope+1
!:  lda x1                      // the address of the column: 128 bytes each
    lsr
    lsr
    lsr
    ora buffer
    sta ptr+1
    lda #0
    ror
    sta ptr
    lda x1
    and #3
    tax
    lda entry,x
    sta go
    ldx dx
    ldy y1
    lda #128
    sta part
    jsr go: dots
    jmp skip
}
.align $100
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
masks: .for (var k = 0; k < 4; k++) .fill 4, i << (6 - 2*k)

// ---- fill: from the top of each column, every byte is EORed with the one above ----
.macro Fill(at) {
    .for (var c = 0; c < 16; c++) {
        ldx #0
        txa
    half:
        .for (var j = 0; j < 8; j++) {
            eor at + c*128 + j,x
            sta at + c*128 + j,x
        }
        ldy plus8,x            // does not change A
        .for (var j = 0; j < 8; j++) {
            eor at + c*128 + j,y
            sta at + c*128 + j,y
        }
        ldx plus8,y
        bpl half
    }
}
.macro Clear(at) {
    ldx #127
    lda #0
!:  .for (var c = 0; c < 16; c++) sta at + c*128,x
    dex
    bpl !-
}

// One picture in the buffer that is not shown
picture: {
    lda buffer
    cmp #>buffer1
    beq !+
    jmp second
!:
    Clear(buffer1)
    jsr rotate
    jsr sides
    jsr edges
    Fill(buffer1)
    rts
second:
    Clear(buffer2)
    jsr rotate
    jsr sides
    jsr edges
    Fill(buffer2)
    rts
}

show: {                         // change buffers below the picture
    lda #232
!:  cmp $d012
    bne !-
    lda buffer
    lsr
    lsr
    ora #$10                    // screen $0400, characters $3000 or $3800
    sta $d018
    lda buffer
    eor #>(buffer1 ^ buffer2)
    sta buffer
    rts
}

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
side_color: .byte 1, 1, 2, 2, 3, 3      // opposite sides are never visible together
shade:    .fill SIDES, 0
screen_x: .fill CORNERS, 0
screen_y: .fill CORNERS, 0
visible:  .fill SIDES, 0

* = $4000
plus8:  .fill 256, i + 8
.function Signed(i) .return (i & $ff) < 128 ? (i & $ff) : (i & $ff) - 256
quarter: .fill 512, round(Signed(i) * Signed(i) / 256)
size:    .fill 256, round(64 * (FAR - 64) / (FAR + max(-64, min(64, Signed(i)))))
sine:    .fill 320, round(64 * sin(i * 2 * PI / 256))


start:
    sei
    lda #BLACK
    sta $d020
    sta $d021
    lda #LIGHT_BLUE
    sta $d022
    lda #BLUE
    sta $d023
    lda #$18                    // multicolor
    sta $d016
    jsr window
    lda #>buffer1
    sta buffer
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
shot:                           //! image: pal=c2aedb9dc2906472
                                //! picture: images/filled-cube.png
                                //! zoom: images/filled-cube-zoom.png from=images/filled-cube.png area=144,90,96,96 scale=4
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
        lda #CYAN + 8           // +8: this character is multicolor
        sta $d800+(y+4)*40+12,x
    }
    dex
    bmi !+
    jmp !-
!:  rts
columns: .fill 16, i * 16
}

// ---- test: 256 pictures. All colors must end inside the picture, and the time is measured ----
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
    Timed(picture)
    .for (var c = 0; c < 16; c++) {
        lda buffer1 + c*128 + 127
        Equal()
        lda buffer1 + c*128
        Equal()
    }
    inc step
    beq !+
    jmp all
!:  Cycles(38210, 44989)
    rts
}
#import "measure.asm"
```

## constraints
- The fill works for one object without holes that is seen from outside, such as a cube. Two objects over each other mix their colors, because both are EORed. Draw them in two buffers, or with sprites for one of them.
- Three colors are enough for a cube, because opposite sides are never visible together. Other objects need a color plan where neighbours are different. Two neighbours with the same color have no edge between them.
- A missing or double dot gives a stripe down to the bottom of the picture. The test looks for that.
- The time for clear and fill does not depend on the object. A smaller window is the best way to more pictures per second.
- The picture MUST be built in a hidden buffer. Before the fill it is only dots.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- In 256 pictures, the first and the last line are empty in all 16 columns. The time was measured for each picture.
- Six pictures were compared with exact sides: 0 wrong dots, when dots nearer than 1.5 dots to an edge are left out. The test does not repeat this.
- `scripts/test-vice.ps1` runs the program. It compares the hash of one picture, and the lowest and highest number of cycles. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that also draws edges with no width.

## links
- how the corners turn, and the same cube in lines: [../algorithms/3d-math.md](../algorithms/3d-math.md)
- dots in depth: [3d-dots.md](3d-dots.md)
- lines: [../algorithms/line.md](../algorithms/line.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
