---
type: reference
domain: examples
granularity: example
verified: vice
summary: "The smallest Kick Assembler program that shows a sprite; tested."
keywords: [KickAssembler example, sprite example, minimal prg, buildable]
---

# A first sprite program
The shortest complete program here that puts a sprite on the screen. Build it, run it, and then change the numbers to see what each one does.

## pictures
![The BASIC start screen with a small white balloon below RUN](../images/first-sprite.png)

The balloon eight times larger. The C is a hole: the background is seen through it.

![A white hot-air balloon with a C on it](../images/balloon.png)

## examples
The whole program: [../examples/kickassembler-sprite.asm](../examples/kickassembler-sprite.asm)

The most important lines:

```kickass excerpt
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
shown:
    jsr $ffe4                   // wait for a key
    beq finished
    lda #0
    sta $d015                   // sprite 0 off
    rts                         // back to BASIC
```

Build and run:

```
java -jar KickAss.jar examples/kickassembler-sprite.asm
x64sc examples/kickassembler-sprite.prg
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
- example index: [README.md](README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
