// Explained in effects/fractals.md: A Julia set that moves: 40 x 25 characters, numbers of one byte.
BasicUpstart2(start)
//! run: cycles=70000000

.const ONE    = 25              // 1.0. A byte goes from -5.12 to 5.08: no step can leave that
.const STEPS  = 15
.const LOWEST = 508              // the test: cycles for one picture, divided by 256
.const HIGHEST = 879
.const RADIUS = 0.7885          // c goes around 0 in this distance
.const x = $f0
.const y = $f1
.const xx = $f2
.const sum = $f3
.const cx = $f4
.const cy = $f5
.const count = $f6
.const px = $f7
.const py = $f8
.const angle = $f9
.const line = $fa               // the upper half, from the top left corner
.const mirror = $fc             // the lower half, from the bottom right corner
.const buffer = $fe

* = $0810
// One picture in the screen that is not shown. In: cx, cy, buffer = its high byte
picture: {
    lda #0
    sta line
    lda buffer
    sta line+1
    lda #<(24 * 40 + 39 - 255)
    sta mirror
    lda buffer
    clc
    adc #>(24 * 40 + 39 - 255)
    sta mirror+1
    lda #<(-12 * 3)
    sta py
row:
    lda #<(-19.5 * 2.5)
    sta px
    ldy #0
point:
    sty column
    lda px
    sta x
    tax
    ldy py
    sty y
    lda #STEPS
    sta count
step:                           // X = x, Y = y
    lda squares,x
    sta xx
    clc
    adc squares,y
    cmp #4 * ONE                // 2 or more away from 0: outside
    bcs outside
    sta sum
    txa
    clc
    adc y
    tax
    lda wide,x                  // y = (x + y) * (x + y) - xx - yy + cy
    sec
    sbc sum
    clc
    adc cy
    sta y
    tay
    lda xx                      // x = xx - yy + cx
    asl
    sec
    sbc sum
    clc
    adc cx
    tax
    dec count
    bne step
outside:
    ldy column: #0
    lda count
    sta (line),y
    sta other
    tya
    eor #$ff
    tay
    lda other: #0
    sta (mirror),y              // the same picture, turned half round
    ldy column
    ldx stepx,y
    txa
    clc
    adc px
    sta px
    iny
    cpy #40
    bne point
    lda line
    clc
    adc #40
    sta line
    bcc !+
    inc line+1
!:  lda mirror
    sec
    sbc #40
    sta mirror
    bcs !+
    dec mirror+1
!:  lda py
    clc
    adc #3
    sta py
    cmp #3                      // 13 rows; the one in the middle meets itself
    beq !+
    jmp row
!:  rts
}

start:
    TestInit()
    lda #BLACK
    sta $d020
    sta $d021
    ldx #0
    lda #CYAN
!:  .for (var p = 0; p < 4; p++) sta $d800 + p * 250,x
    inx
    bne !-
    lda #>screen1
    sta buffer
    lda #30
    sta angle
    lda #$1b
    sta $d011
    jmp next
.align $100
next:
    ldx angle                   // c, a little farther for each picture
    lda cosine,x
    sta cx
    lda cosine + 64,x
    sta cy
    inc angle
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
    sec                         // in units of 256 cycles
    lda #$ff
    sbc $dd05
    sta now
    lda #$ff
    sbc $dd06
    sta now+1
    lda highest
    cmp now
    lda highest+1
    sbc now+1
    bcs !+
    lda now
    sta highest
    lda now+1
    sta highest+1
!:  lda now
    cmp lowest
    lda now+1
    sbc lowest+1
    bcs !+
    lda now
    sta lowest
    lda now+1
    sta lowest+1
!:
!:  lda $d012                   // show it below the picture
    cmp #251
    bne !-
    lda buffer                  // $2000 or $2400, and the characters at $2800
    asl
    asl
    ora #%00001010
    sta $d018
    lda buffer
    eor #>(screen1 ^ screen2)
    sta buffer
    lda $dd00
    and #%11111100
    ora #%00000011
    sta $dd00
    lda left
    cmp #237                    // a picture for the page
    bne !+
    jsr test_line
    jsr test_line
shot:                           //! image: pal=8a5fc0175799be40
                                //! picture: images/julia-moving.png
    nop
!:  dec left
    beq !+
    jmp next
!:  lda lowest                  // once around: 256 pictures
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
    jsr test_frame
passed:                         //! pal: line=100 hits>=1
    jmp next
left: .byte 0
now:  .word 0
lowest: .word $ffff
highest: .word 0

cosine: .fill 320, round(ONE * RADIUS * cos(i * 2 * PI / 256))
stepx:  .fill 40, round((i - 18.5) * 2.5) - round((i - 19.5) * 2.5)

.function Signed(i) .return i < 128 ? i : i - 256
.align $100
squares: .fill 256, min(127, round(Signed(i) * Signed(i) / ONE))
wide:    .fill 256, round(Signed(i) * Signed(i) / ONE) & $ff

* = $2000 "screens" virtual
screen1: .fill $400, 0
screen2: .fill $400, 0
// Character 0 = in the set: empty. 15 = left at once: dark. In between: dots, more and more
* = $2800
.const order = List().add(0,32,8,40,2,34,10,42, 48,16,56,24,50,18,58,26, 12,44,4,36,14,46,6,38, 60,28,52,20,62,30,54,22)
.function Threshold(x, y) {     // a scattered order of the 64 places in a character
    .var v = 0
    .var xy = x ^ y
    .for (var b = 0; b < 3; b++) .eval v = v | (((xy >> b) & 1) << (5 - 2 * b)) | (((y >> b) & 1) << (4 - 2 * b))
    .return v
}
.for (var c = 0; c < 16; c++) {
    .var dots = c == 0 ? 64 : max(0, min(60, (14 - c) * 8))
    .for (var l = 0; l < 8; l++) {
        .var value = 0
        .for (var b = 0; b < 8; b++) .eval value = value * 2 + (Threshold(b, l) < dots ? 1 : 0)
        .byte value
    }
}

#import "measure.asm"
