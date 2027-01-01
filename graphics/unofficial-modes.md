---
type: reference
domain: graphics
granularity: atomic
verified: pages
summary: "What FLI, IFLI, AFLI, NUFLI, SHFLI and 17 other mode names mean, and where each is explained."
keywords: [unofficial modes, FLI family, technique names, mode abbreviations]
---

# Names of the unofficial picture modes
FLI, IFLI, NUFLI and 19 more names of picture modes: what each stands for, how the mode is made, and which page explains it.

## facts
- These modes are not built into the VIC-II. A program makes them by changing registers while the picture is drawn, most of them at an exact cycle.
- "FLI" in a name means that the program makes extra [bad lines](../concepts/vic-bad-lines.md), so the VIC-II reads colors more often than once per character row.
- "I" / "Interlaced" in a name means two pictures in turn, one per frame. On PAL, each is shown 25 times a second.
- "U" / "Underlay" in a name means that sprites lie under the bitmap and add colors.

## lookup

### Hires pixels

| name | stands for | how | page | notes |
|---|---|---|---|---|
| `AFLI` | Advanced Flexible Line Interpretation | hires FLI | [afli.md](../display-modes/afli.md) | two new colors in every 8 × 1 pixels |
| `AIFLI` | Advanced Interlaced Flexible Line Interpretation | hires FLI + two frames | [eci.md](../display-modes/eci.md) | AFLI with frame alternation |
| `ECI` | Extended Colors with Interlace | hires FLI + two frames | [eci.md](../display-modes/eci.md) | two AFLI pictures in turn; four mixes in 8 × 1 pixels |
| `IAFLI` | Interlaced Advanced Flexible Line Interpretation | hires FLI + two frames | [eci.md](../display-modes/eci.md) | AFLI with frame alternation |
| `IH` | Interlaced HiRes | hires + two frames | [interlace.md](../display-modes/interlace.md) | two hires pictures in turn |
| `MUFLI` | Multicolor Underlayed Flexible Line Interpretation | bad line every two lines + sprites under it | [mufli.md](../display-modes/mufli.md) | each sprite gets a new color and mode every two lines |
| `MUIFLI` | Multicolor Underlayed Interlaced Flexible Line Interpretation | MUFLI + two frames | [mufli.md](../display-modes/mufli.md) | two MUFLI pictures in turn |
| `NUFLI` | New Underlayed Flexible Line Interpretation | bad line every two lines + sprites under it | [nufli.md](../display-modes/nufli.md) | 320 × 200, three free colors in 8 × 2 pixels, no flicker |
| `NUIFLI` | New Underlayed Interlaced Flexible Line Interpretation | NUFLI + two frames | [nufli.md](../display-modes/nufli.md) | two NUFLI pictures in turn |
| `SH` | Super HiRes | hires + two layers of sprites | [sh.md](../display-modes/sh.md) | four colors at full resolution, 96 pixels wide |
| `SHFLI` | Super HiRes Flexible Line Interpretation | hires FLI + two layers of sprites | [shfli.md](../display-modes/shfli.md) | 96 pixels wide |
| `SHI` | Super HiRes Interlace | SH + two frames | [sh.md](../display-modes/sh.md) | two SH pictures in turn |
| `SHIFLI` | Super HiRes Interlaced Flexible Line Interpretation | SHFLI + two frames | [shfli.md](../display-modes/shfli.md) | two SHFLI pictures in turn |
| `SHIFXL` | Super HiRes Interlaced Flexible Line Interpretation eXtra Large | wider SHFLI | [shfli.md](../display-modes/shfli.md) | SHF-XL files are 144 pixels wide |
| `UFLI` | Underlayed Flexible Line Interpretation | bad line every two lines + sprites under it | [ufli.md](../display-modes/ufli.md) | 288 pixels wide; one color per sprite |
| `UIFLI` | Underlayed Interlaced Flexible Line Interpretation | UFLI + two frames | [ufli.md](../display-modes/ufli.md) | two UFLI pictures in turn |
| `XFLI` | eXtended Flexible Line Interpretation | hires FLI + multicolor sprites under it | [xfli.md](../display-modes/xfli.md) | 192 pixels wide; new sprite color every second line |
| `XIFLI` | eXtended Interlaced Flexible Line Interpretation | XFLI + two frames | [xfli.md](../display-modes/xfli.md) | two XFLI pictures in turn |

### Multicolor pixels

| name | stands for | how | page | notes |
|---|---|---|---|---|
| `FLI` | Flexible Line Interpretation | bad line on every line | [fli.md](../display-modes/fli.md) | multicolor; new colors for `01` and `10` on every line |
| `HCB` | Half Char Bitmap | one extra bad line per character row | [hcb.md](../display-modes/hcb.md) | new colors every four lines |
| `IFLI` | Interlaced Flexible Line Interpretation | FLI + two frames | [ifli.md](../display-modes/ifli.md) | second picture one hires pixel to the right; 136 mixes |
| `MCI` | Multicolor Interlace | multicolor + two frames | [interlace.md](../display-modes/interlace.md) | second picture one hires pixel to the right |

## constraints
- Files of the same mode differ from editor to editor. Sizes and programs are in [../tools/graphics-editors.md](../tools/graphics-editors.md).
- Modes with two frames flicker, and the mixed colors look different on every screen; see [../concepts/color-mixing.md](../concepts/color-mixing.md).

## verification
- Every mode in the tables links to a page with a program that runs in VICE. Modes that are close to each other share a page. This page only collects the names.
- Names and what they stand for come from C64-Wiki.

## links
- the modes built into the chip: [screen-modes.md](screen-modes.md)
- modes without a name of their own: [../display-modes/README.md](../display-modes/README.md)

## sources
- c64-wiki.com: [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
