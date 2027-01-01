---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Which sprite pixel is seen: sprite order, $D01B, multicolor backgrounds; tested."
keywords: [sprite priority, $D01B, sprite behind background, sprite order, sprite masking, underlay]
---

# Which sprite is in front
When sprites and the picture overlap, the VIC-II has to choose which one you see. These are its rules, with a picture of each case and what you can use it for.

## facts
- When two sprites overlap, the one with the lowest number wins. `$D01B` does not change that.
- Between sprite n and the picture, bit n of `$D01B` decides: with 0 the sprite is in front, and with 1 it is behind.
- "Behind" means behind the foreground only. In multicolor modes `00` and `01` are background, and `10` and `11` are foreground.
- The VIC-II first chooses between the sprites, and then compares the winner with the picture. A sprite behind the picture can therefore hide another sprite that is in front of it.
- The border covers everything, sprites too, until you open it: [../effects/open-borders.md](../effects/open-borders.md).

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
| cut a hole in a sprite | place a sprite with a lower number over it, behind the picture: you see the picture through the hole |
| hide a part of an object | a mask: see [masking.md](masking.md) |
| several layers of depth | see [layers.md](layers.md) |
| outline over a multicolor sprite | normal sprite with a lower number on top |
| extra color under a bitmap | sprite behind; see [../display-modes/ufli.md](../display-modes/ufli.md) |

## examples
The whole program: [../examples/sprites/priority.asm](../examples/sprites/priority.asm)

The most important lines:

```kickass excerpt
.const SCREEN  = $0400
.const CHARSET = $2000
.const SHAPE   = $3000
// ...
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
// ...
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
- A copy with sprite 2 in front fails the test, as it should.
- Every pixel of the picture was compared with a separate model: no difference.

## links
- a whole picture of sprites behind text: [behind-text.md](behind-text.md)
- collisions use the same foreground rule: [collisions.md](collisions.md)
- setup: [display.md](display.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
