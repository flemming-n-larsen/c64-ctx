---
type: reference
domain: asm
granularity: recipe
verified: vice
summary: "Read source written for ACME, 64tass or ca65, and turn it into Kick Assembler."
keywords: [ACME, 64tass, ca65, convert source, translate assembler, port source, syntax]
---

## facts
- The instructions of the CPU are written the same way in ACME, 64tass, ca65 and Kick Assembler. Only the directives differ.
- **Text is where it goes wrong.** The same letters become different bytes in each assembler.
- In ACME, 64tass and ca65 a comment starts with `;`. In Kick Assembler it starts with `//`, and `;` separates instructions.
- ca65 has no addresses in the source. A second program, `ld65`, places the parts after a configuration file.

## lookup
### How to know which one it is
| seen in the source | assembler |
|---|---|
| `!byte`, `!to`, `+name` as a line | ACME |
| `.logical`, `.here`, `#name` as a line, `.endm` | 64tass |
| `.segment "CODE"`, `.proc`, `.res`, `@loop:` | ca65 |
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
| own room for names | `!zone { }` | `.proc` … `.pend`, `.block` … `.bend` | `.proc` … `.endproc`, `.scope` … `.endscope` | `name: { }` |
| repeat 0, 1, 2 | `!for i, 0, 2 { }` | `.for i := 0, i < 3, i += 1` … `.next` | `.repeat 3, i` … `.endrepeat` | `.for (var i = 0; i < 3; i++) { }` |
| which CPU, with illegal opcodes | `!cpu 6510` | `.cpu "6502i"` | `.setcpu "6502X"` | `.cpu _6502`, the normal one |
| without them | `!cpu 6502`, the normal one | `.cpu "6502"` | `.setcpu "6502"` | `.cpu _6502NoIllegals` |
| only if | `!if x { }` | `.if x` … `.endif` | `.if x` … `.endif` | `.if (x) { }` |
| macro | `!macro name .a { }` | `name .macro a` … `.endm` | `.macro name a` … `.endmacro` | `.macro name(a) { }` |
| its value inside | `.a` | `\a` or `\1` | `a` | `a` |
| call it | `+name 1` | `#name 1` | `name 1` | `name(1)` |

### Make a program file
| assembler | command |
|---|---|
| ACME | `acme --format cbm --outfile game.prg game.a` |
| 64tass | `64tass game.asm -o game.prg` |
| ca65 | `ca65 -t c64 game.s`, then `ld65 -C game.cfg -o game.prg game.o` |
| Kick Assembler | `java -jar KickAss.jar game.asm` |

`c64-asm.cfg` comes with cc65, so a plain program needs no file of its own: `ld65 -C c64-asm.cfg -o game.prg game.o`. It starts at `$0801`. An own `game.cfg`, made from it, for a program at `$1000`:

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
Lines from the two manuals, in Kick Assembler.

```kickass
BasicUpstart2(start)
//! run: cycles=6000000

* = $1000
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
made_end:

.macro copy(from, size, to) {
    ldx #size
lp: lda from,x
    sta to,x
    dex
    bpl lp
}

// The bytes that the manuals of ACME and 64tass show
want:
    .byte $54, $05, $13, $14
    .byte $d4, $45, $53, $54
    .byte $54, $65, $73, $74
    .byte $4f, $45, $d5
    .byte $53, $49, $4e, $47, $4c, $45, $20, $53, $54, $52, $49, $4e, $47, $00
    .byte $0d, $53, $49, $4e, $47, $4c, $45, $20, $53, $54, $52, $49, $4e, $47
    .byte $13, $03, $12, $05, $05, $0e, $20, $03, $0f, $04, $05, $13
    .byte $f0, $f1, $f2, $f3
    .byte $ff, $00
    .byte 0, 1, 2
    .byte $a9, $80, $85, $00, $4c, $00, $03
    .byte $a2, 3, $bd, <label, >label, $9d, $00, $05, $ca, $10, $f7
    .byte 1, 2, 3
want_end:
.errorif made_end - made != want_end - want, "size"

// ---- test ----
start:
    TestInit()
    ldx #made_end - made - 1
!:  lda made,x
    cmp want,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- `<address + 1` is the low byte of the sum in ACME and in Kick Assembler. In ca65 it is the low byte plus 1. Write `(<address) + 1` for that one.
- `!align` in ACME fills up with `$EA`, the byte of `NOP`. Kick Assembler fills up with 0.
- `!binary` in ACME has the size **before** the number of bytes to skip. The others have it after.
- A file with a load address needs 2 bytes skipped. In Kick Assembler `.import c64` does it.
- A label of ca65 that is not in the file comes from another file: look for `.import` and `.export`.
- In 64tass, code between `.proc` and `.pend` is left out when nothing uses its name.

## verification
- Covers: the lines of Kick Assembler in the example.
- The bytes in `want` for text, `!hex`, `.logical` and `.ptext` are those that the manuals of ACME and 64tass show for the same line. Kick Assembler makes the same ones.
- ACME, 64tass and ca65 were not run. Their columns were read in the manuals: ACME from 2019, 64tass 1.54, and ca65 on 2027-01-01.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with the wrong encoding for `!pet`.

## links
- what each line of Kick Assembler makes: [kickassembler.md](kickassembler.md)
- PETSCII and screen codes: [../charset/INDEX.md](../charset/INDEX.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- ACME: [AllPOs.txt](https://github.com/meonwax/acme/blob/99fae48b1fc44a3fc25b84d51857d36c1d6967e1/docs/AllPOs.txt) and [QuickRef.txt](https://github.com/meonwax/acme/blob/99fae48b1fc44a3fc25b84d51857d36c1d6967e1/docs/QuickRef.txt)
- 64tass: [README](https://github.com/andrzejsliwa/64tass/blob/7af7d0115f827f5bb8ae763f5391ceeb8bc6e265/README)
- ca65: [ca65 Users Guide](https://cc65.github.io/doc/ca65.html) and [ld65 Users Guide](https://cc65.github.io/doc/ld65.html)
- The code is this repository's own.
