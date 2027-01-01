---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "What $D01E and $D01F report in sixteen situations, and what they do not; tested."
keywords: [sprite collision, $D01E, $D01F, hit detection, collision latch, multicolor collision]
---

## facts
- `$D01E` has a bit for every sprite that touched another sprite. `$D01F` has a bit for every sprite that touched the picture.
- Bits stay set until the register is read. Reading clears all eight.
- Only pixels count, not boxes. Transparent parts that overlap give nothing.
- The registers say *who* was hit, not by *whom* or *where*.

## pictures
Each balloon asks the registers whether it was hit. Hit is ![light red](../images/color-a.png) light red, not hit is ![light green](../images/color-d.png) light green:

![Eight balloons: two overlap and are red, five are green, and one on a light gray band is red](../images/collisions.png)

| balloons | result |
|---|---|
| top left | dots overlap: both hit |
| top middle | the boxes overlap by 6 × 5 dots, but only empty corners: not hit |
| top right | side by side: not hit |
| on the left band, multicolor pair `01` | background: not hit |
| on the right band, multicolor pair `10` | foreground: hit |

## lookup — sprite and sprite, `$D01E`
| situation | sprites reported |
|---|---|
| pixels overlap | both |
| boxes overlap, but the pixels do not | none |
| side by side without a gap | none |
| 0 touches 1, and 1 touches 2 | 0, 1 and 2 |
| two multicolor sprites, both with pair `01` | both |
| overlap under the closed left, top or bottom border | both |
| overlap while the display is off | both |

## lookup — sprite and picture, `$D01F`
| situation | reported |
|---|---|
| hires character, `1` pixels | yes |
| multicolor character, pair `01` | **no** |
| multicolor character, pair `10` or `11` | yes |
| sprite behind the picture (`$D01B`) | yes |
| two sprites on the picture, far from each other | both |
| display off | no |

## lookup — use
| goal | how |
|---|---|
| floor and walls that stop, decoration that does not | draw decoration with `01`, walls with `10` and `11` |
| which enemy was hit | read `$D01E` first, then compare positions of the reported sprites |
| only one question per frame | read once, keep the value in a variable |

## examples — balloons
The whole program: [../examples/sprites/collisions.asm](../examples/sprites/collisions.asm)

The most important lines:

```kickass excerpt
.const SCREEN  = $0400
.const CHARSET = $2000
.const HIT     = 10             // light red
.const FREE    = 13             // light green
// ...
frame:
    lda #252
!:  cmp $d012
    bne !-
    lda $d01e                   // all balloons are drawn: who was hit?
    ora $d01f
    ldx #0
!:  lsr
    ldy #FREE
    bcc !+
    ldy #HIT
!:  pha
    tya
    sta $d027,x
    pla
    inx
    cpx #8
    bne !--
finished:

    nop
    lda #252
!:  cmp $d012
    beq !-
    jmp frame

.var xs = List().add(60, 72, 130, 148, 210, 234, 80, 240)
```

## examples — all sixteen situations
The program sets up all sixteen situations, waits a frame for each, and compares both registers with the expected values. It reaches `passed` only when all are right.

The whole program: [../examples/sprites/collisions-situations.asm](../examples/sprites/collisions-situations.asm)

The most important lines:

```kickass excerpt
.const CASES = 16
// ...
again:
    lda #0
    sta case
next:
    lda case
    asl
    asl
    asl
    asl
    tax
    lda #0
    sta $d015
    ldy #0
!:  lda cases,x
    sta $d000,y
    inx
    iny
    cpy #6
    bne !-
    ldy #0
!:  lda cases,x
    sta $07f8,y
    inx
    iny
    cpy #3
    bne !-
    lda cases,x
    sta $d01c
    lda cases+1,x
    sta $d01b
    lda cases+2,x
    sta $d016
    jsr bottom
    lda cases+3,x
    sta $d015
    lda $d01e                   // reading clears both
    lda $d01f
    jsr bottom                  // one frame later
    ldy case
    lda $d01e
    cmp sprites,y
    bne failed
    lda $d01f
    cmp background,y
    bne failed
    inc case
    lda case
    cmp #CASES
    bne next
```

## constraints
- Read each register only once per frame. A second read gives 0, until the sprites are drawn again.
- After sprites are moved, the register MUST be read once to throw the old bits away.
- With a multiplexer the bits belong to the hardware sprite. Read them before the sprite is used again.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects a hit from pair `01`.
- The hits in the picture equal a calculation with the dots of the balloon.
- "Display off" was measured with the same program and `$0B` in `$D011`.

## links
- foreground and background pixels: [priority.md](priority.md)
- setup: [display.md](display.md)
- registers and collision interrupts: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
