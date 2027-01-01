// Explained in math/trig.md: Sine table, angle from dx and dy (atan2) in 47-89 cycles, and a quick distance.
BasicUpstart2(start)
//! run: cycles=9000000

.const dx  = $fb                // signed
.const dy  = $fc                // signed, down is positive
.const tmp = $fd

* = $0810
// A = angle 0-255: returns sine * 127 in A, signed. Uses X.
sine65: {
    cmp #$80                    // carry: second half of the circle, negative
    php
    and #$7f
    cmp #64
    bcc !+
    eor #$7f                    // 64-127: the first quarter backwards
    adc #0                      // + 1, because carry is set
!:  tax
    lda quarter,x
    plp
    bcc !+
    eor #$ff
    adc #0                      // + 1, because carry is set
!:  rts
}
sine65_end:

// Direction of dx, dy as an angle in A: 0 = right, 64 = down, 128 = left, 192 = up.
angle: {
    ldy #0
    lda dx
    bpl !+
    eor #$ff
    clc
    adc #1
    iny                         // bit 0: left
!:  tax
    lda dy
    bpl !+
    eor #$ff
    clc
    adc #1
    iny                         // bit 1: up
    iny
!:  sta tmp
    cpx tmp
    bcs !+
    lda tmp                     // steep: change places, so X is the longest
    stx tmp
    tax
    tya
    ora #4                      // bit 2: steep
    tay
!:  lda logs,x
    ldx tmp
    beq axis
    sec
    sbc logs,x                  // logarithm of longest / shortest
    tax
    lda atan,x                  // 0-32
    tax
axis:
    txa
    eor mask,y
    clc
    adc add,y
    rts
//          right  left  up  left+up   the same, steep
mask: .byte $00,   $ff,  $ff, $00,     $ff, $00, $00, $ff
add:  .byte 0,     129,  1,   128,     65,  64,  192, 193
}
angle_end:

// Distance, about: longest side + half of the shortest side. In A.
distance: {
    lda dy
    bpl !+
    eor #$ff
    clc
    adc #1
!:  sta tmp
    lda dx
    bpl !+
    eor #$ff
    clc
    adc #1
!:  cmp tmp
    bcs !+
    ldx tmp                     // change places
    sta tmp
    txa
!:  lsr tmp
    clc
    adc tmp
    rts
}
distance_end:

.align $100
sine:    .fill 256, round(127 * sin(toRadians(i * 360 / 256)))
logs:    .fill 256, i == 0 ? 0 : min(255, round(36 * log(i) / log(2)))
atan:    .fill 256, round(atan(pow(2, -i / 36)) * 128 / PI)
quarter: .fill 65, round(127 * sin(toRadians(i * 360 / 256)))

// ---- test ----
.const n = $02
.const m = $03
.const want = $04
.errorif sine65_end - sine65 != 25, "size"
.errorif angle_end - angle != 80, "size"
.errorif distance_end - distance != 35, "size"

// Without rounding, the distance is never too short, and at most 11.9 % too long.
.var most = 0
.var least = 9
.for (var x = 1; x < 128; x++) {
    .for (var y = 0; y <= x; y++) {
        .eval most  = max(most, (x + y / 2) / sqrt(x * x + y * y))
        .eval least = min(least, (x + y / 2) / sqrt(x * x + y * y))
    }
}
.errorif most > 1.119 || most < 1.118 || least < 1, "distance"

start:
    TestInit()
    ldy #0
sines:
    tya
    Timed(sine65)
    cmp sine,y
    Equal()
    iny
    bne sines
    Cycles(25, 31)

    sty n
    sty m
    lda #<angles
    sta want
    lda #>angles
    sta want+1
turn:                           // every fourth dx and dy: 4096 directions
    lda n
    sta dx
    lda m
    sta dy
    Timed(angle)
    ldy #0
    sec
    sbc (want),y                // -1, 0 or 1 from the right angle
    clc
    adc #1
    cmp #3
    Less()
    jsr next
    bne turn
    Cycles(47, 89)
far:
    lda n
    sta dx
    lda m
    sta dy
    Timed(distance)
    ldy #0
    cmp (want),y
    Equal()
    jsr next
    bne far
    Cycles(31, 48)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
next:
    inc want
    bne !+
    inc want+1
!:  lda n
    clc
    adc #4
    sta n
    bne !+
    lda m
    clc
    adc #4
    sta m
!:  lda n
    ora m
    rts

.function signed(i) .return i < 32 ? i * 4 : i * 4 - 256
.function right(x, y) .return x == 0 && y == 0 ? 0 : mod(round(atan2(y, x) * 128 / PI) + 256, 256)
.function long(x, y) .return max(abs(x), abs(y)) + floor(min(abs(x), abs(y)) / 2)
angles:    .fill 4096, right(signed(mod(i, 64)), signed(floor(i / 64)))
distances: .fill 4096, long(signed(mod(i, 64)), signed(floor(i / 64)))

#import "measure.asm"
