---
type: index
domain: memory
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| Unknown address, free memory, mirrors, start values | [map.md](map.md) | Start here. |
| Symbol lookup and aliases | [symbols.md](symbols.md) | Use for zero-page, vectors, and OS workspace names. |
| Zero-page workspace | [zero-page.md](zero-page.md) | Use before relying on BASIC/KERNAL zero-page storage. |
| What each value of `$01` shows at `$A000`, `$D000`, `$E000` | [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | Tested table and routines. |
| The two RAM bytes below the port at `$00` and `$01` | [hidden-ram.md](hidden-ram.md) | Tested routines to write and read them. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Concepts | [../concepts/good-to-know.md](../concepts/good-to-know.md) | Short tips with links. |
| I/O | [../io/INDEX.md](../io/INDEX.md) | Hardware registers in memory space. |
| BASIC | [../basic/INDEX.md](../basic/INDEX.md) | Interpreter workspace and vectors. |
