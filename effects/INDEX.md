---
type: index
domain: effects
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Sprite-heavy effect route | [../sprites/INDEX.md](../sprites/INDEX.md) | DYSP, multiplexer, borders, priority, cost, underlay. |
| Stable raster synchronization | [../irq/stable-timing.md](../irq/stable-timing.md) | Needed by effects that write registers at an exact cycle. Tested code. |
| Avoid all bad lines and keep sprites | [no-bad-lines.md](no-bad-lines.md) | Display off only in line 48. Tested code. |
| Text on 25 rows with one bad line | [text-without-bad-lines.md](text-without-bad-lines.md) | One row shown again with other character sets, and 80 balloons over it. Tested code. |
| Open top/bottom or side borders | [open-borders.md](open-borders.md) | Which lines and cycles work, sprites in the border. Tested code. |
| Music playback, tune integration, player timing | [../music/INDEX.md](../music/INDEX.md) | IRQ player, music patterns, hard restart, PAL/NTSC timing, tune placement. |
| SID chip sound primitives and filter sweep | [../sid/INDEX.md](../sid/INDEX.md) | Raw SID registers, waveforms, note tables, filter sweep, chip detection. |
| Rasterbars (color bars in border and screen) | [rasterbars.md](rasterbars.md) | `$D020`/`$D021` on every line, bad lines included. Tested code. |
| Scrolling text | [scrolltext.md](scrolltext.md) | `$D016` fine scroll and text move, 38 columns. Tested code. |
| Flexible Line Distance (move the screen down) | [fld.md](fld.md) | Delays the next bad line with YSCROLL. Tested code. |
| Different Y Character Position (DYCP) | [dycp.md](dycp.md) | Wave scroller; glyphs redrawn into a charset every frame. Tested code. |
| Different Y Sprite Position (DYSP) | [dysp.md](dysp.md) | Eight sprites at their own heights in open side borders, with `$D017`. Tested code. |
| Sprite multiplexer (more than 8 sprites) | [sprite-multiplexer.md](sprite-multiplexer.md) | 24 objects, sorted by Y. Tested code. |
| Fire effect | [fire.md](fire.md) | Mean of four cells below, multicolor characters. Tested code. |
| Starfield | [starfield.md](starfield.md) | Four speeds with `ROL` in 16 characters. Tested code. |
| Plasma | [plasma.md](plasma.md) | 1000 cells per frame from two waves. Tested code. |
| Pseudo-random number generator | [rng.md](rng.md) | X ABC: 38 cycles, 28 bytes, 8 or 16 bits. Tested code. |
| Tech-tech / swinging (wide horizontal wave) | [swing.md](swing.md) | One of eight character sets and `$D016` per line. Tested code. |
| Fade in pixel by pixel | [blending.md](blending.md) | Character set filled in scattered order. Tested code. |

For FLI, IFLI, NUFLI, UFLI, ECI and all other display mode technique specs → see [../display-modes/INDEX.md](../display-modes/INDEX.md).

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| 144 dots that fly towards you, 50 pictures per second: one piece of code for each dot. | [3d-dots.md](3d-dots.md) | 3D dots, 3D starfield, dot field, perspective, generated code, plot |
| A logo that bends in two directions: each column has its own height, each line its own x. | [bent-picture.md](bent-picture.md) | bending logo, bent picture, two waves, rubber, tech-tech, D016, distort |
| Text that scrolls up over the whole screen with $D011, one pixel per frame, one screen. | [credits.md](credits.md) | credits, vertical scroll, scroll up, D011, YSCROLL, 24 rows, end text |
| A demo from start to end: two parts with fades, and music and scroller that never stop. | [demo.md](demo.md) | demo, demo structure, parts, script, fade, transition, intro, sequencer |
| A turning cube with filled sides, 16 pictures per second: draw the edges, then fill with EOR. | [filled-3d.md](filled-3d.md) | filled 3D, filled vectors, EOR fill, EOR filler, solid cube, polygon, multicolor |
| FPP: show any line of a picture on any raster line, to stretch and bend it up and down. | [fpp.md](fpp.md) | FPP, flexible pixel position, stretcher, line doubling, rubber picture, D018, D011 |
| Mandelbrot and Julia sets on the whole screen in about 32 seconds each, only with squares. | [fractals.md](fractals.md) | fractal, Mandelbrot, Julia set, table of squares, fixed point |
| Plasma with blocks of 4 x 1 pixels in 16 colors, 50 pictures per second, with FPP. | [line-plasma.md](line-plasma.md) | plasma, FLI plasma, FPP, color plasma, sine sum, D018, DD00 |
| 72 stars at any place from 8 sprites: one pixel each, used again in 9 bands of the screen. | [sprite-stars.md](sprite-stars.md) | sprite stars, starfield, sprite multiplexer, parallax, stars over picture |
| A scroller of 15 large sprite letters on a wave, with 8 hardware sprites. | [sprite-wave.md](sprite-wave.md) | sprite scroller, sprite letters, wave scroller, sine scroller, multiplexer, big letters |
| Water, fire and a pulsing menu line with two writes per frame: $D018 and $D022. | [text-animation.md](text-animation.md) | character animation, charset animation, pulsing text, D018, ECM, water, menu |
| Twister: a striped bar that turns and bends, one angle per raster line, 48 angles. | [twister.md](twister.md) | twister, turning bar, FPP, D018, rotation, column |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Display modes | [../display-modes/INDEX.md](../display-modes/INDEX.md) | FLI/IFLI/NUFLI and all unofficial display mode technique specs |
| sprites | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite-specific discovery path for the subset of effects built on hardware sprites. |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Prerequisite recipes: raster IRQ setup, sprite display, SID gate |
| I/O | [../io/INDEX.md](../io/INDEX.md) | VIC-II and SID hardware registers used by effects |
| Concepts | [../concepts/INDEX.md](../concepts/INDEX.md) | Timing constraints: bad lines, screen geometry, banking |
| ASM | [../asm/INDEX.md](../asm/INDEX.md) | Assembler syntax for effect source code |
