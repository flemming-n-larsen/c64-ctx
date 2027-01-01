---
type: index
domain: examples
source: cross-domain
---

## routes
| need | read | notes |
|---|---|---|
| Sprite reference + runnable sprite example | [../sprites/INDEX.md](../sprites/INDEX.md) | Curated sprite hub plus the linked KickAssembler example. |
| BASIC program changing border + background colors | [basic-border-background.md](basic-border-background.md) | Cites [../basic/graphics-sound.md](../basic/graphics-sound.md), [../colors/INDEX.md](../colors/INDEX.md), [../io/vic-ii.md](../io/vic-ii.md). |
| BASIC program reading a keypress | [basic-read-key.md](basic-read-key.md) | Cites [../basic/io.md](../basic/io.md), [../tasks/read-keyboard.md](../tasks/read-keyboard.md), [../charset/petscii.md](../charset/petscii.md). |
| BASIC `DATA`+`POKE`+`SYS` loader for ML | [basic-sys-loader.md](basic-sys-loader.md) | Cites [../basic/machine-code-bridge.md](../basic/machine-code-bridge.md), [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md), [../memory/map.md](../memory/map.md). |
| The smallest sprite program | [kickassembler-sprite.md](kickassembler-sprite.md) | Tested. More in [../sprites/display.md](../sprites/display.md). |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| BASIC | [../basic/INDEX.md](../basic/INDEX.md) | Language reference for BASIC examples. |
| Assemblers | [../asm/INDEX.md](../asm/INDEX.md) | Per-assembler syntax for ASM examples. |
| Toolchains | [../toolchains/INDEX.md](../toolchains/INDEX.md) | Source → `.prg` → VICE workflows. |
| sprites | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite-specific reference path tied to the KickAssembler example. |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Recipe pages underlying example listings. |
| I/O | [../io/INDEX.md](../io/INDEX.md) | Register facts cited by examples. |
| Memory | [../memory/map.md](../memory/map.md) | Load addresses and safe code/data zones. |
| Charset | [../charset/INDEX.md](../charset/INDEX.md) | PETSCII / screen code / keyboard facts. |
| Colors | [../colors/INDEX.md](../colors/INDEX.md) | Palette indices used by examples. |

## rules
- Each example MUST link back to the cited `basic/`, `asm/`, `tasks/`, `io/`, `memory/`, `charset/`, `colors/`, and `toolchains/` pages that ground its facts.
- Examples MUST NOT duplicate hardware register tables — cite the relevant `io/` page instead.
- Examples MUST be runnable as written, with build/run invocation included for non-BASIC listings.
- Examples MUST state the assembler version assumption for ASM listings via the cited `asm/` page.
