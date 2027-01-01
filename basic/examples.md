---
type: reference
domain: basic
granularity: examples
verified: vice
summary: "Complete small BASIC V2 programs: keys, a menu, DATA loaders, a guessing game, hex dump."
keywords: [BASIC examples, runnable listings, sample programs, GET keypress]
---

# Small BASIC programs
Complete programs to type in: reading keys, a menu, setting colors, a guessing game, a hex dump and sorting. Each one is shown with what it puts on the screen.

## facts
- You can type every program as it stands, in the normal character set after power on.
- There are more examples on the page of each subject: files and directory in [io.md](io.md), colors, sprites and sound in [graphics-sound.md](graphics-sound.md), machine code in [machine-code-bridge.md](machine-code-bridge.md).

## examples
Shows the code of every key, until Q. Typed here: A, 1, Q.

```basic
10 GET A$:IF A$="" THEN 10
20 IF A$="Q" THEN PRINT "BYE":END
30 PRINT "KEY "A$" CODE"ASC(A$)
40 GOTO 10
RUN
A1Q
```

```screen
KEY A CODE 65
KEY 1 CODE 49
BYE
```

A menu. It ignores every key except 1 to 3. Typed here: 7, 2.

```basic
10 PRINT "1 PLAY":PRINT "2 SCORES":PRINT "3 END"
20 GET A$:A=VAL(A$):IF A<1 OR A>3 THEN 20
30 ON A GOSUB 100,200,300
40 END
100 PRINT "PLAYING":RETURN
200 PRINT "THE SCORES":RETURN
300 PRINT "GOOD BYE":RETURN
RUN
72
```

```screen
1 PLAY
2 SCORES
3 END
THE SCORES
```

Asks for a number and sets the border and background to that color. The program writes the color into a small machine code routine. Typed here: 5.

```basic
10 FOR I=49152 TO 49160:READ A:POKE I,A:NEXT
20 DATA 169,0,141,32,208,141,33,208,96
30 INPUT "COLOR (0-15)";C
40 IF C<0 OR C>15 THEN 30
50 POKE 49153,C:SYS 49152
60 PRINT PEEK(53280) AND 15;PEEK(53281) AND 15
RUN
5
```

```screen
COLOR (0-15)? 5
 5  5
```

Guess a number. `RND(-7)` makes the same number every time, which the test needs. In a game, use `X=RND(-RND(0))`. Typed here: 50, 10, 46.

```basic
10 X=RND(-7):N=INT(RND(1)*100)+1
20 INPUT "YOUR GUESS";G:T=T+1
30 IF G<N THEN PRINT "MORE":GOTO 20
40 IF G>N THEN PRINT "LESS":GOTO 20
50 PRINT "RIGHT AFTER"T"GUESSES"
RUN
50
10
46
```

```screen
YOUR GUESS? 50
LESS
YOUR GUESS? 10
MORE
YOUR GUESS? 46
RIGHT AFTER 3 GUESSES
```

Memory in hexadecimal. The first 16 bytes of the program itself:

```basic
10 H$="0123456789ABCDEF":FOR A=2049 TO 2064
20 X=PEEK(A):GOSUB 100:NEXT:END
100 PRINT MID$(H$,X/16+1,1)MID$(H$,(X AND 15)+1,1)" ";
110 IF (A AND 7)=0 THEN PRINT
120 RETURN
```

```screen
2B 08 0A 00 48 24 B2 22
30 31 32 33 34 35 36 37
```

Sorting names:

```basic
10 N=4:DIM A$(N):FOR I=1 TO N:READ A$(I):NEXT
20 FOR I=1 TO N-1:FOR J=I+1 TO N
30 IF A$(J)<A$(I) THEN T$=A$(I):A$(I)=A$(J):A$(J)=T$
40 NEXT J,I
50 FOR I=1 TO N:PRINT A$(I):NEXT
60 DATA VIC,SID,CIA,CPU
```

```screen
CIA
CPU
SID
VIC
```

## verification
- Covers: every program, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`, with the answers after `RUN`.
- A copy where the names come in another order fails the test, as it should.

## links
- the keyboard: [../tasks/read-keyboard.md](../tasks/read-keyboard.md)

## sources
- the statements used: [keywords.md](keywords.md), [functions.md](functions.md)
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
