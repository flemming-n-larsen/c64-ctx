---
type: reference
domain: basic
granularity: lookup
verified: source
summary: "BASIC ROM addresses: every statement and function, and routines for your own commands."
keywords: [BASIC routines, ROM entry points, interpreter routines, print number, SYS parameters]
---

## facts
- The BASIC ROM is at `$A000`–`$BFFF` and goes on at `$E000`–`$E4FF`. It can only be called when it is switched on, see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- Code started with `SYS` can read its own parameters: `SYS 49152,X,5` needs `CHKCOM` and `GETBYT` for each one.
- The routines use the zero page below `$90`. An error does not return to your code.

## lookup — own commands
Names are those of Microsoft's source.

| name | address | does | registers and answer |
|---|---:|---|---|
| `ERROR` | `$A437` | prints error number X and returns to direct mode | X = number |
| `INLIN` | `$A560` | reads a line from the screen editor | answer at `$0200`, ends with 0 |
| `FNDLIN` | `$A613` | looks for the line with the number in `$14/$15` | carry set: found; address in `$5F/$60` |
| `LNKPRG` | `$A533` | makes the line addresses anew |  |
| `SCRATH` | `$A642` | `NEW`; the entry behind its test is `$A644` |  |
| `CLEARC` | `$A663` | `CLR` |  |
| `STXTPT` | `$A68E` | sets `TXTPTR` to the start of the program |  |
| `NEWSTT` | `$A7AE` | runs statements from `TXTPTR`; after `$A663` and `$A68E` this is `RUN` |  |
| `LINGET` | `$A96B` | reads a line number at `TXTPTR`, first digit in A | number in `$14/$15` |
| `STROUT` | `$AB1E` | prints text that ends with 0 | A = low, Y = high byte of the address |
| `FRMNUM` | `$AD8A` | calculates a number from the program | in `FAC` |
| `FRMEVL` | `$AD9E` | calculates any expression | `FAC`, or address of text in `$64/$65`; `$0D` = `$FF` for text |
| `CHKCLS` | `$AEF7` | next character must be `)`, or `SYNTAX ERROR` |  |
| `CHKOPN` | `$AEFA` | next character must be `(` |  |
| `CHKCOM` | `$AEFD` | next character must be a comma |  |
| `SNERR` | `$AF08` | gives `SYNTAX ERROR` |  |
| `PTRGET` | `$B08B` | finds or makes the variable at `TXTPTR` | address in A (low), Y (high), and `$47/$48` |
| `FCERR` | `$B248` | gives `ILLEGAL QUANTITY ERROR` |  |
| `FRESTR` | `$B6A3` | takes the text that `FRMEVL` found | A = length, address in `$22/$23` |
| `GETBYT` | `$B79E` | calculates a number from 0 to 255 | in X |
| `GETNUM` | `$B7EB` | calculates `address,byte`, as for `POKE` | address in `$14/$15`, byte in X |
| `GETADR` | `$B7F7` | `FAC` to a whole number from 0 to 65535 | in `$14/$15` |
| `LINPRT` | `$BDCD` | prints a whole number from 0 to 65535 | A = high, X = low byte |

Floating point routines, tested and with cycles, are in [../math/float.md](../math/float.md). Short routines that save bytes are in [../optimization/sizecoding.md](../optimization/sizecoding.md).

## lookup — statements
| keyword | address | keyword | address | keyword | address |
|---|---:|---|---:|---|---:|
| `END` | `$A831` | `RESTORE` | `$A81D` | `PRINT#` | `$AA80` |
| `FOR` | `$A742` | `GOSUB` | `$A883` | `PRINT` | `$AAA0` |
| `NEXT` | `$AD1E` | `RETURN` | `$A8D2` | `CONT` | `$A857` |
| `DATA` | `$A8F8` | `REM` | `$A93B` | `LIST` | `$A69C` |
| `INPUT#` | `$ABA5` | `STOP` | `$A82F` | `CLR` | `$A65E` |
| `INPUT` | `$ABBF` | `ON` | `$A94B` | `CMD` | `$AA86` |
| `DIM` | `$B081` | `WAIT` | `$B82D` | `SYS` | `$E12A` |
| `READ` | `$AC06` | `LOAD` | `$E168` | `OPEN` | `$E1BE` |
| `LET` | `$A9A5` | `SAVE` | `$E156` | `CLOSE` | `$E1C7` |
| `GOTO` | `$A8A0` | `VERIFY` | `$E165` | `GET` | `$AB7B` |
| `RUN` | `$A871` | `DEF` | `$B3B3` | `NEW` | `$A642` |
| `IF` | `$A928` | `POKE` | `$B824` |  |  |

## lookup — functions
The argument is in `FAC`. `USR` jumps through `$0310`.

| keyword | address | keyword | address | keyword | address |
|---|---:|---|---:|---|---:|
| `SGN` | `$BC39` | `LOG` | `$B9EA` | `STR$` | `$B465` |
| `INT` | `$BCCC` | `EXP` | `$BFED` | `VAL` | `$B7AD` |
| `ABS` | `$BC58` | `COS` | `$E264` | `ASC` | `$B78B` |
| `USR` | `$0310` | `SIN` | `$E26B` | `CHR$` | `$B6EC` |
| `FRE` | `$B37D` | `TAN` | `$E2B4` | `LEFT$` | `$B700` |
| `POS` | `$B39E` | `ATN` | `$E30E` | `RIGHT$` | `$B72C` |
| `SQR` | `$BF71` | `PEEK` | `$B80D` | `MID$` | `$B737` |
| `RND` | `$E097` | `LEN` | `$B77C` |  |  |

## examples
`SYS` with parameters: `SYS 49152,row,column,number` prints a number anywhere.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const CHKCOM = $aefd           // skips a comma, or SYNTAX ERROR
.const GETBYT = $b79e           // value from 0 to 255 in X
.const FRMNUM = $ad8a           // any number to FAC
.const GETADR = $b7f7           // FAC to $14/$15
.const LINPRT = $bdcd           // prints A * 256 + X
.const PLOT   = $fff0           // carry clear: cursor to row X, column Y

* = $0810
// Called from BASIC with SYS: what stands after the address is read here.
print_at:
    jsr CHKCOM
    jsr GETBYT
    stx row
    jsr CHKCOM
    jsr GETBYT
    stx column
    jsr CHKCOM
    jsr FRMNUM
    jsr GETADR
    ldx row
    ldy column
    clc
    jsr PLOT
    ldx $14
    lda $15
    jmp LINPRT
row:    .byte 0
column: .byte 0

// ---- test ----
#import "measure.asm"
start:
    TestInit()
    lda #<parameters - 1        // as if BASIC stood at ",10,2*3,60000"
    sta $7a
    lda #>parameters - 1
    sta $7b
    jsr $0073                   // CHRGET
    jsr print_at
    ldx #4
!:  lda $0400 + 10 * 40 + 6,x   // the four digits after the first
    cmp digits - 1,x
    bne !+
    dex
    bne !-
    lda $0400 + 10 * 40 + 6
    cmp #'6'
!:  Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
parameters:
    .text ",10,2"
    .byte $ac                   // token for *
    .text "3,60000"
    .byte 0
digits:
    .text "0000"
```

## verification
- Covers: the addresses of all statements and functions, compared with the ROM's own tables at `$A00C` and `$A052`, and name and address of the other routines, compared with Microsoft's source as lined up with the ROM in c64ref, by `scripts/test-sources.ps1`. The example runs in VICE 3.11 x64sc; the label `passed` is reached only if the number stands in the right place.
- The test was seen to fail on a copy where `GETBYT` is `$B79B`.

## links
- pointers and vectors: [vectors.md](vectors.md)
- KERNAL routines: [../kernal/registers.md](../kernal/registers.md)

## sources
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
