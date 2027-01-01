---
type: reference
domain: basic
granularity: family
verified: vice
summary: "Every BASIC V2 statement and operator: syntax, an example, and what the C64 answers."
keywords: [BASIC keywords, statements, commands, operator precedence, flow control]
---

# BASIC statements and operators
Every statement and operator of BASIC V2: how to write it, what it does, and an example with the answer of the C64. The order in which operators are calculated is here too.

## facts
- A statement ends at `:` or at the end of the line.
- You can use every command in a program too, but `LIST` and `NEW` then end the program.
- True is -1 and false is 0. `NOT`, `AND` and `OR` work on all 16 bits, so they also serve as logic.
- A `FOR` loop tests for its end at `NEXT`, so it always runs at least once.
- `GOTO`, `GOSUB` and `THEN` take a line number, but no variable: `GOTO A` is read as `GOTO 0`.
- `RESTORE` takes nothing: `RESTORE 10` is a syntax error.
- Functions are in [functions.md](functions.md), and `PRINT`, `INPUT`, `GET` and the file statements in [io.md](io.md). Byte values and short forms are in [tokens.md](tokens.md).

## lookup
The last two columns show what is typed and what the screen shows then. You can leave out the parts in square brackets.

| statement | does | typed | shown |
|---|---|---|---|
| `[LET] var=expr` | sets a variable | `10 LET A=5:B=6:PRINT A;B` | ` 5  6` |
| `GOTO line` | goes on at a line | `10 GOTO 30`<br>`20 PRINT 20`<br>`30 PRINT 30` | ` 30` |
| `GO TO line` | the same | `10 GO TO 30`<br>`20 PRINT 20`<br>`30 PRINT 30` | ` 30` |
| `GOSUB line`, `RETURN` | calls a subroutine, comes back | `10 X=5:PRINT X;:GOSUB 100:PRINT X:END`<br>`100 X=6:RETURN` | ` 5  6` |
| `IF expr THEN line` | jumps if the value is not 0 | `10 IF 1 THEN 30`<br>`20 PRINT 20`<br>`30 PRINT 30` | ` 30` |
| `IF expr GOTO line` | the same | `10 IF 1 GOTO 30`<br>`20 PRINT 20`<br>`30 PRINT 30` | ` 30` |
| `IF expr THEN statements` | runs the rest of the line, or skips all of it | `10 IF 0 THEN PRINT 1:PRINT 2`<br>`20 IF 1 THEN PRINT 3:PRINT 4` | ` 3`<br>` 4` |
| `ON expr GOTO line,...` | takes line number 1, 2, 3 ... of the list; none if there is no such one | `10 ON 2 GOTO 20,30`<br>`20 PRINT 20`<br>`30 ON 5 GOTO 20:PRINT 30` | ` 30` |
| `ON expr GOSUB line,...` | the same with a subroutine | `10 ON 1 GOSUB 20:PRINT "B":END`<br>`20 PRINT "A":RETURN` | `A`<br>`B` |
| `FOR var=a TO b [STEP c]`, `NEXT [var,...]` | loop; afterwards the variable is one step past the end | `10 FOR I=3 TO 1 STEP -1:PRINT I;:NEXT:PRINT I` | ` 3  2  1  0` |
| | `NEXT J,I` ends two loops | `10 FOR I=1 TO 2:FOR J=1 TO 2`<br>`20 PRINT I;J:NEXT J,I` | ` 1  1`<br>` 1  2`<br>` 2  1`<br>` 2  2` |
| | runs once even if the end is passed | `10 FOR I=1 TO 0:PRINT I:NEXT` | ` 1` |
| `DATA`, `READ var,...`, `RESTORE` | constants in the program; `RESTORE` starts over from the first | `10 READ A:RESTORE:READ B:PRINT A;B`<br>`20 DATA 4,5` | ` 4  4` |
| | text needs quotes only for `,`, `:` and leading blanks; an empty item is 0 or "" | `10 READ A$,B,C$:PRINT "("A$")"B;C$`<br>`20 DATA HELLO WORLD,,"A,B"` | `(HELLO WORLD) 0 A,B` |
| `DIM var(n,...)` | makes an array, see [variables.md](variables.md) | `10 N=5:DIM A$(N):A$(5)="X":PRINT A$(5)` | `X` |
| `DEF FN name(var)=expr` | makes a function of one number; the variable outside keeps its value | `10 DEF FN A(X)=X*2`<br>`20 X=5:PRINT FN A(3);X` | ` 6  5` |
| `POKE addr,byte` | writes to memory | `10 POKE 2,7:PRINT PEEK(2)` | ` 7` |
| `WAIT addr,mask[,flip]` | waits until `(PEEK(addr) XOR flip) AND mask` is not 0 | `10 WAIT 197,64:PRINT "NO KEY"` | `NO KEY` |
| `SYS addr` | calls machine code, see [machine-code-bridge.md](machine-code-bridge.md) | `10 POKE 828,96:SYS 828:PRINT "BACK"` | `BACK` |
| `REM text` | a comment to the end of the line, `:` included | `10 PRINT 1:REM X:PRINT 2` | ` 1` |
| `END` | ends the program | `10 PRINT "A":END:PRINT "B"` | `A` |
| `STOP`, `CONT` | stops; `CONT` goes on | `10 PRINT 1:STOP`<br>`20 PRINT 2`<br>`RUN`<br>`CONT` | ` 1`<br>` `<br>`BREAK IN 10`<br>`READY.`<br>`CONT`<br>` 2` |
| `RUN [line]` | clears the variables and starts | `10 PRINT "A":GOTO 30`<br>`20 PRINT "B"`<br>`30 END`<br>`RUN 20` | `B` |
| `CLR` | clears variables, arrays, `GOSUB` and `FOR` | `10 A=5:CLR:PRINT A` | ` 0` |
| `LIST [line][-][line]` | shows the program | `10 PRINT 1`<br>`20 PRINT 2`<br>`30 PRINT 3`<br>`LIST 20-` | `20 PRINT 2`<br>`30 PRINT 3` |
| `NEW` | removes the program | `10 PRINT 1:NEW:PRINT 2` | ` 1` |
| `LOAD`, `SAVE`, `VERIFY` `["name"[,device[,channel]]]` | files, see [io.md](io.md) | `SAVE "X",8:VERIFY "X",8` | `SAVING X`<br>`SEARCHING FOR X`<br>`VERIFYING`<br>`OK` |

### operators
The operators at the top are calculated first. Operators in one row are done from left to right.

| operator | does | typed | shown |
|---|---|---|---|
| `{up}` (up arrow) | power | `PRINT 2{up}3{up}2;2*3{up}2` | ` 64  18` |
| `-` before a number | changes the sign, after the power | `PRINT -3{up}2;(-3){up}2;2{up}-1` | `-9  9  .5` |
| `*` `/` | | `PRINT 6/2*3;3*-2` | ` 9 -6` |
| `+` `-` | `+` also joins text | `PRINT 1+2*3;"A"+"B"` | ` 7 AB` |
| `<` `=` `>` `<=` `>=` `<>` | -1 or 0; text is compared like in a dictionary | `PRINT 1=1;1=2;"AB">"A";"10"<"9"` | `-1  0 -1 -1` |
| `NOT` | flips 16 bits | `PRINT NOT 0;NOT 5;NOT 1=2` | `-1 -6 -1` |
| `AND` | | `PRINT 10 AND 6;255 AND NOT 15` | ` 2  240` |
| `OR` | | `PRINT 10 OR 6;1 OR 2 AND 0` | ` 14  1` |

## constraints
- `A<B<3` is not "between": the first answer, -1 or 0, is compared with 3. Write `A<B AND B<3`.
- `AND`, `OR` and `NOT` take -32768 to 32767. `PRINT 32768 AND 1` gives `?ILLEGAL QUANTITY  ERROR`.
- There is no `ELSE`, and no exclusive or.
- A loop variable must be a float: `FOR I%` is a syntax error.
- At most 9 `FOR` loops or 23 `GOSUB`s can be open at once; they share the stack. See [errors.md](errors.md), `OUT OF MEMORY`.
- To leave a loop early, set the variable to its last value. Do not use `GOTO`: an open `FOR` keeps its place on the stack.
- `CONT` is impossible after you change a line, and after any error.
- Variables survive an error and a stop. To start again with them, type `GOTO line`.

## examples
Steps with fractions are not exact: this loop runs 10 times, not 11, because the sum has become a little more than 1.

```basic
10 FOR I=0 TO 1 STEP .1:N=N+1:NEXT
20 PRINT N
```

```screen
 10
```

Leaving a loop early:

```basic
10 FOR I=1 TO 100
20 IF I*I>50 THEN F=I:I=100
30 NEXT:PRINT F
```

```screen
 8
```

Starting again with the variables kept:

```basic
10 A=5
20 PRINT A
RUN
A=7
GOTO 20
```

```screen
 5

READY.
A=7

READY.
GOTO 20
 7
```

## verification
- Covers: every row with a `typed` cell and every listing. `scripts/test-basic.ps1` types them into a C64 in VICE 3.11 and compares the screen.
- A copy where `NOT 5` gives -5 fails the test, as it should.

## links
- errors: [errors.md](errors.md)
- line layout in memory: [program-structure.md](program-structure.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
