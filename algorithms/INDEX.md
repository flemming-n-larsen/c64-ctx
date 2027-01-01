---
type: index
domain: algorithms
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Sort bytes | [sort.md](sort.md) | Insertion, Shell and counting sort with cycles for 16, 64 and 255 bytes |
| Random numbers | [rng.md](rng.md) | 8 and 16 bit shift registers, xorshift, a fair range, a start value; longer row → [../effects/rng.md](../effects/rng.md) |
| Numbers as text and back | [number-conversion.md](number-conversion.md) | Decimal, BCD, hexadecimal, text to number, bits reversed |
| Pack and unpack data | [compression.md](compression.md) | RLE and LZ, with packers in Kick Assembler script |
| Draw a line | [line.md](line.md) | Bresenham in a picture of characters |
| Turn and show an object in 3D | [3d-math.md](3d-math.md) | Turning cube, perspective, hidden sides |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| 32-bit numbers as ten decimal digits: 2262 cycles to BCD, then text without zeros in front. | [number-32bit.md](number-32bit.md) | 32-bit number, decimal digits, BCD, leading zeros, large number |
| Mix a list in random order: every number is there once, and all orders are equally likely. | [shuffle.md](shuffle.md) | shuffle, random order, permutation, cards, unique random, dissolve |
| Sort 16-bit numbers with Shell sort: 97 bytes, 4142 cycles for 16, 158634 for 255. | [sort-words.md](sort-words.md) | sort, 16-bit sort, shell sort, sorted words, sort keys |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Math | [../math/INDEX.md](../math/INDEX.md) | Arithmetic primitives used by algorithms (multiply, fixed-point) |
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | RNG usage (fire, starfield); sprite sort; 3D rendering pipeline |
| CPU | [../cpu/6502/INDEX.md](../cpu/6502/INDEX.md) | `LSR`/`ROL` for LFSR; `ASL`/`LSR` for sort comparisons |
| Concepts | [../concepts/INDEX.md](../concepts/INDEX.md) | Timing and zero-page constraints relevant to algorithm loops |
