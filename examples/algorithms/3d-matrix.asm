// Explained in algorithms/3d-matrix.md: Turn around three axes and move through the room: nine numbers, then nine products.
BasicUpstart2(start)
//! run: cycles=30000000

.const ptr = $fb
.const mask = $fd
.const error = $fe
.const dx = $f7
.const dy = $f8
.const x1 = $f3
.const y1 = $f4
.const x2 = $f5
.const y2 = $f6
.const x = $e2
.const y = $e3
.const number = $e4
.const t0 = $e5                 // one corner after the turn
.const t1 = $e6
.const t2 = $e7
.const back = $e8
.const angles = $20             // three angles, 256 steps is a full circle, and the sums of them
.const posx = $30               // where the middle of the object is: -32 to 32
.const posy = $31
.const posz = $32
.const sum = $33                // 16 bits
.const last = $35               // the corners of the object: from number down to last
.const turn = $36               // what moves: three angles and the place on the orbit
.const orbit = $39
.const buffer1 = $3000          // two pictures of 16 x 16 characters
.const buffer2 = $3800
.const FAR = 192                // from the eye to the middle of the room
.const CUBE = 18                // half of a side
.const DIAMOND = 30             // from the middle to a corner
.const CORNERS = 8 + 6
.const SIDES = 6 + 8
.const EDGES = 12 + 12

// ---- the matrix: nine numbers from -64 to 64 ----
// A product of sines is a sum of sines: cos b * cos c = (cos(b-c) + cos(b+c)) / 2.
// So nothing is multiplied here. Each entry is a list of: angle, sine or cosine, sign, and 1, 1/2 or 1/4.
.const A = 0
.const B = 1
.const C = 2
.const A_B = 3                  // a - b
.const AB = 4                   // a + b
.const B_C = 5
.const BC = 6
.const A_C = 7
.const AC = 8
.const A_B_C = 9                // a - b - c
.const A_BC = 10                // a - b + c
.const AB_C = 11                // a + b - c
.const ABC = 12
.const SIN = 0
.const COS = 64
.const matrix_entries = List().add(
    List().add(B_C,COS,1,2,  BC,COS,1,2),
    List().add(B_C,SIN,1,2,  BC,SIN,-1,2),
    List().add(B,SIN,1,1),
    List().add(AC,SIN,1,2,  A_C,SIN,-1,2,  A_B_C,COS,1,4,  A_BC,COS,1,4,  AB_C,COS,-1,4,  ABC,COS,-1,4),
    List().add(A_C,COS,1,2,  AC,COS,1,2,  A_BC,SIN,-1,4,  A_B_C,SIN,1,4,  ABC,SIN,1,4,  AB_C,SIN,-1,4),
    List().add(AB,SIN,-1,2,  A_B,SIN,-1,2),
    List().add(A_C,COS,1,2,  AC,COS,-1,2,  ABC,SIN,-1,4,  AB_C,SIN,-1,4,  A_BC,SIN,1,4,  A_B_C,SIN,1,4),
    List().add(AC,SIN,1,2,  A_C,SIN,1,2,  AB_C,COS,1,4,  ABC,COS,-1,4,  A_B_C,COS,-1,4,  A_BC,COS,1,4),
    List().add(A_B,COS,1,2,  AB,COS,1,2))

* = $0810
matrix: {
    Both(A, B, A_B)
    Both(B, C, B_C)
    Both(A, C, A_C)
    Both(A_B, C, A_B_C)
    Both(AB, C, AB_C)
    .for (var r = 0; r < 3; r++) {
        Entry(r, 0)
        sta turn_corners.first[r].p0 + 1
        stx turn_corners.first[r].m0 + 1
        Entry(r, 1)
        sta turn_corners.first[r].p1 + 1
        stx turn_corners.first[r].m1 + 1
        Entry(r, 2)
        sta turn_corners.second[r].p2 + 1
        stx turn_corners.second[r].m2 + 1
    }
    rts
}
.macro Both(one, two, result) { // result = one - two, result + 1 = one + two
    lda angles + one
    sec
    sbc angles + two
    sta angles + result
    lda angles + one
    clc
    adc angles + two
    sta angles + result + 1
}
.macro Entry(row, column) {     // A = the number, X = -A
    .var terms = matrix_entries.get(row * 3 + column)
    lda #128                    // one half, so that the high byte is rounded
    sta sum
    lda #0
    .for (var i = 0; i < terms.size(); i += 4) {
        .var from = terms.get(i + 1) + (terms.get(i + 3) == 1 ? 0 : terms.get(i + 3) * 320)    // sine1, 2 or 4
        sta sum + 1
        ldy angles + terms.get(i)
        lda sum
        .if (terms.get(i + 2) > 0) {
            clc
            adc sine1 + from,y
            sta sum
            lda sum + 1
            adc sine1 + 320 + from,y
        } else {
            sec
            sbc sine1 + from,y
            sta sum
            lda sum + 1
            sbc sine1 + 320 + from,y
        }
    }
    jsr minus
}
minus:                          // X = -A
    pha
    eor #$ff
    tax
    inx
    pla
    rts

// ---- turn the corners from number down to last, move them, and make them flat ----
// quarter[n] = n * n / 256, so quarter[a+x] - quarter[a-x] = a * x / 64. The matrix is in the addresses.
turn_corners: {
corner:
    ldy number
    lda corner_z,y
    sta back
    ldx corner_x,y
    lda corner_y,y
    tay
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
    jsr minus
    sta fa + 1
    sta fb + 1
    sta fc + 1
    sta fd + 1
    stx ga + 1
    stx gb + 1
    stx gc + 1
    stx gd + 1
    ldx t0
    ldy posx
    sec                         // size * x + size * posx
fa: lda quarter,x
ga: sbc quarter,x
    clc
fb: adc quarter,y
    sec
gb: sbc quarter,y
    clc
    adc #64                     // the middle of the picture
    ldy number
    sta screen_x,y
    ldx t1
    ldy posy
    sec
fc: lda quarter,x
gc: sbc quarter,x
    clc
fd: adc quarter,y
    sec
gd: sbc quarter,y
    clc
    adc #64
    ldy number
    sta screen_y,y
    dec number
    bmi !+
    cpy last
    beq !+
    jmp corner
!:  rts
}
// Both objects: they go around each other, and each one turns in its own way
objects: {
    ldx orbit
    lda sine,x
    jsr halve
    sta posx
    lda sine + 64,x
    jsr halve
    sta posz
    txa
    asl
    tax
    lda sine,x
    jsr halve
    jsr halve
    sta posy
    lda turn
    sta angles + A
    lda turn + 1
    sta angles + B
    lda turn + 2
    sta angles + C
    jsr matrix
    lda #7
    sta number
    lda #0
    sta last
    jsr turn_corners
    .for (var i = 0; i < 3; i++) {  // the other one is on the other side
        lda #0
        sec
        sbc posx + i
        sta posx + i
    }
    lda turn + 1
    sta angles + A
    lda turn + 2
    sta angles + B
    lda turn
    sta angles + C
    jsr matrix
    lda #CORNERS - 1
    sta number
    lda #8
    sta last
    jmp turn_corners
halve:
    cmp #$80                    // the sign goes into bit 7
    ror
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
    jsr objects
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

// ---- the objects: a cube and a diamond, as one list ----
.const points = List()
.const faces = List()           // three corners, clockwise seen from outside
.const lines = List()           // from corner, to corner, and the two sides that meet there
.for (var i = 0; i < 8; i++) .eval points.add(List().add((i & 1) != 0 ? CUBE : -CUBE, (i & 2) != 0 ? CUBE : -CUBE, (i & 4) != 0 ? CUBE : -CUBE))
.for (var i = 0; i < 6; i++) {
    .var v = List().add(0, 0, 0)
    .eval v.set(floor(i / 2), (i & 1) != 0 ? DIAMOND : -DIAMOND)
    .eval points.add(v)
}
// cube: front, back, left, right, top, bottom
.eval faces.add(List().add(0,1,3), List().add(5,4,6), List().add(4,0,2), List().add(1,5,7), List().add(4,5,1), List().add(2,3,7))
.eval lines.add(List().add(0,1,0,4), List().add(1,3,0,3), List().add(3,2,0,5), List().add(2,0,0,2), List().add(4,5,1,4), List().add(5,7,1,3))
.eval lines.add(List().add(7,6,1,5), List().add(6,4,1,2), List().add(0,4,2,4), List().add(1,5,3,4), List().add(2,6,2,5), List().add(3,7,3,5))
// diamond: side 6 + n has the corner on the positive side of x, y, z where bit 0, 1, 2 of n is 1
.for (var n = 0; n < 8; n++) {
    .var px = 8 + (n & 1)
    .var py = 10 + ((n & 2) >> 1)
    .var pz = 12 + ((n & 4) >> 2)
    .var odd = mod((n & 1) + ((n & 2) >> 1) + ((n & 4) >> 2), 2) == 1
    .eval faces.add(odd ? List().add(py, px, pz) : List().add(px, py, pz))
}
.for (var i = 0; i < 2; i++) .for (var j = 0; j < 2; j++) {
    .eval lines.add(List().add(8 + i, 10 + j, 6 + i + 2*j, 6 + i + 2*j + 4))
    .eval lines.add(List().add(8 + i, 12 + j, 6 + i + 4*j, 6 + i + 4*j + 2))
    .eval lines.add(List().add(10 + i, 12 + j, 6 + 2*i + 4*j, 6 + 2*i + 4*j + 1))
}
corner_x: .fill CORNERS, points.get(i).get(0)
corner_y: .fill CORNERS, points.get(i).get(1)
corner_z: .fill CORNERS, points.get(i).get(2)
side_a: .fill SIDES, faces.get(i).get(0)
side_b: .fill SIDES, faces.get(i).get(1)
side_c: .fill SIDES, faces.get(i).get(2)
edge_a: .fill EDGES, lines.get(i).get(0)
edge_b: .fill EDGES, lines.get(i).get(1)
edge_side1: .fill EDGES, lines.get(i).get(2)
edge_side2: .fill EDGES, lines.get(i).get(3)
screen_x: .fill CORNERS, 0
screen_y: .fill CORNERS, 0
visible:  .fill SIDES, 0

* = $4000 "tables"
.function Signed(i) .return (i & $ff) < 128 ? (i & $ff) : (i & $ff) - 256
quarter: .fill 512, round(Signed(i) * Signed(i) / 256)
size:    .fill 256, round(64 * (FAR - 64) / (FAR + max(-64, min(64, Signed(i)))))
sine:    .fill 320, round(64 * sin(i * 2 * PI / 256))
.function Wave(i, part) .return round(64 * 256 / part * sin(i * 2 * PI / 256)) & $ffff
// 16 bits, for the matrix: first the low bytes, then the high bytes
sine1:   .fill 320, <Wave(i, 1)
         .fill 320, >Wave(i, 1)
sine2:   .fill 320, <Wave(i, 2)
         .fill 320, >Wave(i, 2)
sine4:   .fill 320, <Wave(i, 4)
         .fill 320, >Wave(i, 4)

start:
    sei
    lda #BLACK
    sta $d020
    sta $d021
    jsr window
    jsr test
    lda #0
    .for (var i = 0; i < 4; i++) sta turn + i
    lda #$1b
    sta $d011
frame:
    jsr picture
    jsr show
    jsr move
    lda turn
    cmp #96
    bne frame
    jsr test_line
    jsr test_line
shot:                           //! image: pal=7fda4213dbca1ca4
                                //! picture: images/cube-diamond.png
                                //! zoom: images/cube-diamond-zoom.png from=images/cube-diamond.png area=128,80,128,128 scale=3
    jsr test_line
passed:                         //! pal: line=100 hits>=1
    jmp frame

move:
    lda turn
    clc
    adc #2
    sta turn
    inc turn + 1
    lda turn + 2
    sec
    sbc #3
    sta turn + 2
    lda orbit
    clc
    adc #2
    sta orbit
    rts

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

// ---- test: 256 places. Every corner against its exact place ----
.const step = $02
.const OFF = 3                  // a corner may be this many dots from its exact place
test: {
    TestInit()
    lda #0
    sta step
all:
    jsr set
    Timed(matrix)
    jsr objects
    ldx step
    .for (var c = 0; c < CORNERS; c++) {
        lda screen_x + c
        sec
        sbc exact_x + c * 256,x
        clc
        adc #OFF
        cmp #2 * OFF + 1
        Less()
        lda screen_y + c
        sec
        sbc exact_y + c * 256,x
        clc
        adc #OFF
        cmp #2 * OFF + 1
        Less()
    }
    jsr sides
    ldx step
    .for (var i = 0; i < SIDES; i++) {
        lda exact_side + i * 256,x
        beq !+                  // too near the edge to say
        eor visible + i         // same sign: bit 7 is 0
        bpl !+
        jmp wrong
!:
    }
    inc step
    beq !+
    jmp all
wrong:
    Fail()
!:  Cycles(1295, 1328)
next:
    jsr set
    Timed(objects)
    inc step
    bne next
    Cycles(7218, 7381)
next2:
    jsr set
    Timed(picture)
    inc step
    bne next2
    Cycles(32779, 40080)
    rts
set:
    lda step
    sta turn
    sta orbit
    asl
    sta turn + 1
    clc
    adc step
    sta turn + 2
    rts
}
// The same with real numbers
.const exact = List()
.for (var s = 0; s < 256; s++) {
    .var t = s * 2 * PI / 256
    .var place = Vector(floor(round(64 * sin(t)) / 2), floor(floor(round(64 * sin(2 * t)) / 2) / 2), floor(round(64 * cos(t)) / 2))
    .for (var c = 0; c < CORNERS; c++) {
        .var aa = c < 8 ? t : 2 * t
        .var bb = c < 8 ? 2 * t : 3 * t
        .var cc = c < 8 ? 3 * t : t
        .var px = points.get(c).get(0)
        .var py = points.get(c).get(1)
        .var pz = points.get(c).get(2)
        .var vx = px * cos(cc) - py * sin(cc)           // around z
        .var vy = px * sin(cc) + py * cos(cc)
        .var wx = vx * cos(bb) + pz * sin(bb)           // around y
        .var wz = pz * cos(bb) - vx * sin(bb)
        .var ry = vy * cos(aa) - wz * sin(aa)           // around x
        .var rz = vy * sin(aa) + wz * cos(aa)
        .var sign = c < 8 ? 1 : -1
        .var f = (FAR - 64) / (FAR + rz + sign * place.getZ())
        .eval exact.add(64 + f * (wx + sign * place.getX()))
        .eval exact.add(64 + f * (ry + sign * place.getY()))
    }
}
.function Exact(c, s, down) .return exact.get((s * CORNERS + c) * 2 + down)
.function Side(n, s) {          // 1 visible, 255 not visible, 0 nearly seen from the edge
    .var p = faces.get(n)
    .var ax = Exact(p.get(0), s, 0)
    .var ay = Exact(p.get(0), s, 1)
    .var t = (Exact(p.get(1), s, 0) - ax) * (Exact(p.get(2), s, 1) - ay) - (Exact(p.get(1), s, 1) - ay) * (Exact(p.get(2), s, 0) - ax)
    .return t > 650 ? 1 : (t < -650 ? 255 : 0)
}
* = $5800 "exact"
exact_x: .for (var c = 0; c < CORNERS; c++) .fill 256, round(Exact(c, i, 0))
exact_y: .for (var c = 0; c < CORNERS; c++) .fill 256, round(Exact(c, i, 1))
exact_side: .for (var n = 0; n < SIDES; n++) .fill 256, Side(n, i)

#import "measure.asm"
