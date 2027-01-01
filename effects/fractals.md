---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Mandelbrot and Julia sets on the whole screen in about 32 seconds each, only with squares."
keywords: [fractal, Mandelbrot, Julia set, table of squares, fixed point]
---

## facts
- For each pixel, a point z is moved again and again: z = z² + c. If it gets more than 2 away from 0, it is outside, and the number of steps gives the color. If it is still near after 24 steps, it belongs to the set.
- **Mandelbrot:** c is the pixel. **Julia:** c is the same for all pixels, and z starts at the pixel. The loop is the same.
- In numbers: new x = x² − y² + cx, new y = 2xy + cy.
- No multiplication is needed, because 2xy = (x + y)² − x² − y². All three are squares, and squares come from a table.
- Numbers are two bytes, where 1024 is 1.0, and always even. So a number is at the same time the distance from the middle of the table to its square.
- Half of each picture is free: Mandelbrot is the same above and below the middle, and a Julia set is the same when it is turned half round.

## lookup
| | cycles | seconds on PAL |
|---|---:|---:|
| Mandelbrot, 160 × 200 pixels | 31,630,000 | 32 |
| Julia, 160 × 200 pixels | 30,920,000 | 31 |
| table of squares, 16 KB, made when the program starts | under 1,000,000 | under 1 |

| to change | where |
|---|---|
| more detail at the edge, slower | `STEPS` |
| zoom | `STEP_X`, `STEP_Y`: MUST be even |
| the Julia set | `CX`, `CY`. 1024 is 1.0 |

## pictures
| Mandelbrot | Julia, c = −0.8 + 0.156i |
|---|---|
| ![The Mandelbrot set in black, with blue and white bands around it](../images/mandelbrot.png) | ![Black spirals, with blue and white bands around them](../images/julia.png) |

## examples
The program is complete. It draws for a minute.

```kickass
// Mandelbrot set, and then a Julia set with the same loop. Only squares are looked up; nothing is multiplied.
BasicUpstart2(start)
//! run: cycles=72000000

.const BITMAP  = $e000
.const SCREEN  = $c000
.const squares = $6000                  // 16 KB: the square of every number from -8 to 8
.const STEPS   = 24                     // so many steps without leaving: the point belongs to the set
// A number is two bytes: 1024 is 1.0. The lowest bit is always 0.
.const ONE = 1024
.const x = $f0
.const y = $f2
.const cx = $f4
.const cy = $f6
.const xx = $f8
.const yy = $fa
.const ptr = $fc
.const count = $fe
.const px = $e0                         // the point of this pixel
.const py = $e2
.const to = $e4
.const byte = $e6
.const row = $e7
.const column = $e8
.const pixels = $e9
.const julia = $ea
.const mirror = $eb

.const STEP_X = 24                      // 160 pixels: 3.75 wide
.const STEP_Y = 12                      // pixels are twice as wide as high. 200 lines: 2.34 high
.const LEFT_M = -STEP_X * 80 - 614      // the middle is -0.6, 0
.const LEFT_J = -STEP_X * 80 + STEP_X/2
.const TOP = -STEP_Y * 100 + STEP_Y/2     // so the line y = 0 lies between two lines of pixels
.const CX = -820                        // -0.8 and 0.156
.const CY = 160

* = $0810
start:
    sei
    lda #$35
    sta $01
    jsr make_squares
    lda #0
    sta $dd00                           // VIC bank 3
    sta $d020
    sta $d021
    tax
!:  lda #$6e                            // blue and light blue
    .for (var p = 0; p < 4; p++) sta SCREEN + p*$100,x
    lda #1
    .for (var p = 0; p < 4; p++) sta $d800 + p*$100,x
    inx
    bne !-
    lda #<BITMAP                        // an empty picture
    sta to
    lda #>BITMAP
    sta to+1
    ldx #32
    lda #0
    tay
!:  sta (to),y
    iny
    bne !-
    inc to+1
    dex
    bne !-
    lda #$08
    sta $d018
    lda #$18
    sta $d016
    lda #$3b
    sta $d011
    lda #0
    sta julia
    jsr draw                            // 32 seconds
    jsr show
mandelbrot:                             //! pal: line=255 hits>=1
                                        //! picture: images/mandelbrot.png cycles=36000000
    inc julia
    jsr draw                            // 31 seconds
    jsr show
finished:                               //! pal: line=255 hits>=1
                                        //! image: pal=65e2a6a5243c3c13
                                        //! picture: images/julia.png cycles=72000000
    nop
    jmp *

// Wait until the whole picture has been on the screen
show:
    ldx #2
wait:
    lda #254
!:  cmp $d012
    bne !-
    lda #255
!:  cmp $d012
    bne !-
    dex
    bne wait
    rts

// Is the point at px, py in the set? Out: A = 0, or the color 1 to 3
point: {
    lda px
    sta x
    lda px+1
    sta x+1
    lda py
    sta y
    lda py+1
    sta y+1
    ldy #1
    ldx #STEPS
step:
    lda x                               // xx = x * x
    sta ptr
    lda x+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    lda (ptr),y
    sta xx+1
    dey
    lda (ptr),y
    sta xx
    lda y                               // yy = y * y
    sta ptr
    lda y+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    lda (ptr),y
    sta yy
    iny
    lda (ptr),y
    sta yy+1
    lda xx                              // outside when xx + yy is 4 or more
    clc
    adc yy
    sta sum
    lda xx+1
    adc yy+1
    cmp #>(4 * ONE)
    bcs outside
    sta sum2
    lda x                               // y = (x + y) * (x + y) - xx - yy + cy, which is 2xy + cy
    adc y
    sta ptr
    lda x+1
    adc y+1
    clc
    adc #>(squares + $2000)
    sta ptr+1
    dey
    lda (ptr),y
    sec
    sbc sum: #0
    sta y
    iny
    lda (ptr),y
    sbc sum2: #0
    sta y+1
    lda y
    clc
    adc cy
    sta y
    lda y+1
    adc cy+1
    sta y+1
    lda xx                              // x = xx - yy + cx
    sec
    sbc yy
    sta x
    lda xx+1
    sbc yy+1
    sta x+1
    lda x
    clc
    adc cx
    and #$fe
    sta x
    lda x+1
    adc cx+1
    sta x+1
    lda y
    and #$fe
    sta y
    dex
    beq inside
    jmp step
inside:
    txa                                 // in the set
    rts
outside:
    lda colors,x
    rts
}
colors: .fill STEPS + 1, 1 + mod(STEPS - i, 3)
reversed: .fill 256, (i & 3) << 6 | (i & 12) << 2 | (i & 48) >> 2 | i >> 6

// 160 x 200 pixels, from the top left corner down in rows of characters
draw: {
    lda #<BITMAP
    sta to
    lda #>BITMAP
    sta to+1
    lda #<TOP
    sta line_y
    lda #>TOP
    sta line_y+1
    lda #13                             // rows 0 to 12: the upper half
    sta row
    lda #<(BITMAP + 24*320)
    ldx #>(BITMAP + 24*320)
    ldy #8
    sty aside
    ldy #0
    sty aside2
    ldy julia
    beq !+
    lda #<(BITMAP + 24*320 + 39*8)
    ldx #>(BITMAP + 24*320 + 39*8)
    ldy #<-8
    sty aside
    ldy #>-8
    sty aside2
!:  sta mirror
    stx mirror+1
next_row:
    lda #<LEFT_M
    ldx #>LEFT_M
    ldy julia
    beq !+
    lda #<LEFT_J
    ldx #>LEFT_J
!:  sta left
    stx left+1
    lda #40
    sta column
next_column:
    lda line_y
    sta py
    lda line_y+1
    sta py+1
    ldy #0
next_line:
    sty pixels
    lda left
    sta px
    lda left+1
    sta px+1
    lda #1                              // a 1 falls out when the byte is full
    sta byte
pixel:
    lda julia
    bne constant
    lda px                              // Mandelbrot: c is the point itself
    sta cx
    lda px+1
    sta cx+1
    lda py
    sta cy
    lda py+1
    sta cy+1
    jmp go
constant:                               // Julia: c is the same for all points
    lda #<CX
    sta cx
    lda #>CX
    sta cx+1
    lda #<CY
    sta cy
    lda #>CY
    sta cy+1
go: jsr point
    pha
    lda px
    clc
    adc #<STEP_X
    sta px
    lda px+1
    adc #>STEP_X
    sta px+1
    pla
    asl byte
    asl byte
    ora byte
    sta byte
    bcc pixel
    ldy pixels
    sta (to),y
    ldx julia                           // the other half of the picture is the same:
    beq !+                              // Mandelbrot is mirrored, Julia is turned half round
    tax
    lda reversed,x
!:  tax
    tya
    eor #7                              // line 0 becomes line 7
    tay
    txa
    sta (mirror),y
    ldy pixels
    lda py
    clc
    adc #<STEP_Y
    sta py
    lda py+1
    adc #>STEP_Y
    sta py+1
    iny
    cpy #8
    bne next_line
    lda px
    sta left
    lda px+1
    sta left+1
    lda to
    clc
    adc #8
    sta to
    bcc !+
    inc to+1
!:  lda mirror                          // one place to the right for Mandelbrot, to the left for Julia
    clc
    adc aside: #0
    sta mirror
    lda mirror+1
    adc aside2: #0
    sta mirror+1
    dec column
    beq !+
    jmp next_column
!:  lda julia
    bne !+
    lda mirror                          // one row up, and back to the left
    sec
    sbc #<640
    sta mirror
    lda mirror+1
    sbc #>640
    sta mirror+1
!:  lda py
    sta line_y
    lda py+1
    sta line_y+1
    dec row
    beq !+
    jmp next_row
!:  rts
left:   .word 0
line_y: .word 0
}
// The table of squares. No multiplication: (k + 1) * (k + 1) = k * k + 2k + 1
make_squares: {
.label square = $e0
.label odd = $e3
.label up = $e5
.label down = $e7
    lda #0
    sta square
    sta square+1
    sta square+2
    sta up
    sta down
    sta odd+1
    lda #1
    sta odd
    lda #>(squares + $2000)
    sta up+1
    sta down+1
next:
    lda square+1
    ldx square+2
    cpx #$40                            // 16 and more: it is far outside anyway
    bcc !+
    lda #$ff
    ldx #$3f
!:  ldy #0
    sta (up),y
    sta (down),y
    txa
    iny
    sta (up),y
    sta (down),y
    lda square
    clc
    adc odd
    sta square
    lda square+1
    adc odd+1
    sta square+1
    bcc !+
    inc square+2
!:  lda odd
    clc
    adc #2
    sta odd
    bcc !+
    inc odd+1
!:  lda down
    sec
    sbc #2
    sta down
    bcs !+
    dec down+1
!:  lda up
    clc
    adc #2
    sta up
    bcc next
    inc up+1
    lda up+1
    cmp #>(squares + $4000)
    bne next
    rts
}
```

## constraints
- The table takes 16 KB, for numbers from −8 to 8. It MUST start on a page.
- The smallest step between two numbers is 2, which is 1/512. Here a pixel is 24 wide and 12 high, so a zoom of more than 6 times gives the same point to several pixels.
- `STEPS` is the time for every pixel that belongs to the set, so large black areas are the slowest part.
- The mirror works only when the picture is in the middle: y = 0 between line 99 and 100, and for Julia also x = 0 between pixel 79 and 80.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- Both pictures were compared with the same calculation on a PC: 0 wrong pixels of 32,000. Against a calculation with exact numbers, 504 and 498 pixels are different.
- The Julia picture is checked with its hash.
- `scripts/test-vice.ps1` runs the program. It compares the hash of the last picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that adds the wrong part of c.

## links
- other fast multiplications: [../math/multiply.md](../math/multiply.md)
- numbers with a fraction: [../math/fixed-point.md](../math/fixed-point.md)
- colors in a bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
