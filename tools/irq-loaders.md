---
type: reference
domain: tools
granularity: irq-loaders
verified: links
summary: "IRQ loaders and demo linkers, what each one needs, and Spindle measured."
keywords: [trackmo, IRQ loader, Sparkle, Spindle, Bitfire, Krill, disk image, d64]
---

# Load from disk while the demo runs
Loaders that read from disk while your effects and music keep running, and tools that make disk images. The table says what each loader brings with it.

## facts
- An IRQ loader loads from disk while your interrupts keep music and effects running. How one works, with tested source, is in [../drive/irq-loader.md](../drive/irq-loader.md). A trackmo is a demo that loads this way from start to end.
- Sparkle, Spindle and Bitfire also build the disk image and unpack data. Krill's loader and Covert Bitops are only loaders, so you make the disk yourself.
- The demo *Colors* (X'2026) used Sparkle, according to its loader message and credits.

## lookup
| loader | by | newest seen | what it is |
|---|---|---|---|
| [Sparkle](https://github.com/spartaomg/Sparkle2) 3.4 | Sparta / OMG | 2026-04-27 | Loader and linker; loads in order or by number; limited saving. CSDb [261356](https://csdb.dk/release/?id=261356). The older `Sparkle` repository is no longer updated. |
| [Spindle](https://www.linusakesson.net/software/spindle/v3.php) 3.1 | Linus Åkesson (lft) | 2022-02-04 | Links, loads and unpacks for trackmos; version 3 added seeking and a 40-track mode. CSDb [214051](https://csdb.dk/release/?id=214051). |
| [Bitfire](https://github.com/bboxy/bitfire) | Bitbreaker and others | active, December 2026 | Fixed interleave, with unpacker, basic framework and disk image writer. BSD-3-Clause. |
| Krill's Loader, version 194 | Krill / Plush | 2022-11-24 | CSDb [226124](https://csdb.dk/release/?id=226124). |
| [Covert Bitops loader system](https://cadaver.github.io/tools.html) | Cadaver | V3.06 | Small loader without linker; works on 1541, 1571, 1581, CMD drives and SD2IEC. Version 3 sends two bits at a time; it expects `$01` = `$35` and can save over files of the same size. |

## lookup — what the loader needs
From the documentation of each loader.

| | Spindle 3.1 | Bitfire |
|---|---|---|
| resident code | one page, `$0200` by default; you choose the page | `$7E` bytes for raw loading, below `$200` with everything on; `$F000` in the supplied `config.inc` |
| buffer | one page, `$0300` by default, free between calls | none named |
| zero page | 5 bytes, `$F4`–`$F8` by default, free between calls | at most 11 bytes: 5 for loading, 6 for unpacking |
| choosing what to load | the next job of a script, or a jump to a place in the script | by number, or the next one; 126 files per disk side |
| under I/O | yes, but never into the I/O registers or color RAM | load it packed, then unpack it under I/O with a call of its own |
| [the way it sends](../drive/transfer-methods.md) | at a fixed speed, 18 cycles for two bits, 19 with other drives on | two bits with ATN, 72 cycles per byte |
| other drives on the cable | it silences 1541, 1541-II, 1570, 1571 and 1581 | nothing said |
| 40 tracks | yes | yes, with the option `--40` |
| NTSC | yes, since 3.1 | works in VICE, not tested on a real machine, says its author |
| needed to build a disk | programs for Windows and Linux are in the package | a C compiler and ACME |
| license | MIT for the program | BSD-3-Clause |

## lookup — Spindle measured
Frames from the call until the data is unpacked and ready, on a 1541 in VICE. The data and the effects are those of [../drive/load-unpack.md](../drive/load-unpack.md), where the small loader of this repository was measured. The effect is an interrupt that takes this many cycles of each frame.

| data | bytes | packed by Spindle | PAL, 1,100 | 3,700 | 6,300 | 9,700 | NTSC, 1,100 | our loader, PAL, 1,100 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| picture | 10,048 | 3,070 | 38 | 40 | 52 | 68 | 48 | 129 |
| picture with more detail | 10,240 | 6,525 | 64 | 65 | 83 | 116 | 78 | 209 |
| program | 4,650 | 2,393 | 28 | 28 | 32 | 45 | 32 | 118 |
| random bytes | 8,000 | 8,113 | 76 | 83 | 90 | 129 | 91 | 269 |

- Spindle was 3.3 to 4.2 times as fast as our loader beside the small effect. The picture with its colors is ready after 0.8 seconds.
- An effect of 3,700 cycles, almost a fifth of the PAL frame, cost at most 7 frames. With half of the frame taken, loading took 1.6 to 1.8 times as long.
- An NTSC frame is shorter: 48 of them are 0.8 seconds, the same as 38 on PAL.
- Each number is the mean of four loads. The distance between blocks was Spindle's own choice, and its memory addresses were the default ones.

## lookup — disk image tools
| tool | runs on | use |
|---|---|---|
| [DirMaster](https://style64.org/dirmaster) | Windows | Look into and edit D64, D71, D81, G64, T64 and other images; shows Koala and other pictures |
| [mkd64](https://github.com/Zirias/c64_tool_mkd64) | Command line | Build D64 images from a script; last changed 2018. [Website](http://zirias.github.io/c64_tool_mkd64/) |
| `c1541` | Command line | Comes with VICE; see [../toolchains/vice.md](../toolchains/vice.md) |

## constraints
- The loader's resident code (the part that stays in memory), its buffers and its zero-page addresses MUST be kept free in every part of the demo.
- Test on a real drive or with true drive emulation. Our VICE runs of *Colors* used `-drive8truedrive`; other settings were not tried.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The second table was compared with the Spindle 3.1 manual and release notes and with Bitfire's `readme.txt`, `README.md` and `config.inc` on 2027-01-02. What a loader does and needs is taken from its own documentation.
- Spindle 3.1 was run in VICE 3.11 x64sc with its own disk image writer: 16 loads for each of the five columns, with every byte compared after each load and no wrong bytes. The repository's tests do not repeat this. The other loaders have not been run.

## links

- serial bus with the KERNAL: [../kernal/serial-bus.md](../kernal/serial-bus.md)
- crunchers: [crunchers.md](crunchers.md)

## sources

- project page: https://github.com/spartaomg/Sparkle2
- project page: https://www.linusakesson.net/software/spindle/v3.php
- manual: https://www.linusakesson.net/software/spindle/v3manual.pdf
- project page: https://github.com/bboxy/bitfire
- project page: https://cadaver.github.io/tools.html
- project page: https://style64.org/dirmaster
- project page: https://github.com/Zirias/c64_tool_mkd64
- release data: https://csdb.dk/
