---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Which sprite pixel is seen: sprite order, $D01B, multicolor backgrounds; tested."
keywords: [sprite priority, $D01B, sprite behind background, sprite order, sprite masking, underlay]
---

## facts
- Between sprites the lowest number wins. `$D01B` does not change that.
- Between a sprite and the picture, bit n of `$D01B` decides: 0 is in front, 1 is behind.
- "Behind" means behind the foreground only. In multicolor modes `00` and `01` are background, and `10` and `11` are foreground.
- The VIC-II first chooses the sprite, then compares that one with the picture. A sprite that is behind can therefore hide another sprite that is in front.
- The border covers everything, sprites too, until it is opened: [../effects/open-borders.md](../effects/open-borders.md).

## pictures
Solid sprites on two kinds of characters. The top band is `%11110000` in hires, the lower band `%00011011` in multicolor:

![White, red and yellow blocks on a band of green stripes, and two white blocks on a band of gray and red stripes](../images/sprite-priority.png)

| sprite | picture | what is seen |
|---|---|---|
| in front, hires | ![Solid white block over green stripes](../images/sprite-priority-0.png) | the whole sprite |
| behind, hires | ![White block with green stripes over it](../images/sprite-priority-1.png) | ![green](../images/color-5.png) green foreground covers it |
| 2 behind, 3 in front | ![Red block with green stripes, partly over a yellow block](../images/sprite-priority-2.png) | where they overlap, sprite 2 (![light red](../images/color-a.png) light red) wins and the stripes cover it.<br>Sprite 3 (![yellow](../images/color-7.png) yellow) is not seen there |
| in front, multicolor | ![Solid white block over gray and red stripes](../images/sprite-priority-3.png) | the whole sprite |
| behind, multicolor | ![White block with light gray and red stripes over it](../images/sprite-priority-4.png) | `10` ![light gray](../images/color-f.png) light gray and `11` ![red](../images/color-2.png) red cover it.<br>`01` ![gray](../images/color-c.png) gray does not |

## lookup — use
| goal | how |
|---|---|
| walk behind trees, in front of the sky | sky in `00` and `01`, trees in `10` and `11`, bit in `$D01B` set |
| cut a hole in a sprite | a sprite with a lower number, behind the picture, over it: the picture is seen through |
| hide a part of an object | a mask: see [masking.md](masking.md) |
| several layers of depth | see [layers.md](layers.md) |
| outline over a multicolor sprite | normal sprite with a lower number on top |
| extra color under a bitmap | sprite behind; see [../display-modes/ufli.md](../display-modes/ufli.md) |

## examples
```kickass
// Which sprite pixels are seen: in front of and behind two kinds of characters.
BasicUpstart2(start)

.const SCREEN  = $0400
.const CHARSET = $2000
.const SHAPE   = $3000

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
!:  lda #1                      // rows 2-3: hires characters
    sta SCREEN + 2*40,x
    lda #5
    sta $d800 + 2*40,x
    lda #2                      // rows 7-8: multicolor characters
    sta SCREEN + 7*40,x
    lda #8 + 2
    sta $d800 + 7*40,x
    dex
    bpl !-
    lda #$18                    // characters at $2000
    sta $d018
    lda #$18                    // multicolor on
    sta $d016
    lda #0
    sta $d020
    lda #6                      // 00
    sta $d021
    lda #12                     // 01
    sta $d022
    lda #15                     // 10
    sta $d023

    ldx #5
!:  lda #SHAPE/64
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    ldx #11
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #0
    sta $d010
    lda #%00100110              // behind: 1, 2 and 5
    sta $d01b
    lda #%00111111
    sta $d015

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=1294a379b97c31cb
                                //! picture: images/sprite-priority.png
                                //! zoom: images/sprite-priority-0.png from=images/sprite-priority.png area=48,43,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-1.png from=images/sprite-priority.png area=96,43,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-2.png from=images/sprite-priority.png area=144,43,48,40 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-3.png from=images/sprite-priority.png area=48,83,40,32 scale=6 grid=8x8
                                //! zoom: images/sprite-priority-4.png from=images/sprite-priority.png area=96,83,40,32 scale=6 grid=8x8
    nop
!:  cmp $d012
    beq !-
    jmp frame

colors: .byte 1, 1, 10, 7, 1, 1
positions:
    .byte 48, 64,  96, 64       // sprite 0 in front, sprite 1 behind
    .byte 144, 64, 156, 68      // sprite 2 behind, sprite 3 in front
    .byte 48, 104, 96, 104      // sprite 4 in front, sprite 5 behind

* = CHARSET
    .fill 8, 0
    .fill 8, %11110000
    .fill 8, %00011011
* = SHAPE
    .fill 63, $ff
    .byte 0
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with sprite 2 in front.
- Every pixel of the picture was compared with a separate model: no difference.

## links
- a whole picture of sprites behind text: [behind-text.md](behind-text.md)
- collisions use the same foreground rule: [collisions.md](collisions.md)
- setup: [display.md](display.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
