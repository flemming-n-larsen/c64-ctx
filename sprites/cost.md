---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Cycles sprites take, also when hidden, and how to choose numbers and Y; tested."
keywords: [sprite DMA, sprite cycles, off-screen sprite, sprite cost, Y position, sprite numbers, after a bad line]
---

## facts
- A sprite takes 2 cycles per line, plus up to 3 before it. Neighboring numbers share the 3.
- It costs the same when nobody sees it: X does not matter, and neither does the border or a display that is off.
- Only `$D015` stops it. There is no Y from 0 to 255 that costs nothing.
- **Y 0–55 costs twice on PAL.** Only eight bits of the raster line are compared, so Y 10 starts the sprite in line 10 and again in line 266.

## pictures
The same work three times. The bar is ![light blue](../images/color-e.png) light blue while the CPU works:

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
The CPU stops in cycle 12 of a bad line and gets the bus back in cycle 55, unless a sprite takes it first. A sprite with a higher number is read later:

| lowest sprite on the next line | free cycles between bad line and sprites |
|---|---:|
| 0 | 0 |
| 1 | 2: cycles 55–56 |
| 2 | 4: cycles 55–58 |
| 3 | 6: cycles 55–60 |
| 4 | 8: cycles 55–62 |

- The cycles are moved, not won. Sprites 1–6 give back two cycles later than 0–5, so both sets cost the same in total.
- Open side borders on a bad line need cycle 55, so sprite 0 must be off: [open-sides-over-text.md](open-sides-over-text.md).
- Used in [../display-modes/mufli.md](../display-modes/mufli.md): a register is written just before the beam reaches the first sprite.

## lookup — use
| goal | how |
|---|---|
| four sprites on the same lines | numbers 0–3, not 0, 2, 4, 6: 11 cycles instead of 17 |
| a write that must be done early on the line after a bad line | leave out sprite 0: numbers 1–6 instead of 0–5 |
| hide a sprite | clear its bit in `$D015` |
| hide a sprite without `$D015` | Y 250–255: not seen, and only one round |
| no line with 1 cycle left | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) |

## examples — the picture
```kickass
// The same work three times. A light bar shows how long it takes.
BasicUpstart2(start)

.const LINES = 24               // work: this many PAL lines

* = $0810
start:
    sei
    lda #0
    sta $3fff                   // plain background
    sta $d020
    sta $d010
    sta $d021
    lda #$ff
    sta $d017                   // double height: 42 lines
    ldx #7
!:  lda #BALLOON/64
    sta $07f8,x
    lda #1
    sta $d027,x
    txa
    asl
    tay
    lda xs,x
    sta $d000,y
    dex
    bpl !-

frame:
!:  bit $d011
    bmi !-
    lda #46
    jsr line
    lda #$0b                    // no bad lines in this frame
    sta $d011
    lda #49
    jsr line
    lda #$1b
    sta $d011

    ldx #0                      // no sprites
    lda #70
    jsr bar
    ldx #%00001111              // sprites 0-3
    lda #120
    jsr bar
    ldx #%01010101              // sprites 0, 2, 4, 6
    lda #180
    jsr bar
    lda #252
    jsr line
finished:                       //! pal: line=252 hits>=20
                                //! picture: images/sprite-cost.png
    nop
!:  bit $d011
    bpl !-
    jmp frame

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

## examples — the numbers
The program counts the lost cycles of a frame in twelve situations. It reaches `passed` only when all are right:

```kickass
// What sprites cost in a whole frame. The timer counts the lost cycles.
BasicUpstart2(start)
//! run: cycles=8000000

.const CASES = 12
.const LINE  = 21               // lines in a sprite
.const time = $fb

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc04
    sta $dc05
    lda #$0b                    // display off: no bad lines
    sta $d011
again:
    ldx #0
    stx $d015
    jsr measure                 // a frame without sprites
    lda time
    sta none
    lda time+1
    sta none+1
    ldx #0
next:
    lda enable,x
    sta $d015
    lda xlow,x
    sta $d000
    sta $d002
    sta $d004
    lda xhigh,x
    sta $d010
    lda ypos,x
    sta $d001
    sta $d003
    sta $d005
    lda tall,x
    sta $d017
    jsr measure
    jsr measure
    sec
    lda none
    sbc time
    sta lost
    lda none+1
    sbc time+1
    bne failed
    lda lost: #0
    cmp expect,x
    bne failed
    inx
    cpx #CASES
    bne next
    jsr line0
passed:                         //! pal: line=0 hits>=5
    jmp again
failed:
    inc $d020
    jmp failed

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
none: .word 0
//            in view  X=0   X=400 X=500 Y=60  Y=4   Y=57  tall  two   0 + 2 three none
enable: .byte 1,       1,    1,    1,    1,    1,    1,    1,    3,    5,    7,    0
xlow:   .byte 100,     0,    <400, <500, 100,  100,  100,  100,  100,  100,  100,  100
xhigh:  .byte 0,       0,    7,    7,    0,    0,    0,    0,    0,    0,    0,    0
ypos:   .byte 100,     100,  100,  100,  60,   4,    57,   100,  100,  100,  100,  100
tall:   .byte 0,       0,    0,    0,    0,    0,    0,    1,    0,    0,    0,    0
expect: .byte 5*LINE,5*LINE,5*LINE,5*LINE,5*LINE,10*LINE,5*LINE,10*LINE,7*LINE,9*LINE,9*LINE,0
```

## examples — cycles after a bad line
Six sprites twice, with a `NOP` that starts in cycle 11 of a bad line. The next `NOP` starts in cycle 8 of the next line with sprites 0–5, but already in cycle 56 of the same line with sprites 1–6. Both programs are at the same place in cycle 10:

```kickass
// The first cycles after a bad line, with six sprites: numbers 0-5, then 1-6.
BasicUpstart2(start)
//! run: cycles=6000000
.const LINE  = 88              // irq1; stable point two lines later
.const WAIT1 = 432             // to line 99, cycle 11
.const WAIT2 = 1100             // to a line below the first six sprites
.const WAIT3 = 2229             // to line 163, cycle 11
.macro wait(n) {
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}
* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    ldx #7
!:  txa
    asl
    tay
    lda xs,x
    sta $d000,y
    dex
    bpl !-
    lda #0
    sta $d010
    sta $d015
    sta $d017
    lda #$1b
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:
    inc count
    bne main
    jmp main
count: .byte 0
xs: .byte 40,70,100,130,160,190,220,250
    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:
    lda #95                     // line 99 is a bad line inside the sprites
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    lda #%00111111              // sprites 0-5
    sta $d015
    wait(WAIT1)
low:                            //! pal: line=99 cycle=11 hits>=100
    nop                         // the bad line stops this one half way
low2:                           //! pal: line=100 cycle=8 hits>=100
    nop
low3:                           //! pal: line=100 cycle=10 hits>=100
    wait(WAIT2)
    lda #%01111110              // sprites 1-6, on lower lines
    sta $d015
    lda #159
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(WAIT3)
high:                           //! pal: line=163 cycle=11 hits>=100
    nop                         // the bad line stops this one half way
high2:                          //! pal: line=163 cycle=56 hits>=100
    nop
high3:                          //! pal: line=164 cycle=10 hits>=100
    wait(20)
    lda #0
    sta $d015
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti
```

## constraints
- Exact timing MUST count every sprite that is on, also the ones that are not seen.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects 105 cycles for Y 4.
- A copy of the last example with sprites 0–5 in both places was seen to fail.
- The rows for lowest sprite 0–4 were measured with sprites up to number 5, 6 or 7.
- Y 0, 10, 29, 30, 35, 54 and 55 were seen to cost twice, and 56, 57, 100, 150, 200, 229, 250, 254 and 255 once.

## links
- cycles per line: [../vic/timing.md](../vic/timing.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- setup: [display.md](display.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
