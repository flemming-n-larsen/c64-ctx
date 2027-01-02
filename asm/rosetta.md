---
type: reference
domain: asm
granularity: recipe
verified: vice
summary: "Read source for ACME, 64tass, ca65, MADS or PAL, and turn it into Kick Assembler."
keywords: [ACME, 64tass, ca65, MADS, PAL, convert source, port source, syntax]
---

# Read source for other assemblers
How to write the same thing in ACME, 64tass, ca65 and Kick Assembler. Use the tables to find out which assembler a source file was written for, and to turn it into Kick Assembler. MADS, which comes from the Atari, and PAL, which ran on the C64 itself, have a table of their own.

## facts
- The instructions of the CPU are written the same way in ACME, 64tass, ca65 and Kick Assembler. Only the directives differ.
- **Text is where it goes wrong.** The same letters become different bytes in each assembler.
- In ACME, 64tass and ca65 a comment starts with `;`. In Kick Assembler it starts with `//`, and `;` separates instructions.
- ca65 has no addresses in the source. A second program, `ld65`, places the parts as its configuration file says.

## lookup
### How to know which one it is
| seen in the source | assembler |
|---|---|
| `!byte`, `!to`, `+name` as a line | ACME |
| `.logical`, `.here`, `#name` as a line, `.endm` | 64tass |
| `.segment "CODE"`, `.proc`, `.res`, `@loop:` | ca65 |
| `org $2000`, `dta`, `ins`, `icl`, `ift` | MADS |
| lines with BASIC numbers, `sys 700`, `.opt oo`, `.asc` | PAL |
| `.pc`, `.var`, `BasicUpstart2`, `!loop:` | Kick Assembler |

### Text
| result | ACME | 64tass | ca65 | Kick Assembler |
|---|---|---|---|---|
| screen codes | `!scr "abc"` | `.enc "screen"`, then `.text` | `.macpack cbm`, then `scrcode "abc"` | `.text "abc"`, the normal one |
| PETSCII | `!pet "abc"` | `.text "abc"`, the normal one | `.byte "abc"` with `-t c64` | `.encoding "petscii_mixed"`, then `.text` |
| ASCII | `!raw "abc"`, and `!text`, the normal one | | `.byte "abc"` without `-t` | `.encoding "ascii"`, then `.text` |
| with a 0 at the end | `!pet "abc", 0` | `.null "abc"` | `.asciiz "abc"` | `.text "abc"`, then `.byte 0` |

### Data and addresses
| | ACME | 64tass | ca65 | Kick Assembler |
|---|---|---|---|---|
| start address | `* = $1000` | `* = $1000` | in the configuration of `ld65`, or `.org $1000` | `* = $1000` |
| bytes | `!byte 1, 2` or `!by`, `!8` | `.byte 1, 2` | `.byte 1, 2` | `.byte 1, 2` |
| words | `!word $1234` or `!wo`, `!16` | `.word $1234` | `.word $1234` | `.word $1234` |
| 100 times the same | `!fill 100, 7` | `.fill 100, 7` | `.res 100, 7` | `.fill 100, 7` |
| next page | `!align 255, 0` | `.align $100` | `.align 256` | `.align $100` |
| stored here, runs there | `!pseudopc $300 { }` | `.logical $300` … `.here` | in the configuration of `ld65` | `.pseudopc $300 { }` |
| binary file | `!binary "f", size, skip` | `.binary "f", skip, size` | `.incbin "f", skip, size` | `.import binary "f", skip, size` |
| source file | `!source "f"` | `.include "f"` | `.include "f"` | `#import "f"` |

### Names and code
| | ACME | 64tass | ca65 | Kick Assembler |
|---|---|---|---|---|
| constant | `A = 1` | `A = 1` | `A = 1` | `.const A = 1` or `.label A = 1` |
| can change | `!set a = a + 1` | `a := a + 1` | `a .set a + 1` | `.var a`, then `.eval a = a + 1` |
| no name, back and forward | `-` and `+` | `-` and `+` | `:-` and `:+` at `:` | `!-` and `!+` at `!:` |
| local label | `.loop` inside `!zone`, or `@loop` | `_loop` | `@loop` | `!loop:` with `!loop-`, or `{ }` around it |
| own space for names | `!zone { }` | `.proc` … `.pend`, `.block` … `.bend` | `.proc` … `.endproc`, `.scope` … `.endscope` | `name: { }` |
| repeat 0, 1, 2 | `!for i, 0, 2 { }` | `.for i := 0, i < 3, i += 1` … `.next` | `.repeat 3, i` … `.endrepeat` | `.for (var i = 0; i < 3; i++) { }` |
| which CPU, with illegal opcodes | `!cpu 6510` | `.cpu "6502i"` | `.setcpu "6502X"` | `.cpu _6502`, the normal one |
| without them | `!cpu 6502`, the normal one | `.cpu "6502"` | `.setcpu "6502"` | `.cpu _6502NoIllegals` |
| only if | `!if x { }` | `.if x` … `.endif` | `.if x` … `.endif` | `.if (x) { }` |
| macro | `!macro name .a { }` | `name .macro a` … `.endm` | `.macro name a` … `.endmacro` | `.macro name(a) { }` |
| its value inside | `.a` | `\a` or `\1` | `a` | `a` |
| call it | `+name 1` | `#name 1` | `name 1` | `name(1)` |

### MADS and PAL
| | MADS | PAL | Kick Assembler |
|---|---|---|---|
| start address | `org $1000` | `*=$1000` | `* = $1000` |
| bytes | `dta 1, 2`, `.byte 1, 2` or `.by 1 2` | `.byte 1,2` | `.byte 1, 2` |
| bytes in hex | `.he 0 55 AA FF` | | `.byte $00, $55, $aa, $ff` |
| words | `dta a($2320, $4444)` or `.word` | `.word $2320,$4444` | `.word $2320, $4444` |
| text | `dta c'abc'` gives Atari ASCII, `dta d'abc'` Atari screen codes | `.asc "abc"` gives PETSCII | `.text`, with the right `.encoding` |
| leave 256 bytes free | `.ds 256` | `*=*+256` | `.fill 256, 0` |
| next page | `.align` | | `.align $100` |
| binary file | `ins 'f'` | | `.import binary "f"` |
| source file | `icl 'f'` | `.file 8,"f"` goes on with that file and does not come back | `#import "f"` |
| constant | `A = 1` | `a = 1` | `.const A = 1` |
| can change | `a set a+1`, or a name that begins with `?` | `a _ a+1` (the arrow to the left) | `.var a`, then `.eval a = a + 1` |
| own space for names | `.local name` … `.endl`, `.proc name` … `.endp` | | `name: { }` |
| repeat | `.rept 3` … `.endr` | `.goto` to a line before | `.for (var i = 0; i < 3; i++) { }` |
| only if | `ift x` … `eif`, or `.if x` … `.endif` | `.if x:` and the rest of the line | `.if (x) { }` |
| several instructions on a line | `lda #0 \ sta $d020` | `lda #0:sta $d020` | `lda #0; sta $d020` |
| comment | `;`, `//`, `*` at the start of a line | `;` | `//` |

- `.var` in MADS reserves memory for a variable of the running program. It is not the `.var` of Kick Assembler.
- Without `opt h-`, MADS writes the header of an Atari program in front of the code.
- `<` and `>` are the low and the high byte in PAL too. `.byte` takes only the first letter of a text there, so text is always `.asc`.

### Make a program file
| assembler | command |
|---|---|
| ACME | `acme --format cbm --outfile game.prg game.a` |
| 64tass | `64tass game.asm -o game.prg` |
| ca65 | `ca65 -t c64 game.s`, then `ld65 -C game.cfg -o game.prg game.o` |
| Kick Assembler | `java -jar KickAss.jar game.asm` |

`c64-asm.cfg` comes with cc65, so a plain program needs no file of its own: `ld65 -C c64-asm.cfg -o game.prg game.o`. The program starts at `$0801`. For a program at `$1000`, here is a `game.cfg` made from it:

```text
MEMORY {
    ZP:   file = "", start = $0002, size = $00FE;
    HEAD: file = %O, start = $0FFE, size = $0002;
    MAIN: file = %O, start = $1000, size = $C000;
}
SEGMENTS {
    ZEROPAGE: load = ZP,   type = zp, optional = yes;
    LOADADDR: load = HEAD, type = ro;
    CODE:     load = MAIN, type = rw;
    DATA:     load = MAIN, type = rw, optional = yes;
}
```

The segment `LOADADDR` holds the two bytes at the start of the file: `.segment "LOADADDR"`, then `.addr $1000`.

| labels for the monitor of VICE | |
|---|---|
| 64tass | `--vice-labels -l game.vs` |
| ca65 | `ld65 -Ln game.vs` |
| Kick Assembler | `-vicesymbols` |

## examples
The program has lines for the other assemblers, some of them from the manuals of ACME and 64tass, written in Kick Assembler.

The whole program: [../examples/asm/rosetta.asm](../examples/asm/rosetta.asm)

The most important lines:

```kickass excerpt
made:
// ACME: !scr "Test"
    .encoding "screencode_mixed"
    .text "Test"
// ACME: !pet "Test"
    .encoding "petscii_mixed"
    .text "Test"
// ACME: !raw "Test"
    .encoding "ascii"
    .text "Test"
// 64tass: .text "oeU" without .enc
    .encoding "petscii_mixed"
    .text "oeU"
// 64tass: .null "single", 32, "string"
    .text "single"
    .byte 32
    .text "string"
    .byte 0
// 64tass: .ptext "single", 32, "string"
    .byte ptext_end - * - 1
    .text "single"
    .byte 32
    .text "string"
ptext_end:
// 64tass: .enc "screen" and .text "screen codes"
    .encoding "screencode_mixed"
    .text "screen codes"
// ACME: !hex f0f1f2f3
    .byte $f0, $f1, $f2, $f3
// ca65 takes the low byte first: <address + 1 there is (<address) + 1 here
    .byte (<$12fe) + 1, <$12ff + 1
// ca65: .repeat 3, i             ACME: !for i, 0, 2 { }
    .for (var i = 0; i < 3; i++) {
        .byte i
    }
// 64tass: .logical $300 .. .here ACME: !pseudopc $300 { }
    .pseudopc $0300 {
    drive:
        lda #$80
        sta $00
        jmp drive
    }
// 64tass, a macro in the manual: #copy label, $500
    copy(label, 3, $0500)
label: .byte 1, 2, 3
```

## constraints
- `<address + 1` is the low byte of the sum in ACME and in Kick Assembler. In ca65 it is the low byte plus 1. To get that result, write `(<address) + 1`.
- `!align` in ACME fills up with `$EA`, the byte of `NOP`. Kick Assembler fills up with 0.
- `!binary` in ACME has the size **before** the number of bytes to skip. The others have it after.
- When you import a file with a load address, you need to skip 2 bytes. In Kick Assembler `.import c64` does it.
- If a label in ca65 source is not in the file, it comes from another file: look for `.import` and `.export`.
- In 64tass, code between `.proc` and `.pend` is left out when nothing uses its name.

## verification
- Covers: the lines of Kick Assembler in the example.
- The bytes in `want` for text, `!hex`, `.logical` and `.ptext` are those that the manuals of ACME and 64tass show for the same line. Kick Assembler makes the same bytes.
- ACME, 64tass, ca65, MADS and PAL were not run. Their columns were read in the manuals: ACME from 2019, 64tass 1.54, ca65 on 2027-01-01, and MADS 1.9.5 and PAL 64 on 2027-01-02.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the wrong encoding for `!pet` fails the test, as it should.

## links
- what each line of Kick Assembler makes: [kickassembler.md](kickassembler.md)
- PETSCII and screen codes: [../charset/README.md](../charset/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- ACME: [AllPOs.txt](https://github.com/meonwax/acme/blob/99fae48b1fc44a3fc25b84d51857d36c1d6967e1/docs/AllPOs.txt) and [QuickRef.txt](https://github.com/meonwax/acme/blob/99fae48b1fc44a3fc25b84d51857d36c1d6967e1/docs/QuickRef.txt)
- 64tass: [README](https://github.com/andrzejsliwa/64tass/blob/7af7d0115f827f5bb8ae763f5391ceeb8bc6e265/README)
- ca65: [ca65 Users Guide](https://cc65.github.io/doc/ca65.html) and [ld65 Users Guide](https://cc65.github.io/doc/ld65.html)
- MADS: [Mad-Assembler 1.9.5, English manual](https://mads.atari8.info/mads_eng.html)
- PAL: [PAL 64 Manual](https://ist.uwaterloo.ca/~schepers/PAL.TXT), pages 20–29 and 46
- The code is this repository's own.
