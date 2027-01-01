---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Cycles sprites take, also when hidden, and how to choose numbers and Y; tested."
keywords: [sprite DMA, sprite cycles, off-screen sprite, sprite cost, Y position, sprite numbers, after a bad line]
---

# What sprites cost
Every sprite takes cycles from the CPU, even when nobody can see it. Here you can look up how many, and how to choose sprite numbers and Y positions that cost less.

## facts
- On each of its lines a sprite takes 2 cycles, plus up to 3 before it. Sprites with neighboring numbers share those 3.
- A sprite costs the same when nobody sees it. X makes no difference, and neither does the border or a display that is off.
- The only way to stop the cost is to clear the sprite's bit in `$D015`. Every Y from 0 to 255 costs something.
- **On PAL, Y 0–55 costs twice.** The VIC-II compares Y with only eight bits of the raster line. With Y 10 the sprite therefore starts in line 10 and again in line 266.

## pictures
The CPU does the same work three times. The bar is ![light blue](../images/color-e.png) light blue while it works:

![Three blue bars. The first has no balloons and is shortest, the third has four balloons and is longest](../images/sprite-cost.png)

| bar | sprites | cycles left on a PAL line |
|---|---|---:|
| top | none | 63 |
| middle | 0, 1, 2, 3 | 52 |
| bottom | 0, 2, 4, 6 | 46 |

Both lower bars show four balloons. Only their numbers differ.

## lookup — one PAL frame
| sprites | cycles |
|---|---:|
| one sprite, in view | 105 |
| one sprite at X 0, 400 or 500 (not seen) | 105 |
| one sprite at Y 0–55 | 210 |
| one sprite with double height | 210 |
| sprites 0 and 1 | 147 |
| sprites 0 and 2 | 189 |
| sprites 0, 1 and 2 | 189 |
| `$D015` = 0 | 0 |

## lookup — cycles on one line
| sprites | cycles |
|---|---:|
| 0 | 5 |
| 0, 1 | 7 |
| 0, 2 | 9 |
| 0, 1, 2, 3 | 11 |
| 0, 2, 4, 6 | 17 |
| 0–6 | 17 |
| 0–7 | 19 |
| 0–7 on a bad line | 62: one cycle is left on PAL |

All 256 combinations are measured in [../vic/timing.md](../vic/timing.md).

## lookup — free cycles right after a bad line
On a bad line the VIC-II reads the next row of text, and the CPU stops in cycle 12. It gets the bus back in cycle 55, unless a sprite takes it first. A sprite with a higher number is read later:

| lowest sprite on the next line | free cycles between bad line and sprites |
|---|---:|
| 0 | 0 |
| 1 | 2: cycles 55–56 |
| 2 | 4: cycles 55–58 |
| 3 | 6: cycles 55–60 |
| 4 | 8: cycles 55–62 |

- You do not gain any cycles, they only come at another time. Sprites 1–6 give the bus back two cycles later than 0–5, so both sets cost the same in total.
- Open side borders on a bad line need cycle 55, so sprite 0 must be off: [open-sides-over-text.md](open-sides-over-text.md).
- Used in [../display-modes/mufli.md](../display-modes/mufli.md): a register is written just before the beam reaches the first sprite.

## lookup — use
| goal | how |
|---|---|
| four sprites on the same lines | numbers 0–3, not 0, 2, 4, 6: 11 cycles instead of 17 |
| a write that must be done early on the line after a bad line | leave out sprite 0: numbers 1–6 instead of 0–5 |
| hide a sprite | clear its bit in `$D015` |
| hide a sprite without `$D015` | Y 250–255: not seen, and it only costs once |
| no line with 1 cycle left | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) |

## examples — the picture
The whole program: [../examples/sprites/cost.asm](../examples/sprites/cost.asm)

The most important lines:

```kickass excerpt
.const LINES = 24               // work: this many PAL lines
// ...
bar:                            // X = sprites, A = first line
    stx $d015
    sec
    sbc #1
    sta first
    .for (var i = 0; i < 8; i++) sta $d001 + 2*i
    lda first: #0
    jsr line
    .fill 23, NOP               // change the color at the end of the line
    lda #14
    sta $d021
    ldx #LINES
work:
    ldy #11                     // 2 + 11*5-1 + 7 = 62 cycles, almost a line
!:  dey
    bne !-
    nop
    dex
    bne work
    lda #0
    sta $d021
    sta $d015
    rts

line:
!:  cmp $d012
    bne !-
    rts

xs: .byte 50, 80, 110, 140, 170, 200, 230, 255

* = $3000
```

## examples — the numbers
The program counts the lost cycles of a frame in twelve situations. It only reaches `passed` when all of them are right.

The whole program: [../examples/sprites/cost-numbers.asm](../examples/sprites/cost-numbers.asm)

The most important lines:

```kickass excerpt
.const CASES = 12
.const LINE  = 21               // lines in a sprite
.const time = $fb
// ...
measure:                        // a frame from line 0; the timer runs for 285 lines
    jsr line0
    lda #$11
    sta $dc0e
    .fill 9000, NOP
    lda #0
    sta $dc0e
    lda $dc04
    sta time
    lda $dc05
    sta time+1
    rts
line0:
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    rts
```

## examples — cycles after a bad line
The program shows six sprites twice. Both times a `NOP` starts in cycle 11 of a bad line. With sprites 0–5 the next `NOP` starts in cycle 8 of the next line, but with sprites 1–6 it already starts in cycle 56 of the same line. Both programs are at the same place in cycle 10.

The whole program: [../examples/sprites/cost-bad-line.asm](../examples/sprites/cost-bad-line.asm)

The most important lines:

```kickass excerpt
.const LINE  = 88              // irq1; stable point two lines later
.const WAIT1 = 432             // to line 99, cycle 11
.const WAIT2 = 1100             // to a line below the first six sprites
.const WAIT3 = 2229             // to line 163, cycle 11
// ...
stable:
    lda #95                     // line 99 is a bad line inside the sprites
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    lda #%00111111              // sprites 0-5
    sta $d015
    wait(WAIT1)
low:
    nop                         // the bad line stops this one half way
low2:
    nop
low3:
    wait(WAIT2)
    lda #%01111110              // sprites 1-6, on lower lines
    sta $d015
    lda #159
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(WAIT3)
high:
    nop                         // the bad line stops this one half way
high2:
    nop
high3:
    wait(20)
    lda #0
```

## constraints
- For exact timing you MUST count every sprite that is on, also the ones that are not seen.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects 105 cycles for Y 4 fails the test, as it should.
- A copy of the last example with sprites 0–5 in both places also fails.
- The rows for lowest sprite 0–4 were measured with sprites up to number 5, 6 or 7.
- In the measurements, Y 0, 10, 29, 30, 35, 54 and 55 cost twice, and 56, 57, 100, 150, 200, 229, 250, 254 and 255 cost once.

## links
- cycles per line: [../vic/timing.md](../vic/timing.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- setup: [display.md](display.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
