---
type: index
domain: algorithms
source: codebase64.net
---

# Algorithms
General routines that fit both demos and games: sorting, random numbers, packing data, drawing lines and turning objects in 3D. Every page has a complete routine with its size and its time in cycles, so you can see what it costs before you use it.

The plain arithmetic behind them, such as multiplication and sine, is in [math](../math/README.md).

![A cube of light green lines, seen from above, with the hidden lines left out](../images/cube.png)

## pages
### Lists
| topic | page | what you get |
|---|---|---|
| Sort bytes | [sort.md](sort.md) | Insertion, Shell and counting sort with cycles for 16, 64 and 255 bytes |
| Sort 16-bit numbers | [sort-words.md](sort-words.md) | Shell sort in 97 bytes: 4,142 cycles for 16 numbers, 158,634 for 255 |
| Mix a list in random order | [shuffle.md](shuffle.md) | Every number stays in the list once, and all orders are equally likely |

### Numbers
| topic | page | what you get |
|---|---|---|
| Random numbers | [rng.md](rng.md) | 8 and 16 bit shift registers, xorshift, a fair range, a start value; for a longer sequence: [../effects/rng.md](../effects/rng.md) |
| Numbers as text and back | [number-conversion.md](number-conversion.md) | Decimal, BCD, hexadecimal, text to number, bits reversed |
| Show a 32-bit number as ten digits | [number-32bit.md](number-32bit.md) | 2,262 cycles to BCD, then text without zeros in front |

### Data
| topic | page | what you get |
|---|---|---|
| Pack and unpack data | [compression.md](compression.md) | RLE and LZ, with packers in Kick Assembler script |
| Choose a packer | [packers.md](packers.md) | ZX0, Exomizer, TSCrunch and others on the same files, and a ZX0 unpacker |
| Short codes for what comes often | [huffman.md](huffman.md) | Text in 4.1 bits per character, read one at a time |

### Drawing
| topic | page | what you get |
|---|---|---|
| Draw a line | [line.md](line.md) | Bresenham in a picture of characters |
| Turn and show an object in 3D | [3d-math.md](3d-math.md) | Turning cube, perspective, hidden sides |
| Turn around three axes, move, and show two objects | [3d-matrix.md](3d-matrix.md) | A matrix without multiplications, 320 cycles per corner |

## related
- [Math](../math/README.md): multiplication and fixed-point numbers, which the algorithms use.
- [Effects](../effects/README.md): random numbers, sorted sprites and 3D in real effects.
- [CPU](../cpu/6502/README.md): `LSR`, `ROL` and the other instructions in the inner loops.
- [Concepts](../concepts/README.md): how much time and zero page a loop can use.
