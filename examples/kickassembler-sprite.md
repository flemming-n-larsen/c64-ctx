---
type: reference
domain: examples
granularity: example
verified: vice
summary: "The smallest Kick Assembler program that shows a sprite; tested."
keywords: [KickAssembler example, sprite example, minimal prg, buildable]
---

## pictures
![The BASIC start screen with a small white balloon below RUN](../images/first-sprite.png)

The balloon eight times larger. The C is a hole: the background is seen through it.

![A white hot-air balloon with a C on it](../images/balloon.png)

## examples
Save as `sprite.asm`:

```kickass
// The smallest program that shows a sprite: the balloon from the Commodore 64 manual.
BasicUpstart2(start)

* = $0810
start:
    lda #BALLOON/64             // which 64 bytes to show
    sta $07f8
    lda #100
    sta $d000                   // X
    sta $d001                   // Y
    lda #0
    sta $d010                   // bit 8 of X
    lda #1
    sta $d027                   // color
    sta $d015                   // sprite 0 on
finished:
    lda #200                    // the picture is complete below line 200
!:  cmp $d012
    bne !-
shown:                          //! pal: line=200 hits>=20
                                //! image: pal=b83f65919cfb19cb
                                //! picture: images/first-sprite.png
                                //! zoom: images/balloon.png from=images/first-sprite.png area=108,85,24,21 scale=8
    jsr $ffe4                   // wait for a key
    beq finished
    lda #0
    sta $d015                   // sprite 0 off
    rts                         // back to BASIC

.align 64
BALLOON:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
```

Build and run:

```
java -jar KickAss.jar sprite.asm
x64sc sprite.prg
```

A key ends the program and returns to BASIC.

## lookup
| part | meaning | more |
|---|---|---|
| `BasicUpstart2(start)` | BASIC line with `SYS`, so `RUN` starts the program | [../asm/kickassembler.md](../asm/kickassembler.md) |
| `.align 64` | next address that can be divided by 64 | [../asm/kickassembler.md](../asm/kickassembler.md) |
| `BALLOON/64` | the pointer byte | [../sprites/display.md](../sprites/display.md) |
| `$ffe4` | `GETIN`: 0 while no key is waiting | [../tasks/read-keyboard.md](../tasks/read-keyboard.md) |

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with another color.
- The 63 bytes were compared with both books: no difference.

## links
- all sprite modes: [../sprites/display.md](../sprites/display.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)
- example index: [INDEX.md](INDEX.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
