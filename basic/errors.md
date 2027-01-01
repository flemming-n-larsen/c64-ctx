---
type: reference
domain: basic
granularity: lookup
verified: vice
summary: "All BASIC V2 error messages with their numbers, causes and a line that gives each one."
keywords: [BASIC errors, error messages, SYNTAX ERROR, ILLEGAL QUANTITY, on error]
---

# BASIC error messages
Every error message of BASIC V2, and what causes it. For all but `LOAD` there is a line you can type to get it. Look up the message on your screen here. The limits of the stack are further down.

## facts
- BASIC prints `?`, the message, two blanks and `ERROR`. In a program it adds `IN` and the line number.
- An error stops the program, but the variables stay.
- Errors 1 to 9 come from the KERNAL and have the same numbers there. The rest are BASIC's own.
- A BASIC V2 program cannot catch an error. Machine code can see it first: see [vectors.md](vectors.md).
- When a line has several statements, the message does not say what is wrong in it. Look for the cause in the whole line.

## lookup
| code | message | comes when | typed | shown |
|---:|---|---|---|---|
| 1 | `TOO MANY FILES` | 10 files are open | `10 FOR I=1 TO 11:OPEN I,3:NEXT` | `?TOO MANY FILES  ERROR IN 10` |
| 2 | `FILE OPEN` | the number is used by an open file | `OPEN 1,3:OPEN 1,3` | `?FILE OPEN  ERROR` |
| 3 | `FILE NOT OPEN` | no file has this number. `CLOSE` does not mind | `PRINT#5` | `?FILE NOT OPEN  ERROR` |
| 4 | `FILE NOT FOUND` | `LOAD` or `VERIFY` of a file that is not there. `OPEN` says nothing, see [io.md](io.md) | `LOAD "X",8` | `SEARCHING FOR X`<br>`?FILE NOT FOUND  ERROR` |
| 5 | `DEVICE NOT PRESENT` | nobody answers | `LOAD "X",9` | `SEARCHING FOR X`<br>`?DEVICE NOT PRESENT  ERROR` |
| 6 | `NOT INPUT FILE` | `OPEN` with file number 0, or reading from a tape file opened for writing | `OPEN 0,3` | `?NOT INPUT FILE  ERROR` |
| 7 | `NOT OUTPUT FILE` | writing to the keyboard or to a tape file opened for reading. A disk file gives no error, only `ST` | `OPEN 1,0:PRINT#1` | `?NOT OUTPUT FILE  ERROR` |
| 8 | `MISSING FILE NAME` | `LOAD` or `SAVE` on disk without a name | `LOAD "",8` | `?MISSING FILE NAME  ERROR` |
| 9 | `ILLEGAL DEVICE NUMBER` | `LOAD` or `SAVE` with keyboard, RS-232 or screen | `LOAD "X",3` | `?ILLEGAL DEVICE NUMBER  ERROR` |
| 10 | `NEXT WITHOUT FOR` | no open loop, or the loops are crossed | `10 FOR I=1 TO 2:FOR J=1 TO 2:NEXT I:NEXT J` | `?NEXT WITHOUT FOR  ERROR IN 10` |
| 11 | `SYNTAX` | the line cannot be read; also a letter for `GET A` | `PRINT STOP` | `?SYNTAX  ERROR` |
| | | wrong `DATA` is reported in the line of the `DATA` | `10 READ A`<br>`20 DATA X` | `?SYNTAX  ERROR IN 20` |
| 12 | `RETURN WITHOUT GOSUB` | often because the program ran on into the subroutine | `RETURN` | `?RETURN WITHOUT GOSUB  ERROR` |
| 13 | `OUT OF DATA` | `READ` after the last item | `READ A` | `?OUT OF DATA  ERROR` |
| 14 | `ILLEGAL QUANTITY` | a number outside the limits | `POKE 53280,256` | `?ILLEGAL QUANTITY  ERROR` |
| 15 | `OVERFLOW` | more than 1.70141183E+38 | `PRINT 1E39` | `?OVERFLOW  ERROR` |
| 16 | `OUT OF MEMORY` | no room for an array | `DIM A(200,200)` | `?OUT OF MEMORY  ERROR` |
| | | the stack is full: too many `GOSUB`, `FOR` or brackets | `10 GOSUB 10` | `?OUT OF MEMORY  ERROR IN 10` |
| 17 | `UNDEF'D STATEMENT` | the line is not there | `GOTO 10` | `?UNDEF'D STATEMENT  ERROR` |
| 18 | `BAD SUBSCRIPT` | the index is above the `DIM`, above 10 without one, or there is a wrong number of them | `A(11)=1` | `?BAD SUBSCRIPT  ERROR` |
| 19 | `REDIM'D ARRAY` | the array is there already, perhaps because it was used before the `DIM` | `A(1)=1:DIM A(20)` | `?REDIM'D ARRAY  ERROR` |
| 20 | `DIVISION BY ZERO` | | `PRINT 1/0` | `?DIVISION BY ZERO  ERROR` |
| 21 | `ILLEGAL DIRECT` | `INPUT`, `INPUT#`, `GET`, `GET#` or `DEF` without a line number | `INPUT A` | `?ILLEGAL DIRECT  ERROR` |
| 22 | `TYPE MISMATCH` | text where a number belongs, or the other way round | `A$=5` | `?TYPE MISMATCH  ERROR` |
| 23 | `STRING TOO LONG` | more than 255 characters | `10 A$="A":FOR I=1 TO 8:A$=A$+A$:NEXT` | `?STRING TOO LONG  ERROR IN 10` |
| 24 | `FILE DATA` | `INPUT#` reads text into a number | `10 OPEN 1,8,2,"T,S,W":PRINT#1,"X":CLOSE 1`<br>`20 OPEN 1,8,2,"T,S,R":INPUT#1,A` | `?FILE DATA  ERROR IN 20` |
| 25 | `FORMULA TOO COMPLEX` | more than three pieces of text wait in brackets | `PRINT "A"+("B"+("C"+"D"))` | `?FORMULA TOO COMPLEX  ERROR` |
| 26 | `CAN'T CONTINUE` | `CONT` after an error or a changed line | `CONT` | `?CAN'T CONTINUE  ERROR` |
| 27 | `UNDEF'D FUNCTION` | `FN` before its `DEF` has run | `PRINT FNA(1)` | `?UNDEF'D FUNCTION  ERROR` |
| 28 | `VERIFY` | the file is not the same as memory | `10 REM A`<br>`SAVE "X",8`<br>`10 REM B`<br>`VERIFY "X",8` | `SAVING X`<br>`READY.`<br>`10 REM B`<br>`VERIFY "X",8`<br>` `<br>`SEARCHING FOR X`<br>`VERIFYING`<br>`?VERIFY  ERROR` |
| 29 | `LOAD` | reading failed, or the program is too large for the memory | | |
| 30 | `BREAK` | the STOP key or `STOP`; not an error | `STOP` | `BREAK` |

## constraints
| limit of the stack | typed | shown |
|---|---|---|
| 23 `GOSUB`s inside each other | `10 GOSUB 20`<br>`20 N=N+1:POKE 2,N:GOSUB 20`<br>`RUN`<br>`PRINT PEEK(2)` | `?OUT OF MEMORY  ERROR IN 20`<br>`READY.`<br>`PRINT PEEK(2)`<br>` 23` |
| 9 brackets with something to add in front of each; brackets alone do not count | `PRINT 1+(2+(3+(4+(5+(6+(7+(8+(9+(10+11)))))))))` | ` 66` |
| | `PRINT 1+(2+(3+(4+(5+(6+(7+(8+(9+(10+(11+12))))))))))` | `?OUT OF MEMORY  ERROR` |

The limit is 9 `FOR` loops inside each other. With a tenth one open, nothing can be calculated:

```basic
10 FOR A=1 TO 2:FOR B=1 TO 2:FOR C=1 TO 2:FOR D=1 TO 2:FOR E=1 TO 2
20 FOR F=1 TO 2:FOR G=1 TO 2:FOR H=1 TO 2:FOR I=1 TO 2:PRINT "9"
30 FOR J=1 TO 2:PRINT "10"
```

```screen
9

?OUT OF MEMORY  ERROR IN 30
```

## verification
- Covers: every row with a `typed` cell, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`. `scripts/test-sources.ps1` compares every number and message with the table in the ROM at `$A328`.
- A copy where `A(11)=1` gives `REDIM'D ARRAY` fails the test, as it should.

## links
- KERNAL error numbers: [../kernal/file-io.md](../kernal/file-io.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
