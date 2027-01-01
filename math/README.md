---
type: index
domain: math
source: codebase64.net
---

# Math
The 6510 can only add, subtract and shift 8-bit numbers. These pages have tested routines for the rest: larger numbers, multiplication, division, sine and square roots. Many of them trade memory for speed, so each one comes with its number of cycles.

## pages
### Everyday arithmetic
| topic | page | what you get |
|---|---|---|
| Compare numbers, signed or 16-bit | [compare.md](compare.md) | Which branch to use; range check |
| Add or subtract 16-bit numbers | [add-sub.md](add-sub.md) | Also signed bytes with 16-bit numbers |
| Multiply | [multiply.md](multiply.md) | 8 and 16 bits, signed, with and without tables; cycles |
| Divide, remainder | [divide.md](divide.md) | 8 and 16 bits; fast division by 3, 5, 7 and 10 |

### Angles, distances and fractions
| topic | page | what you get |
|---|---|---|
| Sine, cosine, direction (atan2), distance | [trig.md](trig.md) | Tables made by Kick Assembler |
| Direction without big tables | [cordic.md](cordic.md) | CORDIC: shifts and additions |
| Square root | [sqrt.md](sqrt.md) | 16-bit number, 8-bit root |
| Numbers with a fraction | [fixed-point.md](fixed-point.md) | 8.8 numbers and their product |

### Powers, logarithms and floating point
| topic | page | what you get |
|---|---|---|
| Rough products and ratios, very fast | [logarithm.md](logarithm.md) | Two tables, at most 22 cycles |
| Whole powers | [power.md](power.md) | x^n with 16 bits and a check for too large, and the low 16 bits by squaring |
| Floating point, powers, exact sine | [float.md](float.md) | The routines in BASIC ROM, with cycles |

### Tables
| topic | page | what you get |
|---|---|---|
| Make tables when the program starts | [make-tables.md](make-tables.md) | Squares for multiplication, and a sine from its first quarter |

## related
- [Algorithms](../algorithms/README.md): sorting, random numbers, compression and 3D math.
- [Effects](../effects/README.md): plasma with sine tables, and random numbers.
- [Concepts](../concepts/README.md): memory and timing.
- [CPU](../cpu/6502/README.md): `ADC`, `SBC`, `ROL` and `ROR`, the instructions behind the math.
