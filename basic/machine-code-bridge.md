---
type: reference
domain: basic
granularity: bridge
verified: vice
summary: "Run machine code from BASIC with SYS and USR: registers, parameters, and where code is safe."
keywords: [SYS, USR, DATA loader, BASIC to ML, register passing, hybrid program]
---

# Call machine code from BASIC
How to run machine code from BASIC with `SYS` and `USR`, give it values and get the results back. The page also lists the places in memory where your code is safe.

## facts
- `SYS addr` runs machine code until its `RTS`. The code may change A, X, Y and the flags.
- Before the call, `SYS` takes A, X, Y and the flags from addresses 780 to 783. Afterwards it puts them back there.
- `USR(x)` runs the code whose address is in 785 and 786. The code finds x in `FAC`, BASIC's register for floats. What is in `FAC` at the `RTS` is the answer.
- `USR` is only useful for calculations. For everything else `SYS` is easier.

## lookup
| decimal | hex | holds |
|---:|---:|---|
| 780 | `$030C` | A for `SYS` |
| 781 | `$030D` | X |
| 782 | `$030E` | Y |
| 783 | `$030F` | flags; bit 0 is carry |
| 785, 786 | `$0311` | address for `USR`, low byte first |
| 55, 56 | `$37` | end of BASIC's memory, low byte first |

| place for code | bytes | good until |
|---|---:|---|
| 828–1019, `$033C` | 192 | the tape is used |
| 49152–53247, `$C000` | 4096 | nothing in BASIC touches it |
| 40960–49151, `$A000`, under BASIC | | cannot be run from BASIC: the ROM is there. `POKE` writes to the RAM, `PEEK` reads the ROM |
| the end of BASIC's memory, after lowering 55 and 56 | as many as you take | |

## constraints
- After `POKE 56`, use `CLR` before you set any variable.
- Numbers in `DATA` can only be decimal.
- Add the `DATA` bytes up and compare the sum. One wrong number can stop the C64.
- Code that changes `$01`, or the zero page below `$90`, must put it back before `RTS`. You can use `$02` and `$FB`–`$FE` freely.
- When a program uses `LOAD` to get machine code, the program starts again: see [io.md](io.md).

## examples
`LDA #0`, `STA $D020`, `STA $D021`, `RTS`: black screen, with a sum to check the numbers:

```basic
10 FOR I=49152 TO 49160:READ A:POKE I,A:S=S+A:NEXT
20 IF S<>1028 THEN PRINT "ERROR IN DATA":END
30 SYS 49152:PRINT PEEK(53280) AND 15
40 DATA 169,0,141,32,208,141,33,208,96
```

```screen
 0
```

Registers in and out. The code is `INX`, `INY`, `LDA #7`, `RTS`:

```basic
10 FOR I=828 TO 832:READ A:POKE I,A:NEXT
20 POKE 781,2:POKE 782,3:SYS 828
30 PRINT PEEK(780);PEEK(781);PEEK(782)
40 DATA 232,200,169,7,96
```

```screen
 7  3  4
```

The KERNAL's `PLOT`, `$FFF0`, puts the cursor in row 10, column 5. Carry must be clear:

```basic
5 PRINT CHR$(147)
10 POKE 783,0:POKE 781,10:POKE 782,5
15 SYS 65520
20 PRINT "HERE"
30 PRINT PEEK(211);PEEK(214)
```

```screen
     HERE
 0  11
```

`USR` that changes the sign: `JMP $BFB4`, a routine in the BASIC ROM, see [../math/float.md](../math/float.md):

```basic
10 POKE 828,76:POKE 829,180:POKE 830,191
20 POKE 785,60:POKE 786,3
30 PRINT USR(3.5)
```

```screen
-3.5
```

Takes 8 KB from the end of BASIC's memory. The code can then start at 32768:

```basic
10 POKE 55,0:POKE 56,128:CLR
20 PRINT PEEK(55)+256*PEEK(56)
```

```screen
 32768
```

## verification
- Covers: every listing, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`.
- A copy where the sum is 1027 fails the test, as it should.

## links
- `10 SYS 2061` in front of a machine code program: [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md)
- KERNAL routines and their registers: [../kernal/registers.md](../kernal/registers.md)
- the memory map: [../memory/map.md](../memory/map.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
