---
type: reference
domain: tools
granularity: irq-loaders
summary: "IRQ loaders and demo linkers that load from disk while effects and music run."
keywords: [trackmo, IRQ loader, Sparkle, Spindle, Bitfire, Krill, disk image, d64]
---

## facts
- Names, versions, dates and links were checked on 2026-12-30. The tools themselves have not been run for this page.
- An IRQ loader loads from disk while your interrupts keep music and effects running. A trackmo is a demo that loads this way from start to end.
- Sparkle, Spindle and Bitfire also build the disk image and unpack data. Krill's loader and Covert Bitops are loaders you build into your own setup.
- The demo *Colors* (X'2026) used Sparkle, according to its loader message and credits.

## lookup
| loader | by | newest seen | what it is |
|---|---|---|---|
| [Sparkle](https://github.com/spartaomg/Sparkle2) 3.4 | Sparta / OMG | 2026-04-27 | Loader and linker; loads in order or by number; limited saving. CSDb [261356](https://csdb.dk/release/?id=261356). The older `Sparkle` repository is no longer updated. |
| [Spindle](https://www.linusakesson.net/software/spindle/v3.php) 3.1 | Linus Åkesson (lft) | 2022-02-04 | Links, loads and unpacks for trackmos; version 3 added seeking and a 40-track mode. CSDb [214051](https://csdb.dk/release/?id=214051). |
| [Bitfire](https://github.com/bboxy/bitfire) | Bitbreaker and others | active, December 2026 | Fixed interleave, with unpacker, basic framework and disk image writer. BSD-3-Clause. |
| Krill's Loader, version 194 | Krill / Plush | 2022-11-24 | CSDb [226124](https://csdb.dk/release/?id=226124). |
| [Covert Bitops loader system](https://cadaver.github.io/tools.html) | Cadaver | — | See the tools page. |

## lookup — transfer method
From C64-Wiki's comparison; not tested here.

| method | used by | limitation |
|---|---|---|
| 2-bit + ATN, synchronous | Spindle, Krill's loader | Only one drive on the bus |
| 2-bit + ATN, asynchronous | Krill's loader | One drive; slows down when interrupted often |
| 2-bit, asynchronous | ULoad | Sprites must be off; can delay interrupts |
| 1-bit, synchronous | Covert Bitops | Slower than the others |

## lookup — disk image tools
| tool | runs on | use |
|---|---|---|
| [DirMaster](https://style64.org/dirmaster) | Windows | Look into and edit D64, D81, G64, T64 images |
| [mkd64](https://github.com/Zirias/c64_tool_mkd64) | Command line | Build D64 images from a script; last changed 2018. [Website](http://zirias.github.io/c64_tool_mkd64/) |
| `c1541` | Command line | Comes with VICE; see [../toolchains/vice.md](../toolchains/vice.md) |

## constraints
- The loader's resident code, buffers and zero-page addresses MUST be kept free in every part of the demo.
- Test on a real drive or with true drive emulation. Our VICE runs of *Colors* used `-drive8truedrive`; other settings were not tried.

## links

- fast loaders: [../io/fast-loaders.md](../io/fast-loaders.md)
- transfer protocols: [../io/data-transfer-protocols.md](../io/data-transfer-protocols.md)
- crunchers: [crunchers.md](crunchers.md)

## sources

- project page: https://github.com/spartaomg/Sparkle2
- project page: https://www.linusakesson.net/software/spindle/v3.php
- project page: https://github.com/bboxy/bitfire
- project page: https://cadaver.github.io/tools.html
- project page: https://style64.org/dirmaster
- project page: https://github.com/Zirias/c64_tool_mkd64
- release data: https://csdb.dk/
- [Comparison of IRQ loaders](https://www.c64-wiki.com/wiki/Comparison_of_IRQ_loaders) (C64-Wiki, GFDL)
