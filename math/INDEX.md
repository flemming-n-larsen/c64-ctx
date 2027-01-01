---
type: index
domain: math
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Compare numbers, signed or 16-bit | [compare.md](compare.md) | Which branch to use; range check. Tested code. |
| Add or subtract 16-bit numbers | [add-sub.md](add-sub.md) | Also signed bytes with 16-bit numbers. Tested code. |
| Multiply | [multiply.md](multiply.md) | 8 and 16 bits, signed, with and without tables; cycles. Tested code. |
| Divide, remainder | [divide.md](divide.md) | 8 and 16 bits; fast division by 3, 5, 7 and 10. Tested code. |
| Square root | [sqrt.md](sqrt.md) | 16-bit number, 8-bit root. Tested code. |
| Sine, cosine, direction (atan2), distance | [trig.md](trig.md) | Tables made by Kick Assembler. Tested code. |
| Direction without big tables | [cordic.md](cordic.md) | CORDIC: shifts and additions. Tested code. |
| Numbers with a fraction | [fixed-point.md](fixed-point.md) | 8.8 numbers and their product. Tested code. |
| Rough products and ratios, very fast | [logarithm.md](logarithm.md) | Two tables, at most 22 cycles. Tested code. |
| Floating point, powers, exact sine | [float.md](float.md) | The routines in BASIC ROM, with cycles. Tested code. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Make tables when the program starts: squares for multiplication, and a sine from its first quarter. | [make-tables.md](make-tables.md) | table generator, sine table, square table, smaller file, intro, quarter sine |
| Whole powers: x^n with 16 bits and a check for too large, and the low 16 bits by squaring. | [power.md](power.md) | power, exponent, x^n, squaring, exponentiation |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Algorithms | [../algorithms/INDEX.md](../algorithms/INDEX.md) | Sorting, RNG, compression, 3D math |
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | Plasma (sine tables), random numbers |
| Concepts | [../concepts/INDEX.md](../concepts/INDEX.md) | Memory and timing |
| CPU | [../cpu/6502/INDEX.md](../cpu/6502/INDEX.md) | `ADC`/`SBC`/`ROL`/`ROR` — core arithmetic opcodes |
