---
type: reference
domain: asm
granularity: recipe
verified: vice
summary: "What each Kick Assembler directive makes, byte by byte, and its pitfalls."
keywords: [Kick Assembler, KickAss, directives, macros, pseudo commands, segments, encoding, labels]
---

# Kick Assembler
What each directive of Kick Assembler makes, byte by byte. Use the tables to look up how to place code, write data and text, make macros and build a disk image. The pitfalls are further down.

## facts
- Kick Assembler 5.25 needs Java. `java -jar KickAss.jar game.asm` makes `game.prg` with the load address in the first two bytes.
- It is an assembler with a programming language in it. The language runs on the PC, so tables, speed code and pictures are made before the C64 sees anything.
- **Text becomes screen codes, not PETSCII,** until `.encoding` says something else.
- `//` starts a comment. `;` does not: it separates two instructions.

## lookup
### Memory
| directive | does |
|---|---|
| `* = $1000 "name"` | what follows starts here. The name is shown with `-showmem` |
| `* = $0400 "name" virtual` | labels only, nothing in the file |
| `.align $100` | goes on to the next page |
| `.pseudopc $c000 { }` | stored here, but made to run at `$c000` |
| `BasicUpstart2(start)` | the BASIC line that starts the program |

### Data
| directive | makes |
|---|---|
| `.byte 1, $10, %101, 'a'` | bytes |
| `.word $1234`, `.dword $12345678` | 2 or 4 bytes, the low one first |
| `.text "abc"` | text in the current encoding |
| `.text @"abc\$ff"` | with `@`: a byte as `\$ff` |
| `.fill 4, i * 3` | 4 bytes. `i` counts from 0 |
| `.fill 2, [7, 8]` | a pattern, twice |
| `.fillword 2, $0100 + i` | words |
| `table: .lohifill 25, 40 * i` | two tables: `table.lo` and `table.hi` |
| `.import binary "f.bin", 2, 3` | a file. Skip 2 bytes, take 3. Both can be left out |
| `.import c64 "f.prg"` | a file without its load address |
| `.import text "f.txt"` | text from a file, in the current encoding |

### Encoding
| `.encoding` | `a` | `B` in text |
|---|---:|---:|
| `"screencode_mixed"`, the normal one | `$01` | `$42` |
| `"screencode_upper"` | | `$02` |
| `"petscii_mixed"` | `$41` | `$c2` |
| `"petscii_upper"` | | `$42` |

### Names and numbers
| code | is |
|---|---|
| `.const COLS = 40` | a value that does not change |
| `.var row = 2` and `.eval row = row + 1` | a value that can change while assembling |
| `.label SCREEN = $0400` | an address. Code above it can use it too |
| `.enum { UP, DOWN, FIRE = 16 }` | 0, 1 and 16 |
| `<address`, `>address` | low and high byte |
| `[2 + 3] * 4` | `[ ]` and `( )` both group. Around a whole operand, `( )` means indirect |
| `mod(17, 5)`, `floor(x)`, `sin(x)`, `toRadians(x)` | functions. There are many more, as in Java. `mod` cuts both numbers to whole ones first |
| `LDA_IMM`, `RTS`, `STA_ABSX` | the opcode as a number, for speed code |
| `asmCommandSize(STA_ABSX)` | 3, its length |
| `List().add(9, 8)`, `Hashtable().put("a", 4)` | lists and tables. Read with `.get(n)` |

### Labels
| code | is |
|---|---|
| `!:` and `bne !-`, `beq !+` | a label without a name. `!-` is the one before, `!+` the next one, `!++` the one after that |
| `lda smc: #0` | a label on the number in the instruction, for code that changes itself |
| `loop: { inner: }` | `inner` is hidden. From outside it is `loop.inner` |
| `lda.zp later`, `lda.abs zp` | choose two or three bytes yourself |

### Code that makes code
| code | does |
|---|---|
| `.for (var i = 0; i < 3; i++) { }` | repeats while assembling |
| `.while (x > 0) { }` | repeats while it is true. Change `x` inside with `.eval` |
| `.if (x == 1) { } else { }` | only one of them is made |
| `.function half(n) { .return floor(n / 2) }` | gives a value |
| `.macro Poke(address, value) { }` | called as `Poke($d020, 6)` |
| `.pseudocommand mov from : to { }` | called as `mov #1 : $0400`, with any addressing mode |
| `.errorif (>a) != (>b), "text"` | stops with an error |
| `.print "size " + (end - start)` | shows a text while assembling. `toHexString($c000)` gives `c000` |
| `.namespace one { a: }` | its own space for names: `one.a` |
| `.cpu _6502NoIllegals` | no illegal opcodes from here on. `_6502` has them and is the normal one. `_65c02` is another CPU |
| `/* */` | a comment over several lines. `//` is one to the end of the line |
| `#import "file.asm"`, `#importonce` | another source file, and only once |
| `#define DEBUG`, `#if DEBUG`, `#endif` | parts that can be switched off |

### Segments and files
With segments, code and data can stand together in the source and lie apart in memory.

```
.segmentdef Code [start=$1000, max=$1fff]
.segmentdef Data [startAfter="Code", align=$100]
.segmentdef Zero [start=$02, virtual]
.file [name="game.prg", segments="Code,Data"]
.disk [filename="game.d64", name="MY GAME", id="24"] {
    [name="START", type="prg", segments="Code,Data"]
}
.segment Code "main"
```

`max` stops with an error when the code gets too long.

### Options
| option | does |
|---|---|
| `-o game.prg`, `-odir out` | name of the file, or its folder |
| `-libdir lib` | where `#import` and `.import` look too |
| `-define DEBUG` | as `#define DEBUG` |
| `:speed=7` | read it with `cmdLineVars.get("speed").asNumber()` |
| `-showmem` | shows what lies where |
| `-vicesymbols` | labels, `.break` and `.watch` for the monitor of VICE |
| `-execute "x64sc"` | starts VICE with the program |
| `-afo` | needed when `createFile` writes outside the output folder |

A file `KickAss.cfg` next to `KickAss.jar` holds options that are always used.

## examples
The program holds each line and what it makes. `want` is the same in plain bytes.

The whole program: [../examples/asm/kickassembler.asm](../examples/asm/kickassembler.asm)

The most important lines:

```kickass excerpt
// ---- what each line makes ----
.const COLS = 40
.var   row  = 2
.eval  row  = row + 1
.enum { UP, DOWN, FIRE = 16 }
.struct Point { x, y }
.label SCREEN = $0400

.function half(n) {
    .return floor(n / 2)
}
.macro Poke(address, value) {
    lda #value
    sta address
}
.pseudocommand mov from : to {
    lda from
    sta to
}

* = $1000 "what the directives make"
made:
    .byte 1, $10, %101, 'a', 'A'          // one byte each
    .word $1234                           // low byte first
    .dword $12345678
    .text "aB1"                           // screen codes!
    .encoding "screencode_upper"
    .text "AB1"
    .encoding "petscii_upper"
    .text "AB1"
    .encoding "petscii_mixed"
    .text "aB1"
    .encoding "screencode_mixed"
    .text @"a\$ff"                        // @: a byte as \$ff
    .fill 4, i * 3                        // i counts from 0
    .fill 2, [7, 8]
    .fillword 2, $0100 + i
    .byte COLS, row, DOWN, FIRE, half(7), 7 / 2
    .byte <$12fe + 1, >$12fe + 2          // the calculation comes first
    .byte 2 + 3 * 4, [2 + 3] * 4, 1 << 3, $ff ^ $0f, mod(17, 5)
    .for (var i = 0; i < 3; i++) .byte i * i
    .while (row > 0) { .byte row
        .eval row = row - 1 }            /* 3, 2, 1 */
    .if (COLS == 40) { .byte 1 } else { .byte 2 }
    .byte COLS > 30 ? 5 : 6
    .byte List().add(9, 8, 7).get(1), Hashtable().put("a", 4).get("a")
    .byte Point(3, 4).y
    .byte LDA_IMM, RTS, STA_ABSX, asmCommandSize(STA_ABSX)
made_end:
```

## constraints
- **A number that is too big is cut without a warning.** `lda #256` becomes `lda #0`, and `.byte 300` becomes 44. Use `.errorif` where it matters.
- `lda #0 ; tax` is two instructions. If you write a comment after `;`, it gives an error or becomes code.
- A label without `:` gives `Pseudo command 'loop' not defined`.
- If an address in zero page is only known further down, the instruction takes three bytes and one cycle more. Kick Assembler gives a warning. Define zero page first.
- `<$12fe + 1` is the low byte of the **sum**. Inside `.errorif`, `<` and `>` need `( )` around them.
- Two parts that overlap give an error. So does a branch that goes too far.
- Without `* =` the code goes to `$2000`.
- `7 / 2` is 3.5. It is only cut to 3 when it becomes a byte.

## verification
- Covers: the bytes that each directive makes.
- The bytes of every directive in `made` and every instruction in `code` are compared with a list written by hand, on the C64.
- These were tried once with Kick Assembler 5.25 and are not part of the test: segments, `.file`, `.disk`, the three kinds of `.import`, `-define`, `:speed=7`, `-vicesymbols`, and every pitfall. The disk image was read with c1541.
- The other options come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with one wrong byte in the list fails the test, as it should.

## links
- the start of a program: [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md)
- build and run: [../toolchains/vice.md](../toolchains/vice.md)
- graphics files: [../display-modes/file-formats.md](../display-modes/file-formats.md)
- code that changes itself: [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- manual: [Kick Assembler, quick reference](http://theweb.dk/KickAssembler/webhelp/content/cpt_QuickReference.html), [directives](http://theweb.dk/KickAssembler/webhelp/content/apas04.html), [segments](http://theweb.dk/KickAssembler/webhelp/content/ch10s17.html)
- The code is this repository's own.
