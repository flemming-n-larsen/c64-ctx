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
The whole program: [../examples/math/cordic.asm](../examples/math/cordic.asm)

The most important lines:

```kickass excerpt
.const dx = $fb                 // 16-bit numbers, low byte first; are changed
.const dy = $fd
.const a  = $f7                 // angle, 16 bits
.const tx = $f5
.const steps = $f9
// ...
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [8-bit atan2 using the CORDIC algorithm](https://codebase64.net/doku.php?id=base:8bit_atan2_using_the_cordic_algorithm) — CC BY-NC-SA 4.0. The code is this repository's own, and not made for speed.
