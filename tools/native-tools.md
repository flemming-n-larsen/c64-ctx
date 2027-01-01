---
type: reference
domain: tools
granularity: native-tools
verified: links
summary: "Assemblers, packers and linkers that run on the C64 itself, and how to move their source to a PC."
keywords: [native tools, Turbo Assembler, Turbo Macro Pro, TMPx, on-machine development]
---

# Assemblers and packers on the C64 itself
Programs for writing, packing and linking code on the C64 itself, and how to get old source code from there to a PC.

## facts
- Much old source code is in Turbo Assembler format. It is a binary format, not text.
- To use it on a PC, turn it into text with TMPview, and assemble that text with TMPx. Both are by Style, the makers of Turbo Macro Pro.

## lookup — assemblers
| tool | runs on | notes |
|---|---|---|
| [Turbo Assembler](https://turbo.style64.org/) | C64 | The common assembler of the scene for many years. More than 100 changed versions exist; Style collects them. |
| [Turbo Macro Pro](https://turbo.style64.org/) | C64 | Style's version with macros, September 2006; also for REU. Bug fix by PriorArt, 2019: CSDb [182920](https://csdb.dk/release/?id=182920). |
| Ass Blaster V3.2 | C64 | Mr. Lee / Cascade. CSDb [99889](https://csdb.dk/release/?id=99889). |
| [TMPx](https://turbo.style64.org/) v1.1.0 | Windows, macOS, Linux | Same language as Turbo Macro Pro, and more. August 2015. |
| [TMPview](https://turbo.style64.org/) v1.3.1 | Windows, macOS, Linux | Turns Turbo Assembler source files into text for TMPx. August 2015. |

## lookup — packers and linkers on the C64
More packers, also newer ones, are in [crunchers.md](crunchers.md).

| tool | by | CSDb |
|---|---|---|
| Sledgehammer V2.1+, packer and linker | Trap / Bonzai; improved by Atis / Cross | [27574](https://csdb.dk/release/?id=27574) |
| Lightimizer Packer V6.0 | Zagon / Light | [20847](https://csdb.dk/release/?id=20847) |
| Visiomizer Packer V6.3 | Zagon / Vision | [47784](https://csdb.dk/release/?id=47784) |
| Zipper V5.0 | Zagon / Vision | [97926](https://csdb.dk/release/?id=97926) |
| BYG Compactor V1.0 | Naf / Babygang | [10712](https://csdb.dk/release/?id=10712) |

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run.

## links
- assembler syntax on PC: [../asm/README.md](../asm/README.md)

## sources
- project page: https://turbo.style64.org/
- [TMPview](https://style64.org/release/tmpview-v1.3-style), what it reads and writes
- release data: https://csdb.dk/
