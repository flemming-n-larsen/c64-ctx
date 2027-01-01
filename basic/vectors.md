---
type: reference
domain: basic
granularity: lookup
verified: source
summary: "BASIC's pointers in zero page and the six vectors that let machine code extend it."
keywords: [BASIC vectors, interpreter hooks, workspace pointers, wedge, new commands]
---

# BASIC's vectors and pointers
BASIC jumps through six addresses in RAM that your machine code can change, for example to add new commands or to see errors. Its pointers in zero page tell where the program, the variables and the text are.

## facts
- At important points, BASIC jumps through one of six vectors: addresses in RAM, from `$0300`. Machine code can put its own address there, do its work, and go on to the old address.
- To make new commands, use `IGONE` (run a statement). If they are to have tokens, use `ICRNCH` and `IQPLOP` too.

## lookup — vectors
| address | symbol | goes to | used for |
|---:|---|---:|---|
| `$0300` | `IERROR` | `$E38B` | error message; X = number, see [errors.md](errors.md); bit 7 set means only `READY.` |
| `$0302` | `IMAIN` | `$A483` | wait for a line and do it |
| `$0304` | `ICRNCH` | `$A57C` | turn the line into tokens |
| `$0306` | `IQPLOP` | `$A71A` | print a token in `LIST` |
| `$0308` | `IGONE` | `$A7E4` | run the next statement |
| `$030A` | `IEVAL` | `$AE86` | get one value of an expression |

## lookup — pointers
Low byte first. The start values are those after power on.

| address | decimal | symbol | points to | start |
|---:|---:|---|---|---:|
| `$002B` | 43 | `TXTTAB` | start of the program | `$0801` |
| `$002D` | 45 | `VARTAB` | start of the variables, behind the program | `$0803` |
| `$002F` | 47 | `ARYTAB` | start of the arrays | `$0803` |
| `$0031` | 49 | `STREND` | end of the arrays | `$0803` |
| `$0033` | 51 | `FRETOP` | the lowest text at the top of memory | `$A000` |
| `$0037` | 55 | `MEMSIZ` | end of BASIC's memory | `$A000` |
| `$0039` | 57 | `CURLIN` | number of the line that runs; high byte `$FF` = none | |
| `$003B` | 59 | `OLDLIN` | line number for `CONT` | |
| `$003D` | 61 | `OLDTXT` | place in the program for `CONT`; high byte 0 = not possible | |
| `$003F` | 63 | `DATLIN` | line number of the `DATA` being read | |
| `$0041` | 65 | `DATPTR` | next `DATA` item | |
| `$007A` | 122 | `TXTPTR` | next byte of the program, used by `CHRGET` | |

`CHRGET` at `$0073` is a small routine in RAM. It moves `TXTPTR` on and gives the next byte that is not a blank. Carry is clear for a digit, and the zero flag is set at the end of a statement. `CHRGOT` at `$0079` gives the same byte again.

## constraints
- If a machine code program has loaded more data behind itself, set `VARTAB` to the end of it and call `CLR`. Otherwise variables overwrite the data.
- RUN/STOP + RESTORE sets the vectors again. This removes a wedge, which is your own code hooked into `$0300`–`$030B`.
- `PRINT FRE(0)` is `FRETOP` - `STREND`, after the text has been cleared up.

## examples
The pointers after power on. The program itself has moved the variables:

```basic
FOR I=43 TO 55 STEP 2:PRINT PEEK(I)+256*PEEK(I+1);:NEXT
```

```screen
 2049  2051  2058  2058  40960  0  40960
```

A routine that keeps the number of the last error in address 2. It is `STX $02`, `JMP $E38B`:

```basic
10 FOR I=828 TO 832:READ A:POKE I,A:NEXT
20 POKE 768,60:POKE 769,3:PRINT 1/0
30 DATA 134,2,76,139,227
RUN
PRINT PEEK(2)
```

```screen
?DIVISION BY ZERO  ERROR IN 20
READY.
PRINT PEEK(2)
 20
```

## verification
- Covers: addresses and names, and the start addresses of the vectors. `scripts/test-sources.ps1` compares the addresses and names with c64ref, and the start addresses with the ROM's own table at `$E447`.
- `scripts/test-basic.ps1` read the start values of the pointers and the examples from a C64 in VICE 3.11.
- A copy where `$0308` goes to `$A7AE` fails the test, as it should.

## links
- the routines behind the vectors: [routines.md](routines.md)
- KERNAL vectors and other names: [../memory/symbols.md](../memory/symbols.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm) and [c64mem](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem)
