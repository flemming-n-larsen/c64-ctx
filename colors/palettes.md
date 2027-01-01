---
type: reference
domain: colors
granularity: lookup
verified: source
summary: "Colodore compared with the Commodore 64 Ultimate, VICE and the 2001 palette."
keywords: [Colodore, pepto, palette comparison, VICE palette, Commodore 64 Ultimate, Ultimate 64, VPL file, wrong colors]
---

# Why the colors look different: palettes compared
The same C64 color has different RGB values in Colodore, VICE, the Commodore 64 Ultimate and older pictures. This page puts the values side by side, explains where the differences come from, and shows how to get exactly the same colors in VICE and on the Ultimate.

## facts
- The VIC-II makes a video signal, not RGB. Every RGB palette is a calculation of how that signal looks on a screen, so no palette is the official one.
- The palette used here is Colodore, by Philip Timmermann (Pepto). It is also the one in most new use: the Commodore 64 Ultimate has it built in, the THEC64 palette in VICE is the same file as VICE's Colodore palette, and c64ref uses it.
- Colodore is a formula with three controls: brightness, contrast and color (saturation). The author's default is 50, 100, 50. Palettes called Colodore differ because they use another third number.

| palette | brightness, contrast, color | differences |
|---|---|---|
| this repository, c64ref | 50, 100, 50 | the author's default |
| Commodore 64 Ultimate, Ultimate 64 | 50, 100, 60 | white is `$F7` instead of `$FF`; no other value is above `$EF` |
| `colodore.vpl` in VICE 3.11 | close to 48, 100, 70 | no value is more than 1 from the formula |

## lookup — values
| color | Colodore, used here | Commodore 64 Ultimate | `colodore.vpl` in VICE | pepto (2001) |
|---|---|---|---|---|
| `$0` black | `#000000` ![color field](../images/rgb-000000.png) | `#000000` ![color field](../images/rgb-000000.png) | `#000000` ![color field](../images/rgb-000000.png) | `#000000` ![color field](../images/rgb-000000.png) |
| `$1` white | `#FFFFFF` ![color field](../images/rgb-ffffff.png) | `#F7F7F7` ![color field](../images/rgb-f7f7f7.png) | `#FFFFFF` ![color field](../images/rgb-ffffff.png) | `#FFFFFF` ![color field](../images/rgb-ffffff.png) |
| `$2` red | `#813338` ![color field](../images/rgb-813338.png) | `#8D2F34` ![color field](../images/rgb-8d2f34.png) | `#96282E` ![color field](../images/rgb-96282e.png) | `#68372B` ![color field](../images/rgb-68372b.png) |
| `$3` cyan | `#75CEC8` ![color field](../images/rgb-75cec8.png) | `#6AD4CD` ![color field](../images/rgb-6ad4cd.png) | `#5BD6CE` ![color field](../images/rgb-5bd6ce.png) | `#70A4B2` ![color field](../images/rgb-70a4b2.png) |
| `$4` purple | `#8E3C97` ![color field](../images/rgb-8e3c97.png) | `#9835A4` ![color field](../images/rgb-9835a4.png) | `#9F2DAD` ![color field](../images/rgb-9f2dad.png) | `#6F3D86` ![color field](../images/rgb-6f3d86.png) |
| `$5` green | `#56AC4D` ![color field](../images/rgb-56ac4d.png) | `#4CB442` ![color field](../images/rgb-4cb442.png) | `#41B936` ![color field](../images/rgb-41b936.png) | `#588D43` ![color field](../images/rgb-588d43.png) |
| `$6` blue | `#2E2C9B` ![color field](../images/rgb-2e2c9b.png) | `#2C29B1` ![color field](../images/rgb-2c29b1.png) | `#2724C4` ![color field](../images/rgb-2724c4.png) | `#352879` ![color field](../images/rgb-352879.png) |
| `$7` yellow | `#EDF171` ![color field](../images/rgb-edf171.png) | `#EFEF5D` ![color field](../images/rgb-efef5d.png) | `#EFF347` ![color field](../images/rgb-eff347.png) | `#B8C76F` ![color field](../images/rgb-b8c76f.png) |
| `$8` orange | `#8E5029` ![color field](../images/rgb-8e5029.png) | `#984E20` ![color field](../images/rgb-984e20.png) | `#9F4815` ![color field](../images/rgb-9f4815.png) | `#6F4F25` ![color field](../images/rgb-6f4f25.png) |
| `$9` brown | `#553800` ![color field](../images/rgb-553800.png) | `#5B3800` ![color field](../images/rgb-5b3800.png) | `#5E3500` ![color field](../images/rgb-5e3500.png) | `#433900` ![color field](../images/rgb-433900.png) |
| `$A` light red | `#C46C71` ![color field](../images/rgb-c46c71.png) | `#D1676D` ![color field](../images/rgb-d1676d.png) | `#DA5F66` ![color field](../images/rgb-da5f66.png) | `#9A6759` ![color field](../images/rgb-9a6759.png) |
| `$B` dark gray | `#4A4A4A` ![color field](../images/rgb-4a4a4a.png) | `#4A4A4A` ![color field](../images/rgb-4a4a4a.png) | `#474747` ![color field](../images/rgb-474747.png) | `#444444` ![color field](../images/rgb-444444.png) |
| `$C` medium gray | `#7B7B7B` ![color field](../images/rgb-7b7b7b.png) | `#7B7B7B` ![color field](../images/rgb-7b7b7b.png) | `#787878` ![color field](../images/rgb-787878.png) | `#6C6C6C` ![color field](../images/rgb-6c6c6c.png) |
| `$D` light green | `#A9FF9F` ![color field](../images/rgb-a9ff9f.png) | `#9FEF93` ![color field](../images/rgb-9fef93.png) | `#91FF84` ![color field](../images/rgb-91ff84.png) | `#9AD284` ![color field](../images/rgb-9ad284.png) |
| `$E` light blue | `#706DEB` ![color field](../images/rgb-706deb.png) | `#6D6AEF` ![color field](../images/rgb-6d6aef.png) | `#6864FF` ![color field](../images/rgb-6864ff.png) | `#6C5EB5` ![color field](../images/rgb-6c5eb5.png) |
| `$F` light gray | `#B2B2B2` ![color field](../images/rgb-b2b2b2.png) | `#B2B2B2` ![color field](../images/rgb-b2b2b2.png) | `#AEAEAE` ![color field](../images/rgb-aeaeae.png) | `#959595` ![color field](../images/rgb-959595.png) |

## lookup — pepto and Colodore
Both palettes are by the same author, with the same model and the same brightness levels.

| | pepto (2001) | Colodore (2016) |
|---|---|---|
| measurement | first one | measured again with better tools |
| hues | first angles | adjusted angles; clearest in cyan |
| gamma | 2.5 to 2.2 | 2.8 to 2.2 |
| saturation | as high as brown allows without leaving RGB | adjustable |
| signal | as calculated | multiplied by 1.2 before gamma |

## lookup — VICE 3.11
| setting | what is shown |
|---|---|
| default | None of these palettes. VICE calculates its own, with saturation and contrast at 1250. |
| `-VICIIextpal -VICIIpalette <file>` | The palette file, changed by the same saturation and contrast. |
| the same, and all five color settings at 1000 | Exactly the colors in the file. |

```text
x64sc -VICIIextpal -VICIIpalette colors/colodore.vpl -VICIIsaturation 1000 -VICIIcontrast 1000 -VICIIbrightness 1000 -VICIItint 1000 -VICIIgamma 1000
```

## lookup — Commodore 64 Ultimate
The built-in colors are close to the pictures here, only a little stronger. To get exactly the same colors, copy [colodore.vpl](colodore.vpl) to the machine:

| menu entry on the file | does |
|---|---|
| Apply Palette | uses it until the machine restarts |
| Set as Default | copies it to `/flash/data` and keeps it |

## constraints
- Pictures and RGB values in this repository MUST use the first column.
- If red is `#68372B` ![color field](../images/rgb-68372b.png) in a picture, the picture has the 2001 palette. Read it with that palette.
- You MUST NOT read RGB values from a screenshot before you know its palette.

## verification
- Covers: the tables. The menu entries come from the documentation of the Ultimate 64. No real C64 was measured.
- `scripts/test-sources.ps1` calculates the first two columns with the author's formula, and compares the last two with the files in VICE 3.11. All values are equal.
- The Commodore 64 Ultimate column was also compared with the table in the firmware source at commit `5a1092b`: all 16 are equal. The same firmware has a "C64U Specific Settings" menu.
- What VICE shows was read from its settings and from the pixels of screenshots.

## links
- the 16 colors: [palette.md](palette.md)
- brightness levels: [luma-clusters.md](luma-clusters.md)
- VICE: [../toolchains/vice.md](../toolchains/vice.md)

## sources
- Philip Timmermann: [Colodore, with the formula](https://www.pepto.de/projects/colorvic/), 2017; [the 2001 palette](https://www.pepto.de/projects/colorvic/2001/); [colodore.com](https://www.colodore.com/)
- Ultimate firmware: [default_colors in u64_config.cc](https://github.com/GideonZ/1541ultimate/blob/5a1092b10635f63f946d4ed91b00bd1ff97e7974/software/u64/u64_config.cc)
- Ultimate 64 documentation: [Color Palette](https://1541u-documentation.readthedocs.io/en/latest/howto/palette.html)
- VICE 3.11: `C64/colodore.vpl`, `C64/the64.vpl` and `C64/pepto-pal.vpl`
