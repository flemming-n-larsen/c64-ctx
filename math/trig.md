---
type: reference
domain: math
granularity: recipe
verified: vice
summary: "Sine table, angle from dx and dy (atan2) in 47-89 cycles, and a quick distance."
keywords: [sine table, cosine, atan2, direction, distance]
---

## facts
- Use a full circle of 256 steps: angles then fit in one byte and start over by themselves. 64 is a quarter.
- `lda sine,x` is the fastest sine. Kick Assembler makes the table, one line of `.fill`. Cosine is the same table, 64 further on.
- One quarter is enough when memory is short: `sine65` gives the same 256 values from 65 bytes.
- `angle` finds the direction to a point. It takes the logarithm of both sides, so their ratio is a subtraction, and looks up the angle. It is at most 1 step of 256 from the right angle.
- `distance` adds half of the shortest side to the longest. It is never too short, and at most 11.9 % too long, before rounding.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `sine65` | sine of A × 127 | A = angle | A, signed | 25 | 25–31 |
| `angle` | direction of `dx`, `dy` | `dx`, `dy`, signed | A = angle | 80 | 47–89 |
| `distance` | about √(dx² + dy²) | `dx`, `dy`, signed | A | 35 | 31–48 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| angle | direction on the screen | sine | cosine |
|---:|---|---:|---:|
| 0 | right | 0 | 127 |
| 64 | down | 127 | 0 |
| 128 | left | 0 | -127 |
| 192 | up | -127 | 0 |

## examples
The whole program: [../examples/math/trig.asm](../examples/math/trig.asm)

The most important lines:

```kickass excerpt
.const dx  = $fb                // signed
.const dy  = $fc                // signed, down is positive
.const tmp = $fd
// ...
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
```

## constraints
- `sine` and `logs` SHOULD start on a page; else some reads take one cycle more.
- `angle` and `distance` need differences from -128 to 127. On a wider screen, halve both first.
- `angle` returns 0 when `dx` and `dy` are both 0.
- `angle` needs 512 bytes of tables. [cordic.md](cordic.md) needs 18, but takes over 25 times as long.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `sine65`: all 256 angles. `angle` and `distance`: 4096 differences, every fourth `dx` and `dy` from -128 to 124.
- The limits of the distance error are checked by the assembler, for all differences up to 127.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong start angle for one eighth of the circle.

## links
- a sine table from 65 bytes: [make-tables.md](make-tables.md)
- without tables: [cordic.md](cordic.md)
- exact distance: [sqrt.md](sqrt.md)
- sine in effects: [../effects/plasma.md](../effects/plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [8-bit atan2 8-bit angle](https://codebase64.net/doku.php?id=base:8bit_atan2_8-bit_angle) — CC BY-NC-SA 4.0
- idea: codebase64.net, [Approximation to distance](https://codebase64.net/doku.php?id=base:approximation_to_distance) — CC BY-NC-SA 4.0. The code is this repository's own.
