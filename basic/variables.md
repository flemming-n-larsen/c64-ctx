---
type: reference
domain: basic
granularity: concept
verified: vice
summary: "BASIC V2 variables: types, names, memory layout, arrays, and why text can stop a program."
keywords: [BASIC variables, arrays, DIM, naming rules, garbage collection]
---

## facts
- There are three types: float, integer with `%`, and text with `$`. `A`, `A%`, `A$` and the array `A(0)` are four different variables.
- Only the first two characters of a name count: `ABC` and `ABD` are the same variable.
- A name starts with a letter and goes on with letters and digits. It must not contain a keyword: `TOTAL` holds `TO`, `LENGTH` holds `LEN`, and `SCORE` holds `OR`.
- A variable that has never been set is 0 or empty. There is no error.
- `TI`, `TI$` and `ST` belong to the system, see [functions.md](functions.md).

## lookup
| type | example | memory | holds |
|---|---|---|---|
| float | `A` | 7 bytes; 5 in an array | 0, and 2.93873588E-39 to 1.70141183E+38 with either sign; about 9 digits |
| integer | `A%` | 7 bytes; 2 in an array | -32768 to 32767 |
| text | `A$` | 7 bytes; 3 in an array; plus the text itself | 0 to 255 characters |

| | typed | shown |
|---|---|---|
| four variables | `10 A=5:A%=6:A$="S":A(0)=7`<br>`20 PRINT A;A%;A$;A(0)` | ` 5  6 S 7` |
| two characters count | `10 ABC=1:ABD=2:PRINT ABC` | ` 2` |
| keyword in a name | `10 SCORE=5` | `?SYNTAX  ERROR IN 10` |
| integers round down | `10 A%=1.9:B%=-1.9:PRINT A%;B%` | ` 1 -2` |
| too large for an integer | `A%=32768` | `?ILLEGAL QUANTITY  ERROR` |
| an array without `DIM` has the numbers 0 to 10 | `10 A(10)=1:PRINT A(10);A(0)` | ` 1  0` |
| `DIM A(2,3)` has 3 × 4 elements | `10 DIM A(2,3):A(2,3)=7:PRINT A(2,3)` | ` 7` |
| 100 integers against 100 floats, in bytes | `10 A=FRE(0):DIM X%(99):B=FRE(0):DIM X(99)`<br>`20 PRINT A-B;B-FRE(0)` | ` 214  507` |

### in memory
Variables stand after the program, arrays after the variables, and the text at the top of memory, growing down. The pointers are in [vectors.md](vectors.md).

| bytes | float | integer | text | function (`DEF FN`) |
|---:|---|---|---|---|
| 0, 1 | name | name, bit 7 set in both | name, bit 7 set in the second | name, bit 7 set in the first |
| 2–6 | exponent and mantissa, see [../math/float.md](../math/float.md) | value, **high byte first**, then three zeros | length, address low, address high, two zeros | address of the expression, address of its variable, one byte more |

An array starts with the name, its length in bytes (low, high), the number of dimensions, and for each dimension, the last one first, the number of elements (high, low). Then come the elements.

`A=-2.5`, `B%=-2` and `C$="HI"`. The text of `C$` is not copied; its address, $0816, points into the program:

```basic
10 A=-2.5:B%=-2:C$="HI"
20 FOR I=0 TO 20:PRINT PEEK(PEEK(45)+256*PEEK(46)+I);:NEXT
```

```screen
 65  0  130  160  0  0  0  194  128  255
  254  0  0  0  67  128  2  22  8  0  0
```

An array of integers, `A%(1)` is 258 = 1 × 256 + 2:

```basic
10 DIM A%(2):A%(1)=258
20 FOR I=0 TO 12:PRINT PEEK(PEEK(47)+256*PEEK(48)+I);:NEXT
```

```screen
 193  128  13  0  1  0  3  0  0  1  2  0
  0
```

## constraints
- Integers save memory only in arrays, and they are slower: BASIC turns them into floats to calculate. See [Speed](program-structure.md#speed).
- Make the variables that are used most first: BASIC looks through them from the beginning.
- Set all simple variables before the arrays. A new variable moves every array up 7 bytes, which takes time.
- `DIM` comes before the first use; after that it is `?REDIM'D ARRAY`.
- Text that is joined or cut out leaves the old text behind. When memory is full, BASIC clears it up, and the program stands still meanwhile. `FRE(0)` starts it too.

Clearing up takes four times as long for twice as many strings. Here 251 strings of one character take 355 / 60 = 6 seconds; 501 take 22 seconds:

```basic cycles=14000000
10 DIM A$(250):FOR I=0 TO 250:A$(I)=CHR$(65):NEXT
20 T=TI:X=FRE(0):PRINT TI-T
```

```screen
 355
```

- So call `FRE(0)` at a time when a pause does no harm, and keep text in few strings.

## verification
- Covers: every row with a `typed` cell and every listing, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`. The 22 seconds were measured the same way with 500 in place of 250.
- The test was seen to fail on a copy where `ABC` is 1.

## links
- keywords that names must not contain: [tokens.md](tokens.md)
- errors: [errors.md](errors.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
