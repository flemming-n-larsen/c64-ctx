// Explained in math/cordic.md: CORDIC: the direction of a point with only shifts and additions, 211 bytes.
BasicUpstart2(start)
//! run: cycles=17000000

.const dx = $fb                 // 16-bit numbers, low byte first; are changed
.const dy = $fd
.const a  = $f7                 // angle, 16 bits
.const tx = $f5
.const steps = $f9

* = $0810
// Direction of dx, dy: 0 = right, 64 = down, 128 = left, 192 = up. In A.
// Only shifts, additions and 18 bytes of table. dx and dy: -8191 to 8191, not both 0.
cordic: {
    lda #0
    sta a
    sta a+1
    lda dx+1
    bpl !+
    ldx #dx-dx                  // left half: turn half a circle first
    jsr minus
    ldx #dy-dx
    jsr minus
    lda #$80
    sta a+1
!:  ldy #0
next:
    lda dx                      // tx = dx / 2^y, and the shifted dy on the stack
    sta tx
    lda dx+1
    sta tx+1
    lda dy
    sta ty
    lda dy+1
    sta ty+1
    sty steps
    cpy #0
    beq done
!:  lsr tx+1                    // dx is never negative here
    ror tx
    lda ty+1
    asl
    ror ty+1
    ror ty
    dey
    bne !-
done:
    ldy steps
    bit dy+1
    bmi up
    clc                         // point is below the axis: turn up
    lda dx
    adc ty
    sta dx
    lda dx+1
    adc ty+1
    sta dx+1
    sec
    lda dy
    sbc tx
    sta dy
    lda dy+1
    sbc tx+1
    sta dy+1
    clc
    lda a
    adc low,y
    sta a
    lda a+1
    adc high,y
    sta a+1
    jmp turned
up: sec
    lda dx
    sbc ty
    sta dx
    lda dx+1
    sbc ty+1
    sta dx+1
    clc
    lda dy
    adc tx
    sta dy
    lda dy+1
    adc tx+1
    sta dy+1
    sec
    lda a
    sbc low,y
    sta a
    lda a+1
    sbc high,y
    sta a+1
turned:
    iny
    cpy #9
    beq !+
    jmp next
!:  asl a                       // round to a whole number
    lda a+1
    adc #0
    rts
minus:
    sec
    lda #0
    sbc dx,x
    sta dx,x
    lda #0
    sbc dx+1,x
    sta dx+1,x
    rts
low:  .fill 9, <round(atan(pow(2, -i)) * 32768 / PI)
high: .fill 9, >round(atan(pow(2, -i)) * 32768 / PI)
ty:   .word 0
}
cordic_end:

// ---- test ----
.const n = $02
.const m = $03
.const want = $04
.errorif cordic_end - cordic != 211, "size"

start:
    TestInit()
    lda #0
    sta n
    sta m
    lda #<angles
    sta want
    lda #>angles
    sta want+1
turn:                           // every fourth dx and dy, times 64: 4095 directions
    ldx n
    ldy m
    lda #0
    sta dx
    sta dy
    txa
    ora m
    beq skip
    txa
    cmp #$80
    ror
    sta dx+1
    ror dx
    lda dx+1
    cmp #$80
    ror dx+1
    ror dx
    tya
    cmp #$80
    ror
    sta dy+1
    ror dy
    lda dy+1
    cmp #$80
    ror dy+1
    ror dy
    Timed(cordic)
    ldy #0
    sec
    sbc (want),y                // -1, 0 or 1 from the right angle
    clc
    adc #1
    cmp #3
    Less()
skip:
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
    beq !+
    jmp turn
!:  Cycles(2242, 2332)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

.function signed(i) .return i < 32 ? i * 4 : i * 4 - 256
.function right(x, y) .return x == 0 && y == 0 ? 0 : mod(round(atan2(y, x) * 128 / PI) + 256, 256)
angles: .fill 4096, right(signed(mod(i, 64)), signed(floor(i / 64)))

#import "measure.asm"
