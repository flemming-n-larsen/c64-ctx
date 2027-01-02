---
type: index
domain: sources
source: c64ref
---

# Sources
Where the facts in this repository come from, and how far each source can be trusted. Look here when you want to check a fact, or when two sources disagree. Websites and communities worth visiting are in [scene sites](scene-sites.md).

## corpus-map
| local domain | local route | upstream fallback | extraction intent |
|---|---|---|---|
| `cpu/6502` | [../cpu/6502/README.md](../cpu/6502/README.md) | [mist64/c64ref CPU category](https://github.com/mist64/c64ref/tree/master/src/6502) | Extract registers, flags, addressing modes, documented operations, and illegal-opcode caveats. |
| `memory` | [../memory/README.md](../memory/README.md) | [mist64/c64ref memory category](https://github.com/mist64/c64ref/tree/master/src/c64mem) | Extract map ranges, aliases, ROM/RAM regions, zero-page symbols, and cross-links. |
| `concepts` | [../concepts/README.md](../concepts/README.md) | Cross-domain local derivation plus the matching hardware/source routes in this table | Centralize banking, screen geometry, character-set, interrupt, cartridge, and optimization constraints without duplicating source tables. |
| `io` | [../io/README.md](../io/README.md) | [mist64/c64ref I/O category](https://github.com/mist64/c64ref/tree/master/src/c64io) + [codebase64.net cia:io_programming](https://codebase64.net/doku.php?id=cia:io_programming) — CC BY-NC-SA 4.0 | Extract processor port, VIC-II, SID, CIA, color RAM, and banking-relevant register facts; add route-first coverage for practical I/O topic clusters such as disk/tape, keyboard/text, controllers, MIDI, and transfer protocols. |
| `irq` | [../irq/README.md](../irq/README.md) | [mist64/c64ref memory category](https://github.com/mist64/c64ref/tree/master/src/c64mem) + [mist64/c64ref I/O category](https://github.com/mist64/c64ref/tree/master/src/c64io) + [codebase64.net base:interrupts](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0 | Centralize interrupt-generic vectors, device sources, raster setup, stable timing, and advanced IRQ-driven flow. |
| `vic` | [../vic/README.md](../vic/README.md) | [mist64/c64ref I/O category](https://github.com/mist64/c64ref/tree/master/src/c64io) | Curated VIC-II hub over local `io`, `concepts`, `graphics`, `tasks`, `colors`, and `display-modes` pages; preserves register provenance through the cited local routes. |
| `display-modes` | [../display-modes/README.md](../display-modes/README.md) | [c64-wiki.com Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL + [codebase64.net](https://codebase64.net/) — CC BY-NC-SA 4.0 + [kodiak64.co.uk ECM Games](https://kodiak64.co.uk/microblog/ECM_Games) | Distill display-mode technique pages and selected deep dives such as ECM; keep raw register facts anchored in cited local `graphics/`, `vic/`, and `io/` pages, while upstream articles supply technique history or modern usage context. |
| `graphics` | [../graphics/README.md](../graphics/README.md) | [c64-wiki.com Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL | Summarize the official ECM/BMM/MCM combinations, memory layout, and color sources while routing register bits through local VIC-II pages. |
| `sprites` | [../sprites/README.md](../sprites/README.md) | [mist64/c64ref I/O category](https://github.com/mist64/c64ref/tree/master/src/c64io) + codebase64.net VIC wiki routes | Curated sprite hub over local `io`, `tasks`, `concepts`, `effects`, `display-modes`, and `examples` pages; keeps raw register facts and Codebase64-derived technique routes visible through cited local pages. |
| `sid` | [../sid/README.md](../sid/README.md) | [mist64/c64ref I/O category](https://github.com/mist64/c64ref/tree/master/src/c64io) + [codebase64.net SID programming](https://codebase64.net/doku.php?id=base:sid_programming) — CC BY-NC-SA 4.0 | Cover SID registers, tuning, waveforms, filters, samples, chip differences, and detection. |
| `music` | [../music/README.md](../music/README.md) | [codebase64.net](https://codebase64.net/) — CC BY-NC-SA 4.0 + [HVSC SID file specification](https://www.hvsc.c64.org/download/C64Music/DOCUMENTS/SID_file_format.txt) | Cover player integration, timing, banking, effects, tracker notes, and PSID/RSID containers. |
| `kernal` | [../kernal/README.md](../kernal/README.md) | [mist64/c64ref KERNAL category](https://github.com/mist64/c64ref/tree/master/src/kernal) | Extract KERNAL jump table entries, categories, calling conventions, error returns, and clobbers. |
| `drive` | [../drive/README.md](../drive/README.md) | Own programs, measured; background from [c64-wiki.com](https://www.c64-wiki.com/wiki/Comparison_of_IRQ_loaders) — GFDL + [Cadaver](https://cadaver.github.io/rants/irqload.html) | Own code in the drive, fast transfer, a loader that runs beside the demo, and a fast `LOAD`. |
| `basic` (token bytes, ROM routes, vectors) | [../basic/README.md](../basic/README.md) | [mist64/c64ref ROM category](https://github.com/mist64/c64ref/tree/master/src/c64disasm) | Route BASIC tokens, vectors, interpreter workspace, and ROM routine locations. |
| `basic` (language semantics) | [../basic/README.md](../basic/README.md) | C64 Programmer's Reference Guide (Commodore Business Machines, 1982) | AI-summarized keyword syntax, function semantics, error conditions, variable rules, and BASIC I/O behavior. |
| `charset` | [../charset/README.md](../charset/README.md) | [mist64/c64ref character category](https://github.com/mist64/c64ref/tree/master/src/charset) | Extract keyboard matrix, PETSCII/control-code facts, screen-code distinctions, and character-set variants. |
| `colors` | [../colors/README.md](../colors/README.md) | [mist64/c64ref colors category](https://github.com/mist64/c64ref/tree/master/src/colors) | Extract compact color number and palette tables. |
| `tasks` | [../tasks/README.md](../tasks/README.md) | [mist64/c64ref repository](https://github.com/mist64/c64ref) | Link practical recipes to cited memory, I/O, KERNAL, CPU, charset, and color pages. |
| `asm` | [../asm/README.md](../asm/README.md) | Assembler-specific upstream docs — no mist64/c64ref route | Cite ACME, KickAssembler, ca65/cc65, and 64tass documentation directly; see [../ATTRIBUTION.md](../ATTRIBUTION.md). |
| `toolchains` | [../toolchains/README.md](../toolchains/README.md) | Tool-specific upstream docs — no mist64/c64ref route | Cite the manuals of VICE and Kick Assembler directly; see [../ATTRIBUTION.md](../ATTRIBUTION.md). |
| `examples` | [../examples/README.md](../examples/README.md) | Cross-domain derived pages — no direct upstream route | Each example cites local `basic/`, `asm/`, `tasks/`, `io/`, `memory/`, `charset/`, `colors/`, and `toolchains/` pages rather than upstream directly. |
| `effects` | [../effects/README.md](../effects/README.md) | [codebase64.net](https://codebase64.net/) — CC BY-NC-SA 4.0 | Distill technique-level demo/game effect recipes; each page cites the specific codebase64.net article URL and author (where named) in its `## sources` section. |
| `game` | [../game/README.md](../game/README.md) | [codebase64.net base:game_programming](https://codebase64.net/doku.php?id=base:game_programming) — CC BY-NC-SA 4.0 | Distill game-programming technique recipes (tilemaps, scrolling, frameskip, hiscore, scoring); each page cites the specific codebase64.net article URL. |
| `math` | [../math/README.md](../math/README.md) | [codebase64.net base:6502_6510_maths](https://codebase64.net/doku.php?id=base:6502_6510_maths) — CC BY-NC-SA 4.0 | Arithmetic operation recipes grouped by type (compare, add/sub, multiply, divide, sqrt, trig, fixed-point, float, log, exp); each page cites the specific sub-page URL. |
| `algorithms` | [../algorithms/README.md](../algorithms/README.md) | [codebase64.net base:6502_6510_maths](https://codebase64.net/doku.php?id=base:6502_6510_maths) — CC BY-NC-SA 4.0 | General-purpose algorithm recipes (sort, RNG, number conversion, compression, 3D math); each page cites specific codebase64.net sub-page URLs. |
| `optimization` | [../optimization/README.md](../optimization/README.md) | [codebase64.net base:6502_6510_coding](https://codebase64.net/doku.php?id=base:6502_6510_coding) — CC BY-NC-SA 4.0 | Speed and size optimization recipes (cycle reduction, loop unrolling, speedcode, sizecoding, advanced tricks); each page cites the specific sub-page URL. |
| `tools` | [../tools/README.md](../tools/README.md) | [codebase64.net tools](https://codebase64.net/doku.php?id=tools:start) — CC BY-NC-SA 4.0 + individual author/project sites | Route development tools by category and prefer maintained project locations when historical links have moved. |

## primary-manuals
| subject | source | local use |
|---|---|---|
| VIC-II display and sprite geometry | [Commodore 64 Programmer's Reference Guide — Programming Graphics](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf) | [../concepts/screen-geometry.md](../concepts/screen-geometry.md) |
| Commodore 1351 mouse protocol | [Commodore 1351 Mouse User's Manual](https://www.vincenzoscarpa.it/biblioteca/manuali/eng/c64/Commodore64-1351-Mouse-Users-Guide.pdf) | [../io/mouse-1351.md](../io/mouse-1351.md) |
| Passport/Syntech MIDI interface | [Passport MIDI Interface User's Manual](https://mirrors.apple2.org.za/ftp.apple.asimov.net/documentation/hardware/misc/passport_midi.pdf) | [../io/midi.md](../io/midi.md) |
| PSID/RSID container | [HVSC `SID_file_format.txt`](https://www.hvsc.c64.org/download/C64Music/DOCUMENTS/SID_file_format.txt) | [../music/sid-file-format.md](../music/sid-file-format.md) |

## source-trust
Every site cited in a page's `## sources` MUST have a row here; `scripts/audit.ps1` rejects unlisted sites. The level says how far a claim from that source can be used before it is tested.

| level | meaning |
|---|---|
| `primary` | Original manual, specification, ROM data, or the makers' own documentation. MAY support `verified: source`. |
| `check` | Wiki, article, or reverse-engineering work. Every fact MUST be tested or compared with a primary source before a page relies on it. |
| `unreliable` | At least one error in the source itself is listed in `## known-source-errors`. Use only as a lead; never as the sole support for a statement. |

| site | level | why |
|---|---|---|
| `github.com/mist64/c64ref` | `primary` | ROM image, source-code symbols and transcribed manuals. `src/c64io` is marked work in progress upstream: treat that part as `check`. |
| `www.commodore.ca` | `primary` | Scans of Commodore manuals. Other pages on the site are `check`. |
| `www.vincenzoscarpa.it` | `primary` | Scan of the Commodore 1351 manual only. |
| `mirrors.apple2.org.za` | `primary` | Scan of the Passport MIDI manual only. |
| `www.hvsc.c64.org` | `primary` | Owner of the PSID/RSID format specification. |
| `vice-emu.sourceforge.io` | `primary` | VICE manual: authority on VICE, not on C64 hardware. |
| `cc65.github.io` | `primary` | ca65/ld65 manual: authority on those tools only. |
| `theweb.dk` | `primary` | Kick Assembler manual: authority on that tool only. |
| `github.com/meonwax/acme` | `primary` | Copy of the ACME source with its manual: authority on that tool only. |
| `github.com/andrzejsliwa/64tass` | `primary` | Copy of the 64tass source with its manual: authority on that tool only. |
| `github.com/theyamo/CheeseCutter` | `primary` | The tool's own project: authority on that tool only. |
| `bitbucket.org` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/cobbpg/nuflix-studio` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/Hammarberg/pixcen` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/Esshahn/spritemate` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/ricardoquesada/vchar64` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/ricardoquesada/regenerator2000` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/wbochar/petmate9` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/nurpax/petmate` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/staD020/png2prg` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/fieserWolF/convertron3000` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/spartaomg/SPOT` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/spartaomg/Sparkle2` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/micheldebree/retropixels` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/anarkiwi/sid-wizard` | `primary` | Copy of Hermit's source code and manual for SID-Wizard: authority on that tool only. |
| `github.com/anarkiwi/pysidwizard` | `check` | Independent description of the same song format. |
| `github.com/Chordian/sidfactory2` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/tildearrow/furnace` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/cadaver/siddump` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/tonysavon/TSCrunch` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/bboxy/bitfire` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/Zirias/c64_tool_mkd64` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/slajerek/RetroDebugger` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/Sakrac/IceBroLite` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/GeorgRottensteiner/C64Studio` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/drmortalwombat/oscar64` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/cc65/cc65` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/llvm-mos/llvm-mos-sdk` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/irmen/prog8` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/KarolS/millfork` | `primary` | The tool's own project: authority on that tool only. |
| `docs.hex-rays.com` | `primary` | IDA's own manual: authority on that tool only. |
| `github.com/rkrajnc/sd2iec` | `primary` | The firmware's own project: authority on that device only. |
| `github.com/ice00/jc64` | `primary` | The tool's own project: authority on that tool only. |
| `multipaint.kameli.net` | `primary` | The tool's own page: authority on that tool only. |
| `blog.chordian.net` | `primary` | SID Factory II's own page: authority on that tool only. |
| `github.com/Chordian/sidfactory2` | `primary` | Source code of SID Factory II: authority on its file format only. |
| `defmon.vandervecken.com` | `primary` | The tool's own page: authority on that tool only. |
| `prog8.readthedocs.io` | `primary` | The tool's own page: authority on that tool only. |
| `www.georg-rottensteiner.de` | `primary` | The tool's own page: authority on that tool only. |
| `endurion.itch.io` | `primary` | The tool's own page: authority on that tool only. |
| `www.spritemate.com` | `primary` | The tool's own page: authority on that tool only. |
| `sourceforge.net` | `primary` | The tool's own page: authority on that tool only. |
| `martin-piper.itch.io` | `primary` | The tool's own page: authority on that tool only. |
| `github.com/luigidifraia/ByteBoozer2` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/einar-saukas/ZX0` | `primary` | The tool's own project: authority on that tool only. |
| `github.com/emmanuel-marty/lzsa` | `primary` | The tool's own project: authority on that tool only. |
| `www.scale2x.it` | `primary` | The page of the algorithm's author: authority on Scale2x only. |
| `recoil.sourceforge.net` | `check` | Format list of a picture viewer that reads the files. Its source shows the file layouts. |
| `www.linusakesson.net` | `check` | Tools and articles by one author. |
| `skoe.de` | `primary` | The maker of EasyFlash: authority on that cartridge. |
| `sta.c64.org` | `check` | Memory maps and tables for the C64 and its drive. |
| `github.com/VICE-Team/svn-mirror` | `check` | Source of VICE: what the emulator does, often with notes from real machines. |
| `mads.atari8.info` | `primary` | The tool's own manual: authority on that tool only. |
| `midi.teragonaudio.com` | `check` | Jeff Glatt's explanation of the MIDI specification. |
| `ist.uwaterloo.ca` | `check` | Peter Schepers' collection of texts about drives and file formats. |
| `www.zimmers.net` | `check` | Old archive of Commodore documents and programs, by many authors. |
| `livet.se` | `primary` | Mahoney's own papers about his demos, with measurements of real SID chips. |
| `forum.midibox.org` | `check` | Forum. Used for its copy of an article from a disk magazine. |
| `deepsid.chordian.net` | `check` | Online SID player. |
| `codebase64.net` | `unreliable` | Wiki with many authors and no common review. Most used source in this repository. |
| `www.nesdev.org` | `check` | Wiki for another machine with the same instruction set. |
| `tass64.sourceforge.net` | `primary` | The tool's own manual: authority on that tool only. |
| `codebase.c64.org` | `check` | Older address of the same wiki. |
| `commons.wikimedia.org` | `check` | Drawings by volunteers. Used for the shape of the C= sign. |
| `www.c64-wiki.com` | `check` | Wiki. Often the only description of a rare display mode. |
| `pc.sux.org` | `check` | Copy of Christian Bauer's VIC-II article: measurements by its author, not a Commodore document. |
| `www.pepto.de` | `check` | One author's color model and measurements. |
| `github.com/GideonZ/1541ultimate` | `primary` | Source code of the Ultimate firmware, for what that machine does. |
| `1541u-documentation.readthedocs.io` | `primary` | Documentation of the Ultimate products. |
| `www.colodore.com` | `check` | The same author's palette tool. |
| `nacu.ca` | `check` | Article. |
| `kodiak64.co.uk` | `check` | Article. |
| `www.aaronbell.com` | `check` | Article. |
| `cadaver.github.io` | `check` | Articles and tools by one author. |
| `ilesj.wordpress.com` | `check` | Articles by one author on VIC-II colors. |
| `www.pouet.net` | `check` | Release database and comments: good for who, when and names, not for technical facts. |
| `files.scene.org` | `check` | Archive of the released programs themselves: run and measure them. |
| `www.youtube.com` | `check` | Captures and comments: a lead only. |
| `csdb.dk` | `check` | Release database: good for who and when, not for technical facts. |
| `a1bert.kapsi.fi` | `check` | Tool page and articles by one author. |
| `hex-rays.com` | `check` | Tool page. |
| `www.hoxs64.net` | `check` | Emulator page. |
| `www.ccs64.com` | `check` | Emulator page. |
| `subchristsoftware.itch.io` | `check` | Tool page. |
| `hammarberg.github.io` | `check` | Tool page. |
| `www.sidmusic.org` | `check` | Tool page. |
| `style64.org` | `check` | Tool page. |
| `nurpax.github.io` | `check` | Tool page. |
| `manpages.debian.org` | `check` | Manuals of the tools in Debian. |
| `commodore-news.com` | `check` | News: good for which tools exist, not for technical facts. |
| `turbo.style64.org` | `check` | Tool page. |
| `www.oxyron.de` | `check` | Tool page. |
| `www.ffd2.com` | `check` | Copies of the magazine C= Hacking: technique articles with source code. |
| `svn.code.sf.net` | `primary` | VICE source code and its test programs: authority on VICE. Test notes describe real machines. |
| `demozoo.org` | `check` | Release database: good for who, when and names, not for technical facts. |
| `www.lemon64.com` | `check` | Forum: a lead only. |
| `www.forum64.de` | `check` | Forum: a lead only. |

- Levels are set by what kind of source it is. A site moves to `unreliable` only on evidence, never on reputation or memory.
- Before a site is blamed, the original text MUST be read. An error on a local page may come from the summary made here.

## known-source-errors
| source | wrong claim | evidence |
|---|---|---|
| c64ref, `c64mem/c64mem_mapc64.txt` (Mapping the C64) | a `1` in bit 5 of `$0001` turns the tape motor on; `$0000` is `$EF` after power on | The KERNAL turns the motor off with `ORA #$20` at `$FCCC`. Measured in [../io/processor-port.md](../io/processor-port.md): `$00` is `$2F`, and `$01` has bit 5 set while nothing is loaded. |
| c64ref, `c64io/c64io_mapc64.txt` (Mapping the C64) | `$DC0E` bit 5 and `$DC0F` bit 7 are described the wrong way round | Measured in [../io/cia1.md](../io/cia1.md): bit 7 of `$DC0F` = `1` sets the alarm. `$DC0E` bit 5 = `1` counts the CNT line: `c64io_prg.txt` in the same folder. |
| codebase64.net, [Playing music on PAL and NTSC](https://codebase64.net/doku.php?id=base:playing_music_on_pal_and_ntsc) | timer `$4550` for an NTSC tune on PAL | The ratio is used the wrong way round. Measured in [../music/pal-ntsc-playback.md](../music/pal-ntsc-playback.md): `$4054`. |

## source-authority
| source type | authority | rules |
|---|---|---|
| Local Markdown pages with `verified` | primary for this repository | Agents MUST cite these pages for facts already represented in this repo. |
| Other local Markdown pages | unverified | Agents MAY cite them, and MUST say they are unverified. |
| Upstream GitHub category links | fallback provenance | Agents SHOULD use these when local pages intentionally summarize, defer, or expose ambiguity. |
| Upstream generation scripts | structural | Agents MAY use these to understand categories, source order, and generated cross-link behavior. |
| Generated HTML output | fallback only | Agents MUST NOT use generated HTML when local Markdown or upstream source material provides the same facts. |

## category-registry
| upstream category | long title | local target | notes |
|---|---|---|---|
| `6502` | `6502 Family CPU Reference` | `cpu/6502` | CPU-family data is not exclusively C64-specific. |
| `kernal` | `C64 KERNAL API` | `kernal` | API calls are organized by jump address and category. |
| `c64disasm` | `C64 BASIC & KERNAL ROM Disassembly` | `basic`, `kernal` | Large source files SHOULD be summarized as route tables. |
| `c64mem` | `C64 Memory Map` | `memory`, `concepts`, `irq` | Multiple source editions MAY differ; keep provenance visible. |
| `c64io` | `C64 I/O Map` | `io`, `irq` | Marked WIP in upstream generator; facts SHOULD be cross-checked. |
| `charset` | `Character Set · PETSCII · Keyboard` | `charset` | Includes keyboard and character-code data. |
| `colors` | `C64 Colors` | `colors` | Color data overlaps with the character-set palette category. |

## local-rules
- Every derived factual page MUST list local Markdown pages or this provenance page in `## sources`.
- Facts already represented locally MUST cite the supporting local Markdown pages.
- Pages derived directly from an upstream article MUST cite its specific upstream URL.
- General upstream fallback references MUST use the category or repository links from this page, not local absolute paths.
- Internal navigation MUST use relative Markdown links to local compact files.
- Agents SHOULD report unresolved source differences instead of suppressing them.

## links
- demoscene and game-making sites, forums, video and radio: [scene-sites.md](scene-sites.md)
- root: [../QUICK-ROUTE.md](../QUICK-ROUTE.md)
- agent contract: [../AGENTS.md](../AGENTS.md)
- style rules: [../STYLE.md](../STYLE.md)
