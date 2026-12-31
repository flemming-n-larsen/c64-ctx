---
type: reference
domain: graphics
granularity: atomic
summary: "Names and abbreviations for 30 software display techniques that exploit VIC-II timing."
keywords: [unofficial modes, FLI family, technique names, mode abbreviations]
---

## facts
- Unofficial modes are software techniques that exploit VIC-II timing behavior, not hardware register states.
- Timing-sensitive techniques require raster IRQ precision; most of those require cycle-exact timing.
- "FLI" in a name means that the program makes extra bad lines, so colors are read more often than once per character row.
- "I" / "Interlaced" in a name means two pictures in turn, one per frame, 25 times a second each on PAL.
- "U" / "Underlay" in a name means that sprites lie under the bitmap and add colors.

## lookup

### High-resolution techniques

| abbreviation | full name | first seen | core techniques | spec | notes |
|---|---|---|---|---|---|
| `AFLI` | Advanced Flexible Line Interpretation | Apr 1990 | hires FLI | [afli.md](../display-modes/afli.md) | two new colors in every 8 × 1 pixels |
| `AH` | Advanced HiRes | Dec 1996 | — | — | name only: no description found |
| `AIFLI` | Advanced Interlaced Flexible Line Interpretation | — | hires FLI + two frames | [eci.md](../display-modes/eci.md) | AFLI with frame alternation |
| `ASSLACE` | Alternating Sprite Sieve (Inter)lace | Apr 2004 | sprites + interlace | [asslace.md](../display-modes/asslace.md) | sprite grid interleaved with interlaced frame data |
| `ECI` | Extended Colors with Interlace | Jun 1988 | hires FLI + two frames | [eci.md](../display-modes/eci.md) | two AFLI pictures in turn; four mixes in 8 × 1 pixels |
| `IAFLI` | Interlaced Advanced Flexible Line Interpretation | Apr 1990 | hires FLI + two frames | [eci.md](../display-modes/eci.md) | AFLI with frame alternation |
| `IH` | Interlaced HiRes | — | hires + two frames | [interlace.md](../display-modes/interlace.md) | two hires pictures in turn |
| `MRFLI` | Multi Resolution Flexible Line Interpretation | Feb 2010 | FLI + multiple resolutions | [mrfli.md](../display-modes/mrfli.md) | mixes hires and multicolor regions via per-line mode switching |
| `MUCSUFLI` | Multicolor Sprite Underlay Flexible Line Interpretation | May 2011 | — | — | name only: no description found |
| `MUCSUH` | Multicolor Sprite Underlay HiRes | Feb 2009 | — | — | name only: no description found |
| `MUFLI` | Multicolor Underlayed Flexible Line Interpretation | Jul 2006 | bad line every two lines + sprites under it | [mufli.md](../display-modes/mufli.md) | each sprite gets a new color and mode every two lines |
| `MUIFLI` | Multicolor Underlayed Interlaced Flexible Line Interpretation | Jul 2009 | MUFLI + two frames | [mufli.md](../display-modes/mufli.md) | two MUFLI pictures in turn |
| `NUFLI` | New Underlayed Flexible Line Interpretation | Jul 2009 | bad line every two lines + sprites under it | [nufli.md](../display-modes/nufli.md) | 320 × 200, three free colors in 8 × 2 pixels, no flicker |
| `NUIFLI` | New Underlayed Interlaced Flexible Line Interpretation | Jul 2009 | NUFLI + two frames | [nufli.md](../display-modes/nufli.md) | two NUFLI pictures in turn |
| `SH` | Super HiRes | Jan 1991 | hires + two layers of sprites | [sh.md](../display-modes/sh.md) | four colors at full resolution, 96 pixels wide |
| `SHFLI` | Super HiRes Flexible Line Interpretation | Apr 1996 | hires FLI + two layers of sprites | [shfli.md](../display-modes/shfli.md) | 96 pixels wide |
| `SHI` | Super HiRes Interlace | — | SH + two frames | [sh.md](../display-modes/sh.md) | two SH pictures in turn |
| `SHIFLI` | Super HiRes Interlaced Flexible Line Interpretation | Apr 1996 | SHFLI + two frames | [shfli.md](../display-modes/shfli.md) | two SHFLI pictures in turn |
| `SHIFXL` | Super HiRes Interlaced Flexible Line Interpretation eXtra Large | Apr 1997 | wider SHFLI | [shfli.md](../display-modes/shfli.md) | SHF-XL files are 144 pixels wide |
| `TRIFLI` | Tri Interlaced Flexible Line Interpretation | Jan 2010 | FLI + triple interlace | [trifli.md](../display-modes/trifli.md) | three alternating frames instead of two; higher perceived color count at cost of more flicker |
| `UFLI` | Underlayed Flexible Line Interpretation | Apr 1996 | bad line every two lines + sprites under it | [ufli.md](../display-modes/ufli.md) | 288 pixels wide; one color per sprite |
| `UIFLI` | Underlayed Interlaced Flexible Line Interpretation | Dec 1997 | UFLI + two frames | [ufli.md](../display-modes/ufli.md) | two UFLI pictures in turn |
| `XFLI` | eXtended Flexible Line Interpretation | Aug 2002 | hires FLI + multicolor sprites under it | [xfli.md](../display-modes/xfli.md) | 192 pixels wide; new sprite color every second line |
| `XIFLI` | eXtended Interlaced Flexible Line Interpretation | Aug 2002 | XFLI + two frames | [xfli.md](../display-modes/xfli.md) | two XFLI pictures in turn |

### Medium-resolution techniques

| abbreviation | full name | first seen | core techniques | spec | notes |
|---|---|---|---|---|---|
| `FLI` | Flexible Line Interpretation | Jul 1989 | bad line on every line | [fli.md](../display-modes/fli.md) | multicolor; new colors for `01` and `10` on every line |
| `HCB` | Half Char Bitmap | Oct 2008 | one extra bad line per character row | [hcb.md](../display-modes/hcb.md) | new colors every four lines |
| `IFLI` | Interlaced Flexible Line Interpretation | 1991 | FLI + two frames | [ifli.md](../display-modes/ifli.md) | second picture one hires pixel to the right; 136 mixes |
| `MCI` | Multicolor Interlace | — | multicolor + two frames | [interlace.md](../display-modes/interlace.md) | second picture one hires pixel to the right |
| `MUCSU` | Multicolor Sprite Underlay | — | — | — | name only: no description found |

### Low-resolution techniques

| abbreviation | full name | first seen | core techniques | spec | notes |
|---|---|---|---|---|---|
| (none) | Megatext | Jul 2004 | bitmap font rendering | [megatext.md](../display-modes/megatext.md) | oversized text rendered into bitmap; no special VIC trick |

## constraints
- Modes with two frames MUST change picture once per frame, outside the visible picture; see [../display-modes/interlace.md](../display-modes/interlace.md).
- Sprite underlay modes MUST set `$D01B` priority bits for underlay sprites so they render behind the bitmap plane.
- Sprite X positions beyond 255 MUST set the corresponding bit in `$D010`; see [../sprites/display.md](../sprites/display.md).
- FLI bug region (leftmost ~3 character columns) SHOULD be treated as a design constraint, not an error to suppress.

## links

- VIC hub: [../vic/INDEX.md](../vic/INDEX.md)
- display-modes index: [../display-modes/INDEX.md](../display-modes/INDEX.md)
- color-mixing concept: [../concepts/color-mixing.md](../concepts/color-mixing.md)
- official screen modes: [screen-modes.md](screen-modes.md)
- open borders: [../effects/open-borders.md](../effects/open-borders.md)
- sprite display: [../sprites/display.md](../sprites/display.md)
- raster IRQ: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- VIC-II registers: [../io/vic-ii.md](../io/vic-ii.md)
- VIC bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources

- c64-wiki.com: [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
- c64-wiki.com: [NUFLI](https://www.c64-wiki.com/wiki/NUFLI) — GFDL
- codebase64.net: [FLI](https://codebase64.net/doku.php?id=base:fli) — CC BY-NC-SA 4.0
