---
type: reference
domain: basic
granularity: concept
verified: vice
summary: "How a BASIC program lies in memory, how lines are typed, and what makes BASIC faster."
keywords: [program structure, line links, tokenized storage, BASIC speed, line numbers]
---

# BASIC programs in memory, and their speed
How BASIC keeps the lines that you type, and how many milliseconds common statements take. Use the times to make a slow program faster.

## facts
- BASIC stores a line that has a number in front. A line without one runs at once.
- Line numbers go from 0 to 63999. Blanks in the number are skipped: `10 1A=5` becomes line 101.
- The screen editor takes 80 characters per line, two rows of the screen. The rest is lost without a message.
- To remove a line, type its number alone. Changing any line clears all variables.
- `RUN` and `CLR` clear the variables. `NEW` clears the program too. See [keywords.md](keywords.md).

## lookup
| bytes | a line in memory |
|---|---|
| 2 | address of the next line, low byte first |
| 2 | line number, low byte first |
| 1 or more | the statements, with [tokens](tokens.md) |
| 1 | 0, the end of the line |

- The byte before the program, `$0800`, must be 0, or `RUN` gives a syntax error. The first line starts at `$0801`.
- After the last line there are two zeros in place of an address.

```basic
10 REM A
20 FOR I=2048 TO 2062:PRINT PEEK(I);:NEXT
```

```screen
 0  9  8  10  0  143  32  65  0  39  8
20  0  129  32
```

If `$0800` is not 0:

```basic
10 PRINT 1
POKE 2048,1
RUN
```

```screen
?SYNTAX  ERROR
```

Blanks in a line number:

```basic
10 1A=5
LIST
```

```screen
101 A=5
```

## speed
The times were measured in VICE on a PAL C64 with the display on. The loop itself, `FOR I=1 TO 1000:NEXT`, takes 1.0 ms per round, and this has been subtracted. The times vary by about 0.1 ms with the place of the variables.

| statement | ms |
|---|---:|
| `A=.` (a point alone is 0) | 1.2 |
| `A=K` | 1.5 |
| `A=0` | 1.8 |
| `A%=K%` | 1.8 |
| `A=1234` | 5.3 |
| `A=K*K` | 3.8 |
| `A=K/K` | 4.1 |
| `POKE P,0` | 2.6 |
| `POKE 1024,0` | 6.7 |
| `A=PEEK(1024)` | 6.7 |
| `A=SIN(1)` | 29 |
| `GOSUB` and `RETURN` | 1.9 |

- BASIC reads a number in the program digit by digit every time. Put numbers in variables before the loop: `POKE P,0` is more than twice as fast as `POKE 1024,0`.
- `NEXT` without a name is faster: `NEXT I` costs 0.35 ms more.
- `GOTO` and `GOSUB` to an earlier line search from the first line. Put subroutines that you use often at the beginning.
- Filling the screen with `POKE` takes 9 seconds; `PRINT CHR$(147)` clears it in 0.05. Anything that happens in every frame needs [machine code](machine-code-bridge.md).

The same four loops as one program. It prints the time for 1000 rounds in 60ths of a second, first for the empty loop:

```basic cycles=18000000
10 P=1024:K=1234
20 T=TI:FOR I=1 TO 1000:NEXT:PRINT TI-T
30 T=TI:FOR I=1 TO 1000:A=1234:NEXT:PRINT TI-T
40 T=TI:FOR I=1 TO 1000:A=K:NEXT:PRINT TI-T
50 T=TI:FOR I=1 TO 1000:POKE 1024,0:NEXT:PRINT TI-T
60 T=TI:FOR I=1 TO 1000:POKE P,0:NEXT:PRINT TI-T
```

```screen
 62
 384
 148
 461
 218
```

## verification
- Covers: every listing, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`. The other times in the table were measured the same way, with `TI` around 1000 rounds.
- A copy with line number 102 fails the test, as it should.

## links
- where the program, variables and text end: [vectors.md](vectors.md)
- variables in memory: [variables.md](variables.md)
- the line `10 SYS 2061` in front of machine code: [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
