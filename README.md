# C64 Atlas

A reference for writing demos and games on the Commodore 64, for people and for AI agents. It explains how the machine works, shows how the tricks are done, and has programs you can run.

| | | |
|---|---|---|
| ![A cube with sides in cyan, light blue and blue](images/filled-cube.png) | ![A giant yellow balloon with the C= sign over lines of text](images/giant-object-1.png) | ![Blue diagonal bands with dithered edges](images/plasma-1.png) |
| [A turning cube with filled sides](effects/filled-3d.md) | [A giant object made of sprites](sprites/giant-object.md) | [Plasma in text mode](effects/plasma.md) |

The facts are tested. Most pages have a program that runs in the emulator VICE, and a script checks the cycles, the raster lines and the picture against what the page says. Lookup tables are compared with a primary source. Each page has a section called `verification` that tells you what was checked. Nothing has been run on a real C64 yet, so we say "tested in VICE".

All source code is for Kick Assembler.

## Where to start

| you want to | start here |
|---|---|
| write your first program in assembly | [tasks](tasks/README.md), and [Kick Assembler and VICE](toolchains/README.md) |
| understand the graphics chip | [vic](vic/README.md) |
| make an effect | [effects](effects/README.md), then [a small demo](effects/demo.md) |
| move things on the screen | [sprites](sprites/README.md) |
| make a game | [game](game/README.md) |
| play music or sound | [music](music/README.md) and [sid](sid/README.md) |
| avoid surprises | [good to know](concepts/good-to-know.md): short tips that took others a long time to find |
| look up one word, address or symbol | search [ROUTE.md](ROUTE.md) for a word, or [SYMBOLS.md](SYMBOLS.md) for an address such as `$D016` |

## All folders

Each folder has its own introduction and a list of its pages.

| folder | what is in it |
|---|---|
| **The machine** | |
| [cpu](cpu/README.md) | 6510/6502 registers, flags, instruction set, addressing modes, illegal opcodes |
| [memory](memory/README.md) | Address map, zero page, banking, ROM and RAM regions |
| [io](io/README.md) | VIC-II, SID, CIA1, CIA2, color RAM, processor port, disk formats |
| [vic](vic/README.md) | VIC-II hardware, timing, banking, screen modes, chip variants |
| [kernal](kernal/README.md) | Jump table, groups of calls, how to call them, error returns |
| [drive](drive/README.md) | Your own programs in the 1541: fast transfer, and a loader that runs beside the demo |
| [basic](basic/README.md) | Tokens, keywords, functions, errors, variables, input and output, and how to call machine code |
| [charset](charset/README.md) | PETSCII, screen codes, control codes, keyboard matrix, the characters in ROM |
| [colors](colors/README.md) | Color numbers, palette, groups of equal brightness |
| [concepts](concepts/README.md) | Banking, screen memory, bad lines, character sets, optimization overview |
| **Graphics, sound and movement** | |
| [graphics](graphics/README.md) | All 8 combinations of ECM, BMM and MCM: memory layout and where the colors come from |
| [display-modes](display-modes/README.md) | FLI, IFLI, NUFLI, UFLI, ECI, HCB, and other unofficial picture formats |
| [sprites](sprites/README.md) | Registers, display, collisions, more than 8 sprites, sprites in the border |
| [effects](effects/README.md) | Raster bars, scrollers, FLD, DYCP, fire, plasma, starfield, 3D |
| [irq](irq/README.md) | IRQ and NMI setup, raster timing, stable raster, several tasks at once |
| [sid](sid/README.md) | Registers, waveforms, envelope, note tables, filter, samples, which SID chip is in the machine |
| [music](music/README.md) | Play tunes, write a player, hard restart, PAL and NTSC speed, `.sid` files |
| [game](game/README.md) | Tile maps, scrolling, frameskip, high scores, scoring |
| **Writing the code** | |
| [tasks](tasks/README.md) | Short recipes: print, keyboard, load and save, sprites, own character set |
| [math](math/README.md) | Multiply, divide, trigonometry, fixed point, floating point, log, exp |
| [algorithms](algorithms/README.md) | Sorting, random numbers, number conversion, compression, lines, 3D |
| [optimization](optimization/README.md) | Fewer cycles, unrolled loops, speedcode, small programs, working without the KERNAL |
| [asm](asm/README.md) | Kick Assembler, and how to read source for ACME, 64tass and ca65 |
| [toolchains](toolchains/README.md) | Build with Kick Assembler, run and debug in VICE |
| [tools](tools/README.md) | Crunchers, graphics editors, music editors, emulators, transfer tools |
| [examples](examples/README.md) | The long programs as `.asm` files, one folder per subject |
| [sources](sources/README.md) | Where the facts come from, how far each source can be trusted, and scene sites |

## For AI agents

Read [AGENTS.md](AGENTS.md) first. Search [ROUTE.md](ROUTE.md) for a topic or [SYMBOLS.md](SYMBOLS.md) for an address, and read the one page that answers. Without text search, use [QUICK-ROUTE.md](QUICK-ROUTE.md). `ROUTE.md` and `SYMBOLS.md` are made from the pages by `scripts/generate-routes.ps1`.

## Help to write it

[STYLE.md](STYLE.md) says how pages are written and tested, [TOPICS.md](TOPICS.md) lists the subjects that have no page yet, and [PLAN.md](PLAN.md) says what comes next.

## Sources

The facts are compared with, or started from, the work of others:

- [mist64/c64ref](https://github.com/mist64/c64ref) (Michael Steil, BSD 2-Clause): CPU, memory, I/O, KERNAL, ROM, character set, colors
- [codebase64.net](https://codebase64.net/) (CC BY-NC-SA 4.0): effects, game programming, math, algorithms, optimization, SID, music, tools
- [c64-wiki.com](https://www.c64-wiki.com/) (GFDL): graphics modes and how the unofficial ones work
- C64 Programmer's Reference Guide (Commodore, 1982): how BASIC V2 works
- Original manuals from Commodore and others: VIC-II geometry, 1351 mouse, Passport MIDI, and how the 1541 works
- HVSC SID File Format Description: how PSID and RSID files are built, and their limits
- The manuals of Kick Assembler, ACME, 64tass and ca65: the `asm/` pages

[ATTRIBUTION.md](ATTRIBUTION.md) has the full credits.

## License

CC BY-NC-SA 4.0, see [ATTRIBUTION.md](ATTRIBUTION.md).
