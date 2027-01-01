---
type: reference
domain: basic
granularity: family
verified: vice
summary: "Print, read keys and use disk files from BASIC V2, with the traps of INPUT and ST."
keywords: [PRINT, INPUT, GET, disk files, directory, BASIC file handling]
---

# Print, read keys and use files in BASIC
How to print, ask for input, read keys and use disk files from BASIC V2. The page also shows how to list the directory, and what can go wrong with `INPUT` and with the file status `ST`.

## facts
- `PRINT`, `INPUT` and `GET` use the screen and the keyboard. With `#` and a number they use a file instead: the one that `OPEN` has given this number.
- `OPEN` gives no error when the file is not on the disk. To find out, ask the drive through channel 15.
- `ST` is 64 after the last byte of a file. Copy it to a variable at once: `S=ST`. Every file statement changes it, and so does `PRINT`.
- The meaning of `ST`, the answers of the drive and the forms of the file name are in [../kernal/file-io.md](../kernal/file-io.md).

## lookup
| statement | does | typed | shown |
|---|---|---|---|
| `PRINT a;b` | directly after each other; numbers have a blank or `-` in front and a blank after | `PRINT 1;-1;"X";"Y"` | ` 1 -1 XY` |
| `PRINT a,b` | next column 10, 20 or 30 | `PRINT 1,-2,"X"` | ` 1        -2        X` |
| `PRINT a;` | stays on the line | `10 PRINT "A";`<br>`20 PRINT "B"` | `AB` |
| `PRINT CHR$(n)` | control characters: clear screen, colors, cursor; see [../charset/petscii.md](../charset/petscii.md) | `10 PRINT CHR$(147)"CLEAR"` | `CLEAR` |
| `INPUT ["text";]var,...` | prints the text and `?`, and waits for a line | `10 INPUT "NAME";N$`<br>`20 PRINT "HELLO "N$`<br>`RUN`<br>`ANNA` | `NAME? ANNA`<br>`HELLO ANNA` |
| `GET var` | takes a key from the keyboard buffer, or gives "" at once | `10 GET K$:IF K$="" THEN 10`<br>`20 PRINT "KEY "K$`<br>`RUN`<br>`Q` | `KEY Q` |
| `OPEN file,device,channel,"name"` | opens a file: number 1 to 255 | `10 OPEN 1,8,2,"T,S,W":PRINT#1,"ABC":CLOSE 1`<br>`20 OPEN 1,8,2,"T,S,R":INPUT#1,A$:CLOSE 1`<br>`30 PRINT A$` | `ABC` |
| `PRINT#file,...` | writes, with RETURN at the end | `10 OPEN 1,3:PRINT#1,"SCREEN":CLOSE 1` | `SCREEN` |
| `INPUT#file,var,...` | reads up to a comma or RETURN, at most 88 characters | | |
| `GET#file,var` | reads one byte; byte 0 gives "" | | |
| `CMD file` | `PRINT` and `LIST` go to the file, until `PRINT#file` | | |
| `CLOSE file` | closes the file; a written file is lost without it | | |
| `LOAD "name",8` | loads a program to the start of BASIC | | |
| `LOAD "name",8,1` | loads to the address in the file, for machine code and pictures | | |
| `SAVE "name",8` | saves the program | | |

| device | is |
|---:|---|
| 0 | keyboard |
| 1 | tape; this is what `LOAD`, `SAVE` and `OPEN` use without a number |
| 2 | RS-232 |
| 3 | screen |
| 4, 5 | printer |
| 8–11 | disk drives |

## constraints
| trap of `INPUT` | typed | shown |
|---|---|---|
| a comma or colon ends the answer | `10 INPUT A$:PRINT A$`<br>`RUN`<br>`AB: CD` | `? AB: CD`<br>`?EXTRA IGNORED`<br>`AB` |
| quotes around the answer keep them | `10 INPUT A$:PRINT A$`<br>`RUN`<br>`"AB: CD"` | `? "AB: CD"`<br>`AB: CD` |
| letters for a number: asks again | `10 INPUT A:PRINT A`<br>`RUN`<br>`X`<br>`7` | `? X`<br>`?REDO FROM START`<br>`? 7`<br>` 7` |
| too few answers: asks for more with `??` | `10 INPUT A,B:PRINT A+B`<br>`RUN`<br>`1`<br>`2` | `? 1`<br>`?? 2`<br>` 3` |
| RETURN alone: the variable keeps its value | `10 A$="OLD":INPUT A$:PRINT A$`<br>`RUN`<br>` ` | `?`<br>`OLD` |
| `GET A` with a letter stops the program; use `GET A$` | `10 GET A:GOTO 10`<br>`RUN`<br>`X` | `?SYNTAX  ERROR` |

- A comma between values in `PRINT#` writes blanks up to column 10, as on the screen. To read the values one by one later, write a real comma or RETURN between them: `PRINT#1,A","B`.
- `LOAD` in a program starts the new program from its first line and keeps the variables. A program that loads machine code therefore needs a flag: see the last example below.
- Close channel 15 last. Closing it closes all files in the drive, and writing to them afterwards fails.
- If you do not close a file after writing, it cannot be read: the drive answers 60, `WRITE FILE OPEN`.
- Writing to a file opened for reading gives no error; `ST` becomes -128.
- When you type `LOAD "name",8,1` by hand, BASIC moves the start of the variables behind what was loaded. After machine code at 49152, the next `A=1` gives `?OUT OF MEMORY  ERROR`. Type `NEW` first.

```basic
POKE 44,192:POKE 46,193:POKE 45,0:SAVE "M",8
POKE 44,8:NEW
LOAD "M",8,1
A=1
NEW
A=1:PRINT A
```

```screen
SAVING M
READY.
POKE 44,8:NEW

READY.
LOAD "M",8,1

SEARCHING FOR M
LOADING
READY.
A=1

?OUT OF MEMORY  ERROR
READY.
NEW

READY.
A=1:PRINT A
 1
```

## examples
Write a file and read it to the end:

```basic
10 OPEN 1,8,2,"DATA,S,W"
20 PRINT#1,"ONE":PRINT#1,"TWO":CLOSE 1
30 OPEN 1,8,2,"DATA,S,R"
40 INPUT#1,A$:S=ST:PRINT A$:IF S=0 THEN 40
50 CLOSE 1
```

```screen
ONE
TWO
```

Two values in one line, the second with a comma in it. `CHR$(34)` is the quote:

```basic
10 Q$=CHR$(34)
20 OPEN 1,8,2,"DATA,S,W":PRINT#1,5","Q$"A,B"Q$:CLOSE 1
30 OPEN 1,8,2,"DATA,S,R":INPUT#1,A,B$:CLOSE 1
40 PRINT A;B$
```

```screen
 5 A,B
```

Is the file there?

```basic
10 OPEN 15,8,15:INPUT#15,E,E$:REM FIRST ANSWER AFTER POWER ON
20 OPEN 1,8,2,"NOFILE,S,R":INPUT#15,E,E$
30 IF E THEN PRINT E;E$
40 CLOSE 1:CLOSE 15
```

```screen
 62 FILE NOT FOUND
```

Every byte of a file, zeros too:

```basic
10 OPEN 1,8,2,"DATA,S,W":PRINT#1,"AB"CHR$(0);:CLOSE 1
20 OPEN 1,8,2,"DATA,S,R"
30 GET#1,A$:S=ST:PRINT ASC(A$+CHR$(0));:IF S=0 THEN 30
40 CLOSE 1
```

```screen
 65  66  0
```

The directory, without losing the program in memory:

```basic
10 OPEN 1,8,0,"$":GET#1,A$,A$
20 GET#1,A$,A$,H$,L$:IF ST THEN CLOSE 1:END
30 PRINT ASC(H$+CHR$(0))+256*ASC(L$+CHR$(0));
40 GET#1,A$:IF A$<>"" THEN PRINT A$;:GOTO 40
50 PRINT:GOTO 20
```

```screen
 0 "TEST            " 01 2A
 664 BLOCKS FREE.
```

A program that loads something and goes on. The variable `N` says whether the loading has been done:

```basic
10 IF N=0 THEN SAVE "P",8:N=1:PRINT "LOADING":LOAD "P",8
20 PRINT "LOADED"
```

```screen
LOADING
LOADED
```

## verification
- Covers: every row with a `typed` cell and every listing, typed into a C64 in VICE 3.11 with an emulated 1541 and an empty disk by `scripts/test-basic.ps1`.
- A copy where the answer `AB: CD` is kept fails the test, as it should.

## links
- file errors: [errors.md](errors.md)
- loading and saving from assembly: [../tasks/load-save-file.md](../tasks/load-save-file.md)
- the keyboard: [../tasks/read-keyboard.md](../tasks/read-keyboard.md)

## sources
- file status and drive answers: [../kernal/file-io.md](../kernal/file-io.md)
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
