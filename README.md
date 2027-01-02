# C64 Atlas

A reference for writing demos and games on the Commodore 64, for people and for AI agents. It explains how the machine works, shows how the tricks are done, and has programs you can run.

| | | |
|---|---|---|
| ![A cube with sides in cyan, light blue and blue](images/filled-cube.png) | ![A giant yellow balloon with the C= sign over lines of text](images/giant-object-1.png) | ![Blue diagonal bands with dithered edges](images/plasma-1.png) |
| [A turning cube with filled sides](effects/filled-3d.md) | [A giant object made of sprites](sprites/giant-object.md) | [Plasma in text mode](effects/plasma.md) |

The facts are tested. Most pages have a program that runs in the emulator VICE, and a script checks the cycles, the raster lines and the picture against what the page says. Lookup tables are compared with a primary source. Each page has a section called `verification` that tells you what was checked. Nothing has been run on a real C64 yet, so we say "tested in VICE".

All source code is for Kick Assembler.

## What this is for

Almost everything you need to know about programming the C64 has already been found out and written down, but it is spread over wikis, articles, magazines, manuals, forums and source code. C64 Atlas has four aims:

- **Use what exists.** Collect that knowledge in one place, free for everybody.
- **Avoid passing on mistakes.** Articles and listings can have bugs, and a bug is easily copied from page to page. Here code is run and facts are checked before a page is marked as verified. Errors found in a source are listed with the evidence in [sources/README.md](sources/README.md#known-source-errors), so that others can avoid them too. This repository can have mistakes as well: please report them.
- **Add what is missing.** Fill the gaps with new pages, measurements and programs.
- **Be one place to point an AI agent to.** An agent that helps you write C64 code can find the technical documentation here, and does not have to guess.

The knowledge belongs to the people who found it and shared it. C64 Atlas does not claim their discoveries as its own and is not meant to replace their sites: follow the links and visit them. Every page names its sources, and [ATTRIBUTION.md](ATTRIBUTION.md) lists the people, sites, manuals and programs behind the whole collection. It also says which parts are built on somebody else's code or data, and under which license.

Is your work used here without your name, or with a wrong name or link? Or do you not want it used? [Open an issue](https://github.com/flemming-n-larsen/c64-ctx/issues), and it will be corrected or removed.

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
| [drive](drive/README.md) | Your own programs in the 1541: fast transfer, a loader that runs beside the demo, and a fast `LOAD` |
| [basic](basic/README.md) | Tokens, keywords, functions, errors, variables, input and output, and how to call machine code |
| [charset](charset/README.md) | PETSCII, screen codes, control codes, keyboard matrix, the characters in ROM |
| [colors](colors/README.md) | Color numbers, palette, groups of equal brightness |
| [concepts](concepts/README.md) | Banking, screen memory, bad lines, character sets, optimization overview |
| **Graphics, sound and movement** | |
| [graphics](graphics/README.md) | All 8 combinations of ECM, BMM and MCM: memory layout and where the colors come from |
| [display-modes](display-modes/README.md) | FLI, IFLI, NUFLI, UFLI, ECI, HCB, and other unofficial picture formats |
| [sprites](sprites/README.md) | Registers, display, collisions, more than 8 sprites, sprites in the border |
| [effects](effects/README.md) | Raster bars, scrollers, parallax, VSP, FLD, DYCP, fire, plasma, starfield, 3D |
| [irq](irq/README.md) | IRQ and NMI setup, raster timing, stable raster, several tasks at once |
| [sid](sid/README.md) | Registers, waveforms, envelope, note tables, filter, samples, which SID chip is in the machine |
| [music](music/README.md) | Play tunes, sound effects, write a player, hard restart, PAL and NTSC speed, `.sid` files |
| [game](game/README.md) | Tile maps, scrolling, frameskip, high scores, scoring |
| **Writing the code** | |
| [tasks](tasks/README.md) | Short recipes: print, keyboard, load and save, sprites, own character set |
| [math](math/README.md) | Multiply, divide, trigonometry, fixed point, floating point, log, exp |
| [algorithms](algorithms/README.md) | Sorting, random numbers, number conversion, compression, packers compared, lines, 3D |
| [optimization](optimization/README.md) | Fewer cycles, unrolled loops, speedcode, small programs, working without the KERNAL |
| [asm](asm/README.md) | Kick Assembler, and how to read source for ACME, 64tass and ca65 |
| [toolchains](toolchains/README.md) | Build with Kick Assembler, run and debug in VICE |
| [tools](tools/README.md) | Crunchers, graphics editors, music editors, emulators, transfer tools |
| [examples](examples/README.md) | The long programs as `.asm` files, one folder per subject |
| [sources](sources/README.md) | Where the facts come from, how far each source can be trusted, and scene sites |

## For AI agents

Read [AGENTS.md](AGENTS.md) first. Search [ROUTE.md](ROUTE.md) for a topic or [SYMBOLS.md](SYMBOLS.md) for an address, and read the one page that answers. Without text search, use [QUICK-ROUTE.md](QUICK-ROUTE.md). `ROUTE.md` and `SYMBOLS.md` are made from the pages by `scripts/generate-routes.ps1`.

## Help to write it

Found an error, or is a subject missing? [Tell us](CONTRIBUTING.md). That page also says how to change something yourself.

[STYLE.md](STYLE.md) says how pages are written and tested, [TOPICS.md](TOPICS.md) lists the subjects that have no page yet, and [PLAN.md](PLAN.md) says what comes next.

## Sources

[ATTRIBUTION.md](ATTRIBUTION.md) credits everybody whose work is used. [sources/README.md](sources/README.md) tells how far each source is trusted, and which errors were found in them.

## License

CC BY-NC-SA 4.0, see [LICENSE](LICENSE). Parts by others keep their own license, see [ATTRIBUTION.md](ATTRIBUTION.md).
