---
type: reference
domain: basic
granularity: family
verified: vice
summary: "Every BASIC V2 function with an example, its limits and the rounding traps."
keywords: [BASIC functions, string functions, random numbers, rounding, hex conversion]
---

# BASIC functions
What each function of BASIC V2 gives, with an example to type, its limits and the rounding traps. You can also read how to get random numbers and how to write a number in hexadecimal.

## facts
- A function whose name ends in `$` gives text. The others give a number.
- Numbers are floats (floating point numbers) with about nine digits. `PRINT` shows nine digits, with a blank or `-` in front and a blank after.
- `INT` rounds down, so `INT(-1.5)` is -2.
- `SIN`, `COS`, `TAN` and `ATN` use radians: degrees × `{pi}` / 180. They take 30 milliseconds each: see [Speed](program-structure.md#speed).

## lookup
| function | gives | typed | shown |
|---|---|---|---|
| `ABS(x)` | x without sign | `PRINT ABS(-4)` | ` 4` |
| `SGN(x)` | -1, 0 or 1 | `PRINT SGN(-3);SGN(0);SGN(9)` | `-1  0  1` |
| `INT(x)` | the whole number at or below x | `PRINT INT(3.9);INT(-1.5)` | ` 3 -2` |
| `SQR(x)` | square root, x ≥ 0 | `PRINT SQR(16)` | ` 4` |
| `EXP(x)` | e to the power of x, up to 88 | `PRINT EXP(1)` | ` 2.71828183` |
| `LOG(x)` | natural logarithm, x > 0 | `PRINT LOG(EXP(1))` | ` 1` |
| `SIN(x)`, `COS(x)` | sine, cosine | `PRINT SIN({pi}/2);COS(0)` | ` 1  1` |
| `TAN(x)` | tangent | `PRINT TAN({pi}/4)` | ` .999999999` |
| `ATN(x)` | the angle with this tangent | `PRINT ATN(1)*180/{pi}` | ` 45` |
| `{pi}` | the constant | `PRINT {pi}` | ` 3.14159265` |
| `RND(x)` | a number from 0 up to, but not, 1; see below | `PRINT INT(RND(-1)*6)+1` | ` 1` |
| `PEEK(addr)` | the byte at 0 to 65535 | `PRINT PEEK(43)` | ` 1` |
| `FRE(0)` | free memory; the number in the brackets does not matter | `PRINT FRE(0)-65536*(FRE(0)<0)` | ` 38909` |
| `POS(0)` | the column of the cursor, 0 to 79, because a long line counts as one | `PRINT "ABC";POS(0)` | `ABC 3` |
| `USR(x)` | calls machine code, see [machine-code-bridge.md](machine-code-bridge.md) | `PRINT USR(1)` | `?ILLEGAL QUANTITY  ERROR` |
| `LEN(a$)` | number of characters | `PRINT LEN("ABC")` | ` 3` |
| `LEFT$(a$,n)` | the first n | `PRINT LEFT$("ABC",2)` | `AB` |
| `RIGHT$(a$,n)` | the last n; all if there are not so many | `PRINT RIGHT$("ABC",2);RIGHT$("ABC",9)` | `BCABC` |
| `MID$(a$,p[,n])` | n characters from number p, the first is 1; without n the rest | `PRINT MID$("ABCDEF",3,2);MID$("ABC",2)` | `CDBC` |
| `CHR$(n)` | the character with PETSCII code n | `PRINT CHR$(65)` | `A` |
| `ASC(a$)` | the code of the first character | `PRINT ASC("A")` | ` 65` |
| `STR$(x)` | the number as `PRINT` writes it, without the blank after it | `PRINT STR$(1.50);LEN(STR$(12))` | ` 1.5 3` |
| `VAL(a$)` | the number at the start of a text, or 0; blanks are skipped | `PRINT VAL("12AB");VAL("X");VAL("7 8")` | ` 12  0  78` |
| `TAB(n)` | in `PRINT`: on to column n, or nothing if it is passed | `PRINT TAB(3)"A"TAB(1)"B"` | `   AB` |
| `SPC(n)` | in `PRINT`: n steps to the right | `PRINT "A"SPC(2)"B"` | `A  B` |

| variable | holds | typed | shown |
|---|---|---|---|
| `TI` | 60ths of a second since the start; cannot be set | `10 PRINT TI<9999` | `-1` |
| `TI$` | the same as `HHMMSS`; can be set | `TI$="120000":PRINT TI$` | `120000` |
| `ST` | status of the last file operation, see [io.md](io.md) | `10 PRINT ST` | ` 0` |

### random numbers
| call | does |
|---|---|
| `RND(1)`, any number above 0 | the next number of a fixed series, which is the same after every start of the C64 |
| `RND(-x)` | starts the series that belongs to x, and gives its first number |
| `RND(0)` | makes the number from timer A and the clock of CIA 1. Use it to start with: `X=RND(-RND(0))` |

## constraints
| limit | typed | shown |
|---|---|---|
| numbers for text functions: 0 to 255, the place in `MID$` from 1 | `PRINT MID$("AB",0)` | `?ILLEGAL QUANTITY  ERROR` |
| `ASC` needs a character | `PRINT ASC("")` | `?ILLEGAL QUANTITY  ERROR` |
| `TAB` and `SPC` up to 255, and only in `PRINT` | `A=TAB(3)` | `?SYNTAX  ERROR` |
| `FRE` above 32767 comes out negative: add 65536 | `PRINT FRE(0)<0` | `-1` |
| powers are not exact: round before you compare | `PRINT 5{up}2=25;INT(5{up}2+.5)=25` | ` 0 -1` |
| ten digits or more, and less than .01, print with an exponent | `PRINT 999999999;1000000000;.01;.001` | ` 999999999  1E+09  .01  1E-03` |

- `VAL` does not read hexadecimal numbers; `VAL("$10")` is 0.
- `GET A$` can give empty text, and then `ASC` stops the program. Write `ASC(A$+CHR$(0))` to avoid this.

## examples
A byte as hexadecimal:

```basic
10 H$="0123456789ABCDEF":X=53280-53248
20 PRINT MID$(H$,X/16+1,1)MID$(H$,(X AND 15)+1,1)
```

```screen
20
```

High and low byte of an address:

```basic
10 A=49153:H=INT(A/256):PRINT H;A-256*H
```

```screen
 192  1
```

The same series of random numbers twice:

```basic
10 X=RND(-5):PRINT RND(1)
20 X=RND(-5):PRINT RND(1)
```

```screen
 .898884767
 .898884767
```

## verification
- Covers: every row with a `typed` cell and every listing, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`. What `RND(0)` reads is taken from the ROM listing at `$E09E`.
- A copy where `INT(-1.5)` is -1 fails the test, as it should.

## links
- text and number variables: [variables.md](variables.md)
- character codes: [../charset/petscii.md](../charset/petscii.md)
- the same functions from assembly: [../math/float.md](../math/float.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
