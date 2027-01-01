# c64-ctx

A structured Markdown knowledge base for Commodore 64 development, organized for AI agent consumption. Every file is compact and citation-backed. Agents resolve a question in one hop — search `ROUTE.md` for a topic or `SYMBOLS.md` for a `$`-address, then read the single page that answers it. `ROUTE.md` and `SYMBOLS.md` are generated from page front matter by `scripts/generate-routes.ps1`. Each folder has a `README.md` that introduces the subject and lists its pages.

## Entry points

| goal | start here |
|---|---|
| Find a page by topic or jargon (search, do not read whole) | [ROUTE.md](ROUTE.md) |
| Find the page owning a `$`-address or KERNAL symbol | [SYMBOLS.md](SYMBOLS.md) |
| Any C64 question (no narrower entry known) | [QUICK-ROUTE.md](QUICK-ROUTE.md) |
| Agent consumption rules | [AGENTS.md](AGENTS.md) |
| File style and naming rules | [STYLE.md](STYLE.md) |
| Source corpus and provenance policy | [sources/README.md](sources/README.md) |
| License and attribution | [ATTRIBUTION.md](ATTRIBUTION.md) |

## Domains

| domain | index | covers |
|---|---|---|
| `cpu` | [cpu/README.md](cpu/README.md) | 6510/6502 registers, flags, instruction set, addressing modes, illegal opcodes |
| `memory` | [memory/README.md](memory/README.md) | Address map, zero page, banking, ROM/RAM regions |
| `io` | [io/README.md](io/README.md) | VIC-II, SID, CIA1, CIA2, color RAM, processor port, disk formats |
| `vic` | [vic/README.md](vic/README.md) | VIC-II hardware, timing, banking, screen modes, chip variants |
| `sprites` | [sprites/README.md](sprites/README.md) | Sprite registers, display, collisions, multiplexers, border effects |
| `irq` | [irq/README.md](irq/README.md) | IRQ/NMI setup, raster timing, stable sync, cooperative flow |
| `sid` | [sid/README.md](sid/README.md) | SID registers, waveforms, envelope, note tables, filter, samples, chip detection |
| `music` | [music/README.md](music/README.md) | Play tunes, write a player, hard restart, PAL/NTSC speed, `.sid` files |
| `kernal` | [kernal/README.md](kernal/README.md) | Jump table, API families, calling conventions, error returns |
| `basic` | [basic/README.md](basic/README.md) | Tokens, keywords, functions, errors, variables, I/O, machine-code bridge |
| `charset` | [charset/README.md](charset/README.md) | PETSCII, screen codes, control codes, keyboard matrix, chargen bitmaps |
| `colors` | [colors/README.md](colors/README.md) | Color numbers, palette, luma clusters |
| `graphics` | [graphics/README.md](graphics/README.md) | All 8 ECM/BMM/MCM VIC-II mode combinations; memory layout; color sources |
| `display-modes` | [display-modes/README.md](display-modes/README.md) | FLI, IFLI, NUFLI, UFLI, ECI, HCB, and other unofficial picture formats |
| `concepts` | [concepts/README.md](concepts/README.md) | Banking, screen memory, bad lines, character sets, optimization overview |
| `effects` | [effects/README.md](effects/README.md) | Rasterbars, scrollers, FLD, DYCP, fire, plasma, starfield, vectors |
| `game` | [game/README.md](game/README.md) | Tile maps, scrolling, frameskip, high scores, scoring |
| `math` | [math/README.md](math/README.md) | 6502 arithmetic: multiply, divide, trig, fixed-point, float, log, exp |
| `algorithms` | [algorithms/README.md](algorithms/README.md) | Sort, PRNG, number conversion, compression, lines, 3D |
| `optimization` | [optimization/README.md](optimization/README.md) | Cycle reduction, loop unrolling, speedcode, sizecoding, KERNAL avoidance |
| `asm` | [asm/README.md](asm/README.md) | Kick Assembler, and reading source for ACME, 64tass and ca65 |
| `toolchains` | [toolchains/README.md](toolchains/README.md) | Build with Kick Assembler, run and debug in VICE |
| `tasks` | [tasks/README.md](tasks/README.md) | Practical recipes: print, keyboard, load/save, sprites, custom charset |
| `examples` | [examples/README.md](examples/README.md) | The long programs as `.asm` files, one folder per domain |
| `tools` | [tools/README.md](tools/README.md) | Crunchers, graphics editors, music editors, emulators, transfer tools |
| `sources` | [sources/README.md](sources/README.md) | Corpus map and upstream fallback provenance policy |

## Sources

Content is derived from:

- **[mist64/c64ref](https://github.com/mist64/c64ref)** (Michael Steil, BSD 2-Clause) — CPU, memory, I/O, KERNAL, ROM, charset, colors
- **[codebase64.net](https://codebase64.net/)** (CC BY-NC-SA 4.0) — effects, game programming, math, algorithms, optimization, SID, music, tools
- **[c64-wiki.com](https://www.c64-wiki.com/)** (GFDL) — graphics modes, display-mode technique specs
- **C64 Programmer's Reference Guide** (Commodore, 1982) — BASIC V2 language semantics
- **Original Commodore/peripheral manuals** — VIC-II geometry, 1351 mouse, Passport MIDI, and 1541 architecture
- **HVSC SID File Format Description** — PSID/RSID container structure and constraints
- Assembler manuals (Kick Assembler, ACME, 64tass, ca65) — `asm/` pages

See [ATTRIBUTION.md](ATTRIBUTION.md) for full attribution details.

## License

CC BY-NC-SA 4.0 — see [ATTRIBUTION.md](ATTRIBUTION.md).
