---
type: reference
domain: basic
granularity: lookup
verified: source
summary: "BASIC V2 token bytes, the short form of every keyword, and how a line is tokenized."
keywords: [BASIC tokens, token table, tokenizer, keyword abbreviations, crunch]
---

# BASIC tokens and short forms
BASIC keeps a keyword in memory as one byte, a token. Here you can look up the token and the short form of every keyword, and see how a typed line is turned into bytes.

## facts
- When you press RETURN, every keyword in the line becomes one byte from `$80` to `$CB`, and `{pi}` becomes `$FF`. Everything else stays [PETSCII](../charset/petscii.md).
- The tokenizer, the part of BASIC that does this, looks for keywords everywhere, also inside names. The exceptions are text in quotes, after `REM`, and after `DATA` up to the next `:`.
- It takes the first keyword in the table that fits. `INPUT#` stands before `INPUT` and `PRINT#` before `PRINT`, so the longer one wins. `GET#` has no token: it is stored as `GET` and a `#`.
- The short form of a keyword is its first letters, with SHIFT held down for the last one. `?` is short for `PRINT`.
- The short form must be shorter than the keyword itself, because SHIFT does not work in the last letter of a keyword. `IF`, `TO`, `NEW` and others therefore have no short form.
- A short form only saves typing: the line in memory is the same.
- You can type a line of up to 80 characters. With short forms and no blanks, more fits in. `LIST` then shows more than 80 characters, and you cannot edit such a line on the screen.

## lookup
`{shift-o}` is the key O with SHIFT, and `{up}` is the up arrow.

| token | decimal | keyword | short | kind |
|---:|---:|---|---|---|
| `$80` | 128 | `END` | `E{shift-n}` | statement |
| `$81` | 129 | `FOR` | `F{shift-o}` | statement |
| `$82` | 130 | `NEXT` | `N{shift-e}` | statement |
| `$83` | 131 | `DATA` | `D{shift-a}` | statement |
| `$84` | 132 | `INPUT#` | `I{shift-n}` | statement |
| `$85` | 133 | `INPUT` | — | statement |
| `$86` | 134 | `DIM` | `D{shift-i}` | statement |
| `$87` | 135 | `READ` | `R{shift-e}` | statement |
| `$88` | 136 | `LET` | `L{shift-e}` | statement |
| `$89` | 137 | `GOTO` | `G{shift-o}` | statement |
| `$8A` | 138 | `RUN` | `R{shift-u}` | statement |
| `$8B` | 139 | `IF` | — | statement |
| `$8C` | 140 | `RESTORE` | `RE{shift-s}` | statement |
| `$8D` | 141 | `GOSUB` | `GO{shift-s}` | statement |
| `$8E` | 142 | `RETURN` | `RE{shift-t}` | statement |
| `$8F` | 143 | `REM` | — | statement |
| `$90` | 144 | `STOP` | `S{shift-t}` | statement |
| `$91` | 145 | `ON` | — | statement |
| `$92` | 146 | `WAIT` | `W{shift-a}` | statement |
| `$93` | 147 | `LOAD` | `L{shift-o}` | statement |
| `$94` | 148 | `SAVE` | `S{shift-a}` | statement |
| `$95` | 149 | `VERIFY` | `V{shift-e}` | statement |
| `$96` | 150 | `DEF` | `D{shift-e}` | statement |
| `$97` | 151 | `POKE` | `P{shift-o}` | statement |
| `$98` | 152 | `PRINT#` | `P{shift-r}` | statement |
| `$99` | 153 | `PRINT` | `?` | statement |
| `$9A` | 154 | `CONT` | `C{shift-o}` | statement |
| `$9B` | 155 | `LIST` | `L{shift-i}` | statement |
| `$9C` | 156 | `CLR` | `C{shift-l}` | statement |
| `$9D` | 157 | `CMD` | `C{shift-m}` | statement |
| `$9E` | 158 | `SYS` | `S{shift-y}` | statement |
| `$9F` | 159 | `OPEN` | `O{shift-p}` | statement |
| `$A0` | 160 | `CLOSE` | `CL{shift-o}` | statement |
| `$A1` | 161 | `GET` | `G{shift-e}` | statement |
| `$A2` | 162 | `NEW` | — | statement |
| `$A3` | 163 | `TAB(` | `T{shift-a}` | part of a statement |
| `$A4` | 164 | `TO` | — | part of a statement |
| `$A5` | 165 | `FN` | — | part of a statement |
| `$A6` | 166 | `SPC(` | `S{shift-p}` | part of a statement |
| `$A7` | 167 | `THEN` | `T{shift-h}` | part of a statement |
| `$A8` | 168 | `NOT` | `N{shift-o}` | operator |
| `$A9` | 169 | `STEP` | `ST{shift-e}` | part of a statement |
| `$AA` | 170 | `+` | — | operator |
| `$AB` | 171 | `-` | — | operator |
| `$AC` | 172 | `*` | — | operator |
| `$AD` | 173 | `/` | — | operator |
| `$AE` | 174 | `{up}` | — | operator |
| `$AF` | 175 | `AND` | `A{shift-n}` | operator |
| `$B0` | 176 | `OR` | — | operator |
| `$B1` | 177 | `>` | — | operator |
| `$B2` | 178 | `=` | — | operator |
| `$B3` | 179 | `<` | — | operator |
| `$B4` | 180 | `SGN` | `S{shift-g}` | function |
| `$B5` | 181 | `INT` | — | function |
| `$B6` | 182 | `ABS` | `A{shift-b}` | function |
| `$B7` | 183 | `USR` | `U{shift-s}` | function |
| `$B8` | 184 | `FRE` | `F{shift-r}` | function |
| `$B9` | 185 | `POS` | — | function |
| `$BA` | 186 | `SQR` | `S{shift-q}` | function |
| `$BB` | 187 | `RND` | `R{shift-n}` | function |
| `$BC` | 188 | `LOG` | — | function |
| `$BD` | 189 | `EXP` | `E{shift-x}` | function |
| `$BE` | 190 | `COS` | — | function |
| `$BF` | 191 | `SIN` | `S{shift-i}` | function |
| `$C0` | 192 | `TAN` | — | function |
| `$C1` | 193 | `ATN` | `A{shift-t}` | function |
| `$C2` | 194 | `PEEK` | `P{shift-e}` | function |
| `$C3` | 195 | `LEN` | — | function |
| `$C4` | 196 | `STR$` | `ST{shift-r}` | function |
| `$C5` | 197 | `VAL` | `V{shift-a}` | function |
| `$C6` | 198 | `ASC` | `A{shift-s}` | function |
| `$C7` | 199 | `CHR$` | `C{shift-h}` | function |
| `$C8` | 200 | `LEFT$` | `LE{shift-f}` | function |
| `$C9` | 201 | `RIGHT$` | `R{shift-i}` | function |
| `$CA` | 202 | `MID$` | `M{shift-i}` | function |
| `$CB` | 203 | `GO` | — | statement |
| `$FF` | 255 | `{pi}` | — | constant |

`$CC` to `$FE` have no meaning in BASIC V2. Extensions like Simons' BASIC use them.

## examples
These are the bytes of a line in memory. The first two are the address of the next line, then comes the line number, and a zero ends the line. See [program-structure.md](program-structure.md).

`PRINT` is 153, `GOTO` is 137:

```basic
10 PRINT "HI":GOTO 10
FOR I=2049 TO 2066:PRINT PEEK(I);:NEXT
```

```screen
 17  8  10  0  153  32  34  72  73  34
58  137  32  49  48  0  0  0
```

`GO TO` is two tokens, 203 and 164, with the blank between them:

```basic
20 GO TO 10
FOR I=2049 TO 2061:PRINT PEEK(I);:NEXT
```

```screen
 12  8  20  0  203  32  164  32  49  48
 0  0  0
```

After `DATA`, 131, the word `PRINT` stays text; after the `:` it is a token again:

```basic
10 DATA PRINT:PRINT
FOR I=2049 TO 2063:PRINT PEEK(I);:NEXT
```

```screen
 15  8  10  0  131  32  80  82  73  78
84  58  153  0  0
```

Letters with SHIFT have the same codes as tokens, so `LIST` shows keywords when they stand in a `REM`:

```basic
10 REM {shift-a}{shift-b}{shift-c}
LIST
```

```screen
10 REM ATNPEEKLEN
```

All the short forms:

```basic
10 ?:E{shift-n}:F{shift-o}:N{shift-e}:D{shift-a}:I{shift-n}:D{shift-i}
11 R{shift-e}:L{shift-e}:G{shift-o}:R{shift-u}:RE{shift-s}:GO{shift-s}
12 RE{shift-t}:S{shift-t}:W{shift-a}:L{shift-o}:S{shift-a}:V{shift-e}
13 D{shift-e}:P{shift-o}:P{shift-r}:C{shift-o}:L{shift-i}:C{shift-l}:C{shift-m}
14 S{shift-y}:O{shift-p}:CL{shift-o}:G{shift-e}:T{shift-a}:S{shift-p}:T{shift-h}
15 N{shift-o}:ST{shift-e}:A{shift-n}:S{shift-g}:A{shift-b}:U{shift-s}:F{shift-r}
16 S{shift-q}:R{shift-n}:E{shift-x}:S{shift-i}:A{shift-t}:P{shift-e}:ST{shift-r}
17 V{shift-a}:A{shift-s}:C{shift-h}:LE{shift-f}:R{shift-i}:M{shift-i}
LIST
```

```screen
10 PRINT:END:FOR:NEXT:DATA:INPUT#:DIM
11 READ:LET:GOTO:RUN:RESTORE:GOSUB
12 RETURN:STOP:WAIT:LOAD:SAVE:VERIFY
13 DEF:POKE:PRINT#:CONT:LIST:CLR:CMD
14 SYS:OPEN:CLOSE:GET:TAB(:SPC(:THEN
15 NOT:STEP:AND:SGN:ABS:USR:FRE
16 SQR:RND:EXP:SIN:ATN:PEEK:STR$
17 VAL:ASC:CHR$:LEFT$:RIGHT$:MID$
```

## verification
- Covers: every token, keyword and short form, compared with the keyword table in the ROM at `$A09E` by `scripts/test-sources.ps1`. The listings are typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`.
- A copy where `$9E` is `OPEN` fails the test, as it should.

## links
- what the keywords do: [keywords.md](keywords.md), [functions.md](functions.md), [io.md](io.md)
- PETSCII codes: [../charset/petscii.md](../charset/petscii.md)

## sources
- ROM listings, tokenizer at `$A57C`: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
