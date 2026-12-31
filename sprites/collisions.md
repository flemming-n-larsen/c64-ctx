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
```kickass
// Balloons that were hit turn red. The VIC-II decides, pixel by pixel.
BasicUpstart2(start)

.const SCREEN  = $0400
.const CHARSET = $2000
.const HIT     = 10             // light red
.const FREE    = 13             // light green

* = $0810
start:
    sei
    ldx #0
!:  lda #0                      // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    ldx #79
!:  lda #1                      // rows 11-12: %01 on the left, %10 on the right
    cpx #20
    bcc left
    cpx #40
    bcc right
    cpx #60
    bcc left
right:
    lda #2
left:
    sta SCREEN + 11*40,x
    lda #8
    sta $d800 + 11*40,x
    dex
    bpl !-
    lda #$18                    // characters at $2000
    sta $d018
    lda #$18                    // multicolor on
    sta $d016
    lda #0
    sta $d020
    lda #6
    sta $d021
    lda #12                     // 01
    sta $d022
    lda #15                     // 10
    sta $d023
    ldx #7
!:  lda #BALLOON/64
    sta SCREEN + $3f8,x
    dex
    bpl !-
    ldx #16
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #$ff
    sta $d015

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
finished:                       //! pal: line=255 hits>=20
                                //! image: pal=3911fd72b0ec8a58
                                //! picture: images/collisions.png
    nop
    lda #252
!:  cmp $d012
    beq !-
    jmp frame

.var xs = List().add(60, 72, 130, 148, 210, 234, 80, 240)
.var ys = List().add(70, 78, 70,  86,  70,  70,  132, 132)
positions:
    .for (var i = 0; i < 8; i++) .byte <xs.get(i), ys.get(i)
    .byte 0

* = CHARSET
    .fill 8, 0
    .fill 8, %01010101
    .fill 8, %10101010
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

## examples — all sixteen situations
The program sets up all sixteen situations, waits a frame for each, and compares both registers with the expected values. It reaches `passed` only when all are right:

```kickass
// Sixteen situations, and what the two collision registers say about them.
BasicUpstart2(start)
//! run: cycles=8000000
.const CASES = 16
* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0
!:  lda #0
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #9
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #39
!:  lda #1
    sta $0400 + 5*40,x
    lda #2
    sta $0400 + 10*40,x
    lda #3
    sta $0400 + 15*40,x
    dex
    bpl !-
    lda #$1c
    sta $d018
    lda #$1b
    sta $d011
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
passed:                         //! pal: line=256 hits>=5
    jmp again
failed:
    inc $d020
    jmp failed

bottom:                         // wait for line 256
!:  bit $d011
    bmi !-
!:  bit $d011
    bpl !-
    rts
case: .byte 0
sprites:    .byte 3,0,7,0, 3,0,0,0, 0,0,3,3, 0,0,3,3
background: .byte 0,0,0,0, 0,1,0,1, 1,1,0,0, 3,0,0,3

// the five shapes
.const A = $80                  // full
.const L = $81                  // left half
.const R = $82                  // right half
.const D = $83                  // %01010101
.const E = $84                  // empty
.align $100
cases:
// x0 y0 x1 y1 x2 y2  shapes  mc  behind  d016 enable pad
.byte 100,60, 110,60, 200,60,  A,A,A, 0,0,$08, 3, 0,0,0          // 0 overlap
.byte 100,60, 100,60, 200,60,  L,R,A, 0,0,$08, 3, 0,0,0          // 1 boxes only
.byte 100,60, 120,60, 140,60,  A,A,A, 0,0,$08, 7, 0,0,0          // 2 chain
.byte 100,60, 124,60, 200,60,  A,A,A, 0,0,$08, 3, 0,0,0          // 3 side by side
.byte 100,60, 100,60, 200,60,  D,D,A, 3,0,$08, 3, 0,0,0          // 4 multicolor 01 on 01
.byte 100,80, 200,60, 200,60,  A,A,A, 0,0,$08, 1, 0,0,0          // 5 bg hires char 1
.byte 100,80, 200,60, 200,60,  A,A,A, 0,0,$18, 1, 0,0,0          // 6 bg multicolor 01
.byte 100,120, 200,60, 200,60, A,A,A, 0,0,$18, 1, 0,0,0          // 7 bg multicolor 10
.byte 100,160, 200,60, 200,60, A,A,A, 0,0,$18, 1, 0,0,0          // 8 bg multicolor 11
.byte 100,120, 200,60, 200,60, A,A,A, 0,1,$18, 1, 0,0,0          // 9 behind
.byte 0,120, 0,120, 200,60,    A,A,A, 0,0,$18, 3, 0,0,0          // 10 left border
.byte 100,10, 100,10, 200,60,  A,A,A, 0,0,$18, 3, 0,0,0          // 11 top border (and 266)
.byte 100,120, 200,120, 200,60, A,A,A, 0,0,$18, 3, 0,0,0         // 12 two on bg, apart
.byte 100,60, 100,60, 100,60,  E,A,A, 0,0,$18, 3, 0,0,0          // 13 empty sprite
.byte 100,252, 100,252, 200,60,A,A,A, 0,0,$18, 3, 0,0,0          // 14 bottom border
.byte 100,120, 104,120, 200,60, A,A,A, 0,0,$18, 3, 0,0,0         // 15 both kinds
* = $2000
.fill 64, $ff
.fill 21, [$ff,$f0,$00]
.byte 0
.fill 21, [$00,$0f,$ff]
.byte 0
.fill 64, $55
.fill 64, 0
* = $3000                       // characters: empty, 01, 10, 11
.fill 8, 0
.fill 8, $55
.fill 8, $aa
.fill 8, $ff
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
