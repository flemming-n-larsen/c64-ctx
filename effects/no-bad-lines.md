---
type: reference
domain: effects
granularity: atomic
verified: vice
summary: "Remove all bad lines from a frame and still see sprites and raster bars; tested."
keywords: [no bad lines, avoid bad lines, DEN trick, line 48, $3FFF, idle graphics, sprites without bad lines]
---

# A frame without bad lines
Switch the display off during one raster line and the VIC-II takes no cycles for bad lines in that frame. You lose text and bitmaps, but sprites and raster bars still work.

## facts
- On a bad line the VIC-II takes cycles from the CPU to read character codes. Bad lines are only possible in a frame where the display was on at some time in line 48. See [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md).
- The trick: switch the display off during the whole of line 48 and on again in line 49. The frame then has **no bad lines**.
- The border still opens in line 51, because the display is on there. You see sprites and the background color as usual.
- Every line has all 63 cycles (65 on NTSC), minus those for sprites. Timing code needs no special case for every eighth line.
- You cannot show text or a bitmap, because the VIC-II reads character codes only on bad lines.

## lookup — one PAL frame
| program | cycles lost to bad lines | sprites seen | text or bitmap |
|---|---:|:---:|:---:|
| normal screen | 1,075 | yes | yes |
| display off all the time | 0 | no | no |
| display off only in line 48 | 0 | yes | no |

## lookup — what is seen behind the sprites
The VIC-II repeats one byte over the whole screen:

| mode | byte | color of a `0` bit | color of a `1` bit |
|---|---|---|---|
| text, also multicolor text | `$3FFF` | `$D021` | ![black](../images/color-0.png) black |
| extended color text (ECM) | `$39FF` | `$D021` | ![black](../images/color-0.png) black |
| standard bitmap | `$3FFF` | ![black](../images/color-0.png) black | ![black](../images/color-0.png) black |
| multicolor bitmap | `$3FFF` | pair `00`: `$D021` | pairs `01`, `10`, `11`: ![black](../images/color-0.png) black |

The addresses are inside the VIC bank, so in bank 1 `$3FFF` becomes `$7FFF`, and so on. Write 0 to the byte for a plain background.

## pictures
The picture shows eight sprites and the byte `%00010001`. The background is ![blue](../images/color-6.png) blue. Sprite 5 has the same color, so it only hides the stripes:

![Thin black stripes on blue over the whole screen, with eight colored squares in a diagonal](../images/no-bad-lines.png)

## lookup — good for
| use | why |
|---|---|
| raster bars with `$D021` | the same loop on every line |
| sprite multiplexer, DYSP, sprite scroller | no line where the CPU stops for 40 cycles |
| open side borders | a write on the same cycle in every line |
| heavy calculation while sprites are shown | 1,075 more cycles per frame |

## examples
The whole program: [../examples/effects/no-bad-lines.asm](../examples/effects/no-bad-lines.asm)

The most important lines:

```kickass excerpt
.const IN48  = $0b              // $D011 in line 48: display off
.const AFTER = $1b              // $D011 from line 49: display on
// ...
frame:
!:  bit $d011                   // wait for the top half: 302 also ends in 46
    bmi !-
    lda #46
!:  cmp $d012
    bne !-
    ldx #IN48
    stx $d011
    lda #49
!:  cmp $d012
    bne !-
    ldx #AFTER
    stx $d011
    lda #252
!:  cmp $d012
    bne !-
finished:
    nop
!:  bit $d011                   // wait for the bottom
    bpl !-
    jmp frame
```

## constraints
- The display MUST be off before line 48 starts and MUST NOT come on before line 49.
- The display MUST be on in line 51. Otherwise the border stays closed and hides the sprites.
- Sprites still take their own cycles: [../sprites/cost.md](../sprites/cost.md).
- `cmp $d012` alone also matches 256 lines later, so the first loop waits until bit 7 of `$D011` is 0.
- An interrupt MUST NOT delay the two writes.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that leaves the display on in line 48 fails the test, as it should.
- The lost cycles were counted with a CIA timer over the whole frame. [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md) has a program that counts them too.
- The table of modes was read from screenshots of the same program in each mode.

## links
- when a line is a bad line: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- cycles per line: [../vic/timing.md](../vic/timing.md)
- delay the bad lines instead: [fld.md](fld.md)
- text with only one bad line: [text-without-bad-lines.md](text-without-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
