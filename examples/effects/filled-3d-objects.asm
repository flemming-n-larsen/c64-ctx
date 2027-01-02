// Explained in effects/filled-3d-objects.md: Three solid cubes that hide each other: sorted by distance, filled line by line.
BasicUpstart2(start)
//! run: cycles=40000000

.const ptr = $fb
.const x1 = $f3
.const y1 = $f4
.const buffer = $fe             // high byte of the picture that is drawn now
.const turn_y = $e0             // angles: 256 steps is a full circle
.const turn_x = $e1
.const x = $e2
.const y = $e3
.const number = $e4
.const pattern = $e5            // the color of this line, and what changes it for the next line
.const flip = $e6
.const top = $e7                // the lines of the side: top to end-1
.const end = $e8
.const part = $e9
.const count = $ea
.const row = $ec                // pointer to slopes
.const object = $ee
.const face = $ef
.const turn_number = $f0
.const buffer1 = $3000          // two pictures of 16 x 16 characters
.const buffer2 = $3800
.const OBJECTS = 3
.const LOWEST = 157              // the test: cycles for one picture, divided by 256
.const HIGHEST = 300
.const SIZE = 16                // corners at +-16 from the middle of a cube
.const ORBIT = 36               // from the middle of the picture to the middle of a cube
.const FAR = 192                // from the eye to the middle
.const CORNERS = 8 * OBJECTS
.const SIDES = 6 * OBJECTS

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
    ldy number
    sta depth,y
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

// A side is visible when its corners a, b, c still turn right on the screen. The sides are small,
// so the distances from a to b are doubled: without that, the narrowest sides would be lost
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
    lda screen_x,y              // 2 * (b.x - a.x) * (c.y - a.y)
    sec
    sbc x1
    asl
    sta p1+1
    eor #$ff
    clc
    adc #1
    sta m1+1
    lda screen_y,y
    sec
    sbc y1
    asl
    sta p2+1
    eor #$ff
    clc
    adc #1
    sta m2+1
    ldy side_c,x
    lda screen_x,y              //  - 2 * (b.y - a.y) * (c.x - a.x)
    sec
    sbc x1
    sta x
    lda screen_y,y
    sec
    sbc y1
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
}

// ---- the order: the cube farthest away first ----
// All middles are equally far from the point they turn around, so z alone gives the order
order: {
    ldx #OBJECTS-1
!:  ldy first_corner,x          // two opposite corners: their sum is twice the middle
    lda depth,y
    clc
    adc depth+7,y
    eor #$80                    // signed to unsigned
    sta distance,x
    dex
    bpl !-
    ldx #1                      // sort by moving each one up to its place
next:
    stx count
    lda sorted,x
    sta object
    tay
    lda distance,y
    sta part
back:
    ldy sorted-1,x
    lda distance,y
    cmp part
    bcs place                   // the one before is farther away
    tya
    sta sorted,x
    dex
    bne back
place:
    lda object
    sta sorted,x
    ldx count
    inx
    cpx #OBJECTS
    bne next
    rts
}

// ---- one side: find its left and right end on each line, then fill ----
outline: {                      // face = number of the side
    lda #255
    sta top
    lda #0
    sta end
    ldx face
    lda side_a,x                // around the side: a, b, c, d, a
    sta around
    sta around+4
    lda side_b,x
    sta around+1
    lda side_c,x
    sta around+2
    lda side_d,x
    sta around+3
    lda #3
    sta number
edge:
    ldx number
    ldy around,x
    lda around+1,x
    tax
    lda screen_y,y
    cmp top                     // the highest and the lowest corner
    bcs !+
    sta top
!:  cmp end
    bcc !+
    sta end
!:  cmp screen_y,x
    beq skip                    // level: it has no line of its own
    bcc down
    txa                         // the edge goes up: it is on the left side
    pha                         // walk from the top end in both cases
    tya
    tax
    pla
    tay
    lda #<left
    jmp walk
down:
    lda #<right
walk:
    sta to+1                    // Y = top end, X = bottom end
    lda screen_y,y
    sta y1
    sec
    sbc screen_y,x
    eor #$ff
    clc
    adc #1
    sta count                   // lines
    lda screen_x,y
    lsr                         // a dot in multicolor is two pixels wide
    sta x1
    lda screen_x,x
    lsr
    sec
    sbc x1
    clc
    adc #18                     // dots to the right, from -18 to 18
    ldx count
    clc
    adc rows_lo,x               // slope = 256 * dots / lines, from a table
    sta row
    lda rows_hi,x
    adc #0
    sta row+1
    ldy #0
    lda (row),y
    sta slope_lo+1
    inc row+1                   // the high bytes are 1280 bytes later
    inc row+1
    inc row+1
    inc row+1
    inc row+1
    lda (row),y
    sta slope_hi+1
    lda #128
    sta part
    ldy count
    lda y1
    clc
    adc to+1
    sta to+1
    ldx #0
    lda x1
one:
to: sta left,x
    inx
    sta x1
    lda part
    clc
slope_lo: adc #0
    sta part
    lda x1
slope_hi: adc #0
    dey
    bne one
skip:
    dec number
    bmi !+
    jmp edge
!:  rts
}

// A = pattern where the mask has 0, the old picture where it has 1
.macro Mix(mask) {              // 21 cycles
    lda (ptr),y
    eor pattern
    and mask,x
    eor pattern
    sta (ptr),y
}
.macro FillSide(at) {
    ldx face
    lda color1,x                // two colors, one for each second line
    eor color2,x
    sta flip
    lda top
    and #1
    beq !+
    lda flip
!:  eor color1,x
    sta pattern
    ldy top
line:
    cpy end
    bcc !+
    rts
!:  ldx right,y
    lda column,x
    ldx left,y
    sec
    sbc column,x
    beq same_byte
    bcs !+
    jmp next                    // a side seen almost from its edge: nothing on this line
same_byte:
    jmp same
!:
    sta count
    lda column_lo,x
    sta ptr
    lda column_hi,x
    ora #>at
    sta ptr+1
    Mix(keep_left)
    lda column,x                // all bytes between the ends
    tax
    lda entry,x
    sta go
    ldx count
    lda pattern
    jmp go: whole
.align $100
whole:
    .for (var c = 1; c < 17; c++) {
        dex
        beq !last+
        sta at + mod(c, 16)*128,y
    }
!last:
    ldx right,y
    lda column_lo,x
    sta ptr
    lda column_hi,x
    ora #>at
    sta ptr+1
    Mix(keep_right)
next:
    lda pattern
    eor flip
    sta pattern
    iny
    jmp line
same:
    lda column_lo,x
    sta ptr
    lda column_hi,x
    ora #>at
    sta ptr+1
    lda keep_left,x
    ldx right,y
    ora keep_right,x
    sta part
    lda (ptr),y
    eor pattern
    and part
    eor pattern
    sta (ptr),y
    jmp next
entry: .fill 16, <(whole + i*6)
}
.macro Clear(at) {
    ldx #127
    lda #0
!:  .for (var c = 0; c < 16; c++) sta at + c*128,x
    dex
    bpl !-
}
fill1: FillSide(buffer1)
fill2: FillSide(buffer2)

// One picture in the buffer that is not shown
picture: {
    lda #>fill1
    ldx #<fill1
    ldy buffer
    cpy #>buffer1
    beq !+
    lda #>fill2
    ldx #<fill2
!:  sta fill+1
    stx fill
    cpy #>buffer1
    bne !+
    Clear(buffer1)
    jmp cleared
!:  Clear(buffer2)
cleared:
    jsr rotate
    jsr sides
    jsr order
    lda #0
    sta turn_number
cube:
    ldx turn_number
    ldy sorted,x
    lda first_side,y
    sta face
    clc
    adc #6
    sta last_side
side:
    ldx face
    lda visible,x               // 1 to 127: visible
    beq hidden
    bmi hidden
    jsr outline
    jsr fill: fill1
hidden:
    inc face
    lda face
    cmp last_side: #0
    bne side
    inc turn_number
    lda turn_number
    cmp #OBJECTS
    bne cube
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

// ---- the objects: bit 0, 1, 2 of the corner number is right, down, back ----
// The middles lie on a circle around the middle of the picture
.function middle_x(n) .return round(ORBIT * cos(n * 2 * PI / OBJECTS))
.function middle_y(n) .return round(ORBIT * sin(n * 2 * PI / OBJECTS))
corner_x: .fill CORNERS, middle_x(floor(i / 8)) + ((i & 1) != 0 ? SIZE : -SIZE)
corner_y: .fill CORNERS, middle_y(floor(i / 8)) + ((i & 2) != 0 ? SIZE : -SIZE)
corner_z: .fill CORNERS, (i & 4) != 0 ? SIZE : -SIZE
// four corners of each side, clockwise seen from outside: front, back, left, right, top, bottom
.var a = List().add(0, 5, 4, 1, 4, 2)
.var b = List().add(1, 4, 0, 5, 5, 3)
.var c = List().add(3, 6, 2, 7, 1, 7)
.var d = List().add(2, 7, 6, 3, 0, 6)
side_a: .fill SIDES, a.get(mod(i, 6)) + 8 * floor(i / 6)
side_b: .fill SIDES, b.get(mod(i, 6)) + 8 * floor(i / 6)
side_c: .fill SIDES, c.get(mod(i, 6)) + 8 * floor(i / 6)
side_d: .fill SIDES, d.get(mod(i, 6)) + 8 * floor(i / 6)
// %01 is cyan, %10 light blue, %11 blue. Two colors in a pattern look like a color between them
.const one = $55
.const two = $aa
.const three = $ff
.var first = List().add(one, one, two, two, three, three,   $66, $66, $bb, $bb, $dd, $dd,  $44, $44, $88, $88, $cc, $cc)
.var second = List().add(one, one, two, two, three, three,  $99, $99, $ee, $ee, $77, $77,  $11, $11, $22, $22, $33, $33)
color1: .fill SIDES, first.get(i)
color2: .fill SIDES, second.get(i)
first_corner: .fill OBJECTS, i * 8
first_side:   .fill OBJECTS, i * 6
sorted:       .fill OBJECTS, i
distance: .fill OBJECTS, 0
around:   .fill 5, 0
screen_x: .fill CORNERS, 0
screen_y: .fill CORNERS, 0
depth:    .fill CORNERS, 0
visible:  .fill SIDES, 0

* = $4000
.function Signed(i) .return (i & $ff) < 128 ? (i & $ff) : (i & $ff) - 256
quarter: .fill 512, round(Signed(i) * Signed(i) / 256)
size:    .fill 256, round(64 * (FAR - 64) / (FAR + max(-64, min(64, Signed(i)))))
sine:    .fill 320, round(64 * sin(i * 2 * PI / 256))
.align $100
left:    .fill 128, 0           // first dot of the side on each line
right:   .fill 128, 0           // the dot after the last
column:    .fill 65, i >> 2     // from a dot, 0 to 63, to its byte
column_lo: .fill 65, (i & 4) << 5
column_hi: .fill 65, i >> 3
keep_left:  .fill 65, $ff ^ ($ff >> (2 * (i & 3)))
keep_right: .fill 65, $ff >> (2 * (i & 3))
// slopes: 37 columns for -18 to 18 dots, one row for each number of lines
.align $100
.const SLOPES = 34
slopes:
.for (var n = 0; n < SLOPES; n++) .fill 37, n == 0 ? 0 : <floor((i - 18) * 256 / n)
* = slopes + 1280
.for (var n = 0; n < SLOPES; n++) .fill 37, n == 0 ? 0 : >floor((i - 18) * 256 / n)
rows_lo: .fill SLOPES, <(slopes + i*37)
rows_hi: .fill SLOPES, >(slopes + i*37)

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
    lda #85
    sta turn_x
    asl
    sta turn_y
    lda #$1b
    sta $d011
frame:
    jsr picture
    jsr show
    inc turn_y
    inc turn_y
    inc turn_x
    lda turn_x
    cmp #106                    // a picture for the page
    bne frame
    jsr test_line
    jsr test_line
shot:                           //! image: pal=ebbfb4739f8b62f1
                                //! picture: images/filled-cubes.png
                                //! zoom: images/filled-cubes-zoom.png from=images/filled-cubes.png area=128,72,128,128 scale=3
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

// ---- test: 256 pictures. The first and the last line must be empty, and the time is measured ----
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
    lda #$ff                    // the time: two timers as one of 32 bits
    sta $dd04
    sta $dd05
    sta $dd06
    sta $dd07
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    jsr picture
    lda #0
    sta $dd0e
    sec
    lda #$ff
    sbc $dd05
    sta time
    lda #$ff
    sbc $dd06
    sta time+1                  // in units of 256 cycles
    jsr limits
    .for (var c = 0; c < 16; c++) {
        lda buffer1 + c*128 + 127
        Equal()
        lda buffer1 + c*128
        Equal()
    }
    inc step
    beq !+
    jmp all
!:  lda lowest
    cmp #<LOWEST
    Equal()
    lda lowest+1
    cmp #>LOWEST
    Equal()
    lda highest
    cmp #<HIGHEST
    Equal()
    lda highest+1
    cmp #>HIGHEST
    Equal()
    rts
limits:
    lda time
    cmp lowest
    lda time+1
    sbc lowest+1
    bcs !+
    lda time
    sta lowest
    lda time+1
    sta lowest+1
!:  lda highest
    cmp time
    lda highest+1
    sbc time+1
    bcs !+
    lda time
    sta highest
    lda time+1
    sta highest+1
!:  rts
}
time: .word 0
lowest: .word $ffff
highest: .word 0
#import "measure.asm"
