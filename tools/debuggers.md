---
type: reference
domain: tools
granularity: debuggers
verified: links
summary: "Debuggers for C64 code: VICE monitor, Retro Debugger, IceBro Lite, C64 Studio."
keywords: [debugger, breakpoint, memory view, VICE monitor, Retro Debugger]
---

# Debuggers
Programs for finding errors in C64 code while it runs. The table says where each one runs and what you can use it for.

## facts
- For cycle and raster measurements this repository uses the VICE monitor; see [../toolchains/vice.md](../toolchains/vice.md).

## lookup
| tool | runs on | use |
|---|---|---|
| [VICE](https://vice-emu.sourceforge.io/) monitor | Everywhere VICE runs | Breakpoints, traces with raster line and cycle, register and memory dumps; can be scripted |
| [Retro Debugger](https://github.com/slajerek/RetroDebugger) V1.0.2 | Multi-platform | Live view of code and memory; contains the VICE engine. Beta. CSDb [266927](https://csdb.dk/release/?id=266927). |
| [IceBro Lite](https://github.com/Sakrac/IceBroLite) | PC | External debugger for VICE 3.5 and later |
| [C64 Studio](https://github.com/GeorgRottensteiner/C64Studio) | Windows | IDE that steps through source together with VICE; ACME syntax. [Author's site](https://www.georg-rottensteiner.de/en/index.html), [downloads](https://endurion.itch.io/c64studio) |

## constraints
- Retro Debugger needs C64 ROM files, which you supply yourself.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run.

## links

- VICE: [../toolchains/vice.md](../toolchains/vice.md)
- disassemblers: [disassemblers.md](disassemblers.md)
- emulators: [emulators.md](emulators.md)

## sources

- project page: https://github.com/slajerek/RetroDebugger
- project page: https://github.com/Sakrac/IceBroLite
- project page: https://github.com/GeorgRottensteiner/C64Studio
- project page: https://www.georg-rottensteiner.de/en/index.html
- project page: https://endurion.itch.io/c64studio
- release data: https://csdb.dk/
