---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Two multicolor pictures in turn, half a pixel apart: 320 wide steps for almost no CPU time."
keywords: [MCI, multicolor interlace, Drazlace, True Paint, hires interlace, frame flipping, half pixel shift]
---

# Multicolor interlace: two pictures in turn
Show two multicolor pictures in turn, the second moved half a pixel, and the eye sees more shades and finer edges. It takes two register writes per frame. This page explains the method and gives the file layouts of True Paint, Fuckpaint and Drazlace.

## facts
- MCI (multicolor interlace) shows two multicolor bitmaps in turn. The second is moved one hires pixel to the right, which is half a multicolor pixel.
- This does two things at once: the eye mixes the two colors of each pixel, and edges can lie on every hires pixel.
- The work is two register writes per frame, `$DD00` and `$D016`. The interrupt runs below the picture, so it needs no stable timing.
- Both pictures share color RAM. They can share the screen matrix too, or have one each.
- Four grays give seven shades when you mix neighbors in brightness. Neighbors also flicker least; see [../colors/luma-clusters.md](../colors/luma-clusters.md).

| shade | frame A | frame B |
|---:|---|---|
| 0 | ![black](../images/color-0.png) black | ![black](../images/color-0.png) black |
| 1 | ![dark gray](../images/color-b.png) dark gray | ![black](../images/color-0.png) black |
| 2 | ![dark gray](../images/color-b.png) dark gray | ![dark gray](../images/color-b.png) dark gray |
| 3 | ![medium gray](../images/color-c.png) medium gray | ![dark gray](../images/color-b.png) dark gray |
| 4 | ![medium gray](../images/color-c.png) medium gray | ![medium gray](../images/color-c.png) medium gray |
| 5 | ![light gray](../images/color-f.png) light gray | ![medium gray](../images/color-c.png) medium gray |
| 6 | ![light gray](../images/color-f.png) light gray | ![light gray](../images/color-f.png) light gray |

## pictures
| frame A | frame B | mean of both |
|---|---|---|
| ![Ball in three grays](../images/mci-1.png) | ![Ball in three grays, other borders](../images/mci-2.png) | ![Ball in six grays](../images/mci-eye.png) |

The upper left edge of the ball, eight times larger:

| frame A | frame B | mean of both |
|---|---|---|
| ![Steps of two pixels](../images/mci-zoom-1.png) | ![Steps of two pixels, one further right](../images/mci-zoom-2.png) | ![Steps of one pixel, with more shades](../images/mci-zoom-eye.png) |

## lookup — files, unpacked
Offsets include the 2-byte load address.

| part | True Paint `.mci`, 19,434 bytes | Fuckpaint `.fp`, 19,266 | Drazlace `.drl`, 18,242 |
|---|---|---|---|
| bitmap A | `$0402` | `$0C02` | `$0802` |
| screen A | `$0002` | `$0402` | `$0402` |
| bitmap B | `$2402` | `$2C02` | `$2802` |
| screen B | `$4402` | `$0802` | the same as A |
| color RAM | `$4802` | `$0002` | `$0002` |
| background | `$03EA` | `$2B42` | `$2742` |
| shift of B | 1 pixel | 1 pixel | 0 or 1, at `$2744` |

You can show two hires pictures in turn too, without the shift. RECOIL has this layout for such a file, `.hlf`, 24,578 bytes: bitmap A `$0002`, screen A `$2802`, bitmap B `$4002`, screen B `$2402`.

## examples
The whole program: [../examples/display-modes/interlace.asm](../examples/display-modes/interlace.asm)

The most important lines:

```kickass excerpt
.const SHADES = 7                   // 4 grays in the picture, 3 more between them
// ...
irq:
    asl $d019
    lda $dd00
    eor #%00000010                  // bank $4000 <-> $c000
    sta $dd00
    lda $d016
    eor #%00000001                  // XSCROLL 0 <-> 1
    sta $d016
    jmp $ea81

// A lit ball, calculated in 320 x 200. Shade 0-6 is the sum of the two pictures: 0-3 in each.
.function shade(x, y) {
    .var dx = (x - 160) / 90
    .var dy = (y - 100) / 90
    .var d = dx*dx + dy*dy
    .if (d >= 1) .return 0
    .var light = -0.45*dx - 0.55*dy + 0.7*sqrt(1 - d)
    .return max(1, min(SHADES - 1, 1 + floor(light * 5.6)))
}
.function bits(f, col, y) {
    .var v = 0
    .for (var p = 0; p < 4; p++) {
        .var s = shade(col*8 + p*2 + f, y)
        .eval v = v*4 + (f == 0 ? ceil(s / 2) : floor(s / 2))
    }
    .return v
}
.for (var f = 0; f < 2; f++) {
    .var bank = f == 0 ? $4000 : $c000
    * = bank
    .fill 1000, $bc                 // pair 01: dark gray, pair 10: medium gray
    * = bank + $2000
    .for (var i = 0; i < 1000; i++) .for (var l = 0; l < 8; l++) {
        .byte bits(f, mod(i, 40), floor(i / 40)*8 + l)
    }
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Both frames were compared with a separate model of the ball: 0 wrong pixels.
- A copy without the XSCROLL change fails the test, as it should.

## links
- the same with character sets, in 5 KB: [text-interlace.md](text-interlace.md)
- mixing colors inside one hires cell: [hires-color-mixing.md](hires-color-mixing.md)
- with new colors on every line: [ifli.md](ifli.md)
- the bitmap modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeMci`, `DecodeFp`, `DecodeDrl`, `DecodeHlf` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
