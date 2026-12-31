---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "CORDIC: the direction of a point with only shifts and additions, 211 bytes."
keywords: [CORDIC, atan2, shift and add, vector rotation]
---

## facts
- CORDIC turns the point towards the axis in smaller and smaller steps, and adds up the angles it turned. Step `i` turns by the angle whose tangent is 1/2^i, so the turn itself is only shifts and additions.
- Nine steps give the direction within 1 of 256.
- The table holds only the nine angles, 18 bytes.
- It is slow on a 6502, which shifts one bit at a time. The routine with tables in [trig.md](trig.md) gives the same precision in 47 to 89 cycles.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `cordic` | direction of `dx`, `dy` | `dx`, `dy`, 16 bits, signed | A = angle | 211 | 2242–2332 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| step | angle, of 256 | shifts of each number |
|---:|---:|---:|
| 0 | 32 | 0 |
| 1 | 18.89 | 1 |
| 2 | 9.98 | 2 |
| 3 | 5.07 | 3 |
| 4 | 2.54 | 4 |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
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
```

## constraints
- `dx` and `dy` MUST be between -8191 and 8191, and not both 0. The point gets longer while it turns.
- Small numbers MUST be made bigger first, or the shifts leave nothing: the test multiplies them by 64.
- The routine changes its input.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 4095 directions: every fourth `dx` and `dy` from -128 to 124, times 64.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with wrong low bytes in the angle table.

## links
- faster, with tables: [trig.md](trig.md)
- fractions: [fixed-point.md](fixed-point.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [8-bit atan2 using the CORDIC algorithm](https://codebase64.net/doku.php?id=base:8bit_atan2_using_the_cordic_algorithm) — CC BY-NC-SA 4.0. The code is this repository's own, and not made for speed.
