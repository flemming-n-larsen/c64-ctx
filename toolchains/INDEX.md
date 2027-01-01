---
type: index
domain: toolchains
source: tool-docs
---

## routes
| need | read | notes |
|---|---|---|
| Build, run and find errors | [vice.md](vice.md) | Kick Assembler and VICE: options, monitor, stopwatch. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Assembler | [../asm/INDEX.md](../asm/INDEX.md) | Kick Assembler, and how to read source for others. |
| BASIC | [../basic/INDEX.md](../basic/INDEX.md) | BASIC SYS stub and loader patterns invoked by `.prg` files. |
| Tasks | [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md) | Choosing program shape before building. |
| Memory | [../memory/map.md](../memory/map.md) | Load addresses and safe code/data zones. |

## rules
- Toolchain pages MUST stay editor-neutral; correctness MUST NOT depend on editor-specific project files.
- Tool-version assumptions MUST appear in each page's `## facts` section.
- Exact tool behavior beyond the source corpus MUST route to upstream docs via [../sources/INDEX.md](../sources/INDEX.md) and [../ATTRIBUTION.md](../ATTRIBUTION.md).
