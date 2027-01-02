---
type: index
domain: effects
source: codebase64.net
---

# Effects
Demo effects, from simple color bars to a turning cube with filled sides. Each page has a complete program that runs, pictures of it, and the limits you will meet when you change it.

If this is your first effect, try [raster bars](rasterbars.md) or [a scroller](scrolltext.md). [A small demo](demo.md) shows how to put several parts together with music, and [a demo from disk](multi-part.md) loads its parts while it runs. Picture formats such as FLI have their own folder, [display modes](../display-modes/README.md).

![Blue diagonal bands with dithered edges](../images/plasma-1.png)

## pages
### The start of a demo
| topic | page | what you get |
|---|---|---|
| Start from the BASIC screen | [basic-start.md](basic-start.md) | The letters of the blue screen fall down, and black closes over screen and border |
| Fireworks from the BASIC screen | [fireworks.md](fireworks.md) | Letters become sprites, fly in a curve and burst in colors |

### Text and scrollers
| topic | page | what you get |
|---|---|---|
| Scrolling text | [scrolltext.md](scrolltext.md) | `$D016` fine scroll and text move, 38 columns |
| Large letters, two rows high | [big-letters.md](big-letters.md) | A font of 16 × 16 pixels with round corners, made from the character ROM |
| Text that scrolls up over the whole screen | [credits.md](credits.md) | One pixel per frame with `$D011`, and only one screen |
| Scroller where each letter has its own height (DYCP) | [dycp.md](dycp.md) | Wave scroller; glyphs redrawn into a charset every frame |
| Scroller with large letters on a wave | [sprite-wave.md](sprite-wave.md) | 15 sprites from 8 |
| Water, fire and a pulsing menu line | [text-animation.md](text-animation.md) | Two writes per frame: `$D018` and `$D022` |
| Fade in pixel by pixel | [blending.md](blending.md) | Character set filled in scattered order, or turned into another |

### Color and plasma
| topic | page | what you get |
|---|---|---|
| Raster bars: color bars in border and screen | [rasterbars.md](rasterbars.md) | `$D020`/`$D021` on every line, bad lines included |
| Plasma | [plasma.md](plasma.md) | 1000 cells per frame from two waves |
| Plasma in 16 colors | [line-plasma.md](line-plasma.md) | Blocks of 4 × 1 pixels, 50 pictures per second |
| Fire effect | [fire.md](fire.md) | Mean of four cells below, multicolor characters |
| Mandelbrot and Julia sets | [fractals.md](fractals.md) | The whole screen in about 32 seconds, only with squares; a Julia set that moves |

### Bend and move a picture
| topic | page | what you get |
|---|---|---|
| Tech-tech / swinging (wide horizontal wave) | [swing.md](swing.md) | One of eight character sets and `$D016` per line |
| A logo that bends in two directions | [bent-picture.md](bent-picture.md) | Each column has its own height and each line its own x |
| Stretch and bend a picture up and down | [fpp.md](fpp.md) | FPP: any line of the picture on any raster line |
| Twister | [twister.md](twister.md) | A striped bar that turns and bends, in 48 angles |
| Landscape with depth (parallax) | [parallax.md](parallax.md) | Four bands at their own speed, and sprites in front |
| Background at half speed behind a level | [parallax-chars.md](parallax-chars.md) | A pattern that moves inside 16 characters |
| Move the screen down (FLD) | [fld.md](fld.md) | Delays the next bad line with YSCROLL |
| Move a bitmap up (line crunch) | [line-crunch.md](line-crunch.md) | One write per line takes a whole row away |
| Move a bitmap sideways (VSP, DMA delay) | [dma-delay.md](dma-delay.md) | One write to `$D011`, and why some machines crash |
| Scroll a bitmap in all directions (AGSP) | [agsp.md](agsp.md) | A large map in 50 pictures per second |

### 3D and stars
| topic | page | what you get |
|---|---|---|
| Starfield | [starfield.md](starfield.md) | Four speeds with `ROL` in 16 characters |
| 72 stars from 8 sprites | [sprite-stars.md](sprite-stars.md) | One pixel each, used again in 9 bands |
| 144 dots that fly towards you | [3d-dots.md](3d-dots.md) | 50 pictures per second, one piece of code for each dot |
| Several solid cubes | [filled-3d-objects.md](filled-3d-objects.md) | The nearest covers the others: sort by distance, fill line by line |
| A turning cube with filled sides | [filled-3d.md](filled-3d.md) | 16 pictures per second: draw the edges, then fill with EOR |

### Sprites and borders
| topic | page | what you get |
|---|---|---|
| Sprite multiplexer (more than 8 sprites) | [sprite-multiplexer.md](sprite-multiplexer.md) | 24 objects, sorted by Y |
| Sprites that each have their own height (DYSP) | [dysp.md](dysp.md) | Eight sprites at their own heights in open side borders, with `$D017` |
| Open top/bottom or side borders | [open-borders.md](open-borders.md) | Which lines and cycles work, sprites in the border |
| More about sprites | [sprites](../sprites/README.md) | Collisions, giant objects, masks and layers |

### Timing
| topic | page | what you get |
|---|---|---|
| Stable raster | [irq/stable-timing.md](../irq/stable-timing.md) | Needed by effects that write registers on an exact cycle |
| Avoid all bad lines and keep sprites | [no-bad-lines.md](no-bad-lines.md) | Display off only in line 48 |
| Text on 25 rows with one bad line | [text-without-bad-lines.md](text-without-bad-lines.md) | One row shown again with other character sets, and 80 balloons over it |

### Put it together
| topic | page | what you get |
|---|---|---|
| A small demo from start to end | [demo.md](demo.md) | Two parts with fades, and music and scroller that never stop |
| A demo on two disks | [two-disks.md](two-disks.md) | Asks for the other disk and notices it by itself |
| Music | [music](../music/README.md) | Play a tune while the effect runs |
| Sound | [sid](../sid/README.md) | Registers, waveforms and the filter |
| Pseudo-random number generator | [rng.md](rng.md) | X ABC: 38 cycles, 28 bytes, 8 or 16 bits |

## related
- [Display modes](../display-modes/README.md): FLI, IFLI, NUFLI and the other unofficial picture formats.
- [Tasks](../tasks/README.md): show a sprite, play a note and other first steps.
- [I/O](../io/README.md): the VIC-II and SID registers the effects write to.
- [Concepts](../concepts/README.md): bad lines, screen geometry and banking.
- [Assemblers](../asm/README.md): how to read the source code.
