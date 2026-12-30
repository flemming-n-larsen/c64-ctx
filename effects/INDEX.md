---
type: index
domain: effects
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Sprite-heavy effect route | [../sprites/advanced.md](../sprites/advanced.md) | Curated entry for DYSP, multiplexers, border usage, starfields, and underlay modes. |
| Stable raster synchronization | [../irq/stable-timing.md](../irq/stable-timing.md) | Needed by effects that write registers at an exact cycle. Tested code. |
| Open top/bottom or side borders | [open-borders.md](open-borders.md) | Which lines and cycles work, sprites in the border. Tested code. |
| Music playback, tune integration, player timing | [../music/INDEX.md](../music/INDEX.md) | IRQ player, music patterns, hard restart, PAL/NTSC timing, tune placement. |
| SID chip sound primitives and filter sweep | [../sid/INDEX.md](../sid/INDEX.md) | Raw SID registers, waveforms, note tables, filter sweep, chip detection. |
| Rasterbars (color bars in border and screen) | [rasterbars.md](rasterbars.md) | `$D020`/`$D021` on every line, bad lines included. Tested code. |
| Scrolling text | [scrolltext.md](scrolltext.md) | `$D016` fine scroll and text move, 38 columns. Tested code. |
| Flexible Line Distance (move the screen down) | [fld.md](fld.md) | Delays the next bad line with YSCROLL. Tested code. |
| Different Y Character Position (DYCP) | [dycp.md](dycp.md) | Wave scroller; glyphs redrawn into a charset every frame. Tested code. |
| Dynamic Y-position sprites (DYSP) | [dysp.md](dysp.md) | Per-sprite IRQ Y update; sprite stretching |
| Sprite multiplexer (>8 sprites) | [sprite-multiplexer.md](sprite-multiplexer.md) | Sort by Y; IRQ-driven hardware sprite recycling |
| Fire effect | [fire.md](fire.md) | 4×4 charset cells; neighbor-average algorithm; color gradient |
| Starfield | [starfield.md](starfield.md) | ROL-based or sprite-based; speed tiers |
| Plasma | [plasma.md](plasma.md) | Sine-sum color cycling; FLI plasma variant |
| Pseudo-random number generator | [rng.md](rng.md) | X ABC: 38 cycles, 28 bytes, 8 or 16 bits. Tested code. |
| Tech-tech / swinging (wide horizontal wave) | [swing.md](swing.md) | One of eight character sets and `$D016` per line. Tested code. |
| 3D Dot Scroll | [dot-scroll.md](dot-scroll.md) | Perspective trajectory table; runtime speedcode generation; raster-synchronized |
| Fractals (Julia / Mandelbrot) | [fractals.md](fractals.md) | Fixed-point iteration; square/log/exp tables; 72×56 framebuffer; multi-frame render |
| Vectors (3D wireframe / filled polygons) | [vectors.md](vectors.md) | Scanline fill; painter's algorithm; speedcode clear; sprite-based variant |
| Blending / Fading | [blending.md](blending.md) | Randomized pixel-by-pixel charset blend; CIA timer PRNG seed; color RAM fade |
| 2nd-line FLI (twisters, rotators, waving carpets) | [2nd-line-fli.md](2nd-line-fli.md) | Forced bad line on alternate lines; Bresenham segment selection; 63 free cycles/even line |
| Misc (colour flashing, frame animation) | [misc.md](misc.md) | EBC mode color register cycling; charset page flipping for animation |

For FLI, IFLI, NUFLI, UFLI, ECI and all other display mode technique specs → see [../display-modes/INDEX.md](../display-modes/INDEX.md).

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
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
