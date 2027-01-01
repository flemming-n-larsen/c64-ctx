---
type: reference
domain: tools
granularity: compilers
verified: links
summary: "C and other high-level compilers that produce C64 programs."
keywords: [C compiler, cc65, oscar64, llvm-mos, Prog8, Millfork]
---

# C and other high-level languages
Compilers that turn C or another high-level language into a C64 program. The table says which language each one takes, its license and the last change seen.

## facts
- These compilers are useful for tools, menus and prototypes. Raster-exact code is still written in assembler, because a compiler does not promise cycle counts.

## lookup
| tool | language | license | last change seen |
|---|---|---|---|
| [oscar64](https://github.com/drmortalwombat/oscar64) | C99 and much of C++ | GPL-3.0 | December 2026 |
| [cc65](https://github.com/cc65/cc65) | C; includes the ca65 assembler. [Manuals](https://cc65.github.io/) | Zlib | December 2026 |
| [llvm-mos](https://github.com/llvm-mos/llvm-mos-sdk) | Uses the LLVM compiler family. [Website](https://www.llvm-mos.org) | see project | December 2026 |
| [Prog8](https://github.com/irmen/prog8) | Its own language, for the C64 and Commander X16. [Manual](https://prog8.readthedocs.io/) | see project | December 2026 |
| [Millfork](https://github.com/KarolS/millfork) | Its own mid-level language, 6502 and Z80. [Website](https://karols.github.io/millfork/) | GPL-3.0 | August 2023 |

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01. The programs have not been run.

## links

- assemblers: [../asm/README.md](../asm/README.md)
- ca65: [../asm/rosetta.md](../asm/rosetta.md)
- BASIC: [../basic/README.md](../basic/README.md)

## sources

- project page: https://github.com/drmortalwombat/oscar64
- project page: https://github.com/cc65/cc65
- project page: https://github.com/llvm-mos/llvm-mos-sdk
- project page: https://github.com/irmen/prog8
- project page: https://github.com/KarolS/millfork
- project page: https://cc65.github.io/
- project page: https://prog8.readthedocs.io/
