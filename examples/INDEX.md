---
type: index
domain: examples
source: cross-domain
---

## files
The long programs of this repository are `.asm` files here. Each has the same path as the page that explains it:

| page | program |
|---|---|
| [../math/trig.md](../math/trig.md) | [math/trig.asm](math/trig.asm) |
| [../effects/plasma.md](../effects/plasma.md) | [effects/plasma.asm](effects/plasma.asm) |

- The first line of a file names its page and says what the program does.
- The routines stand first. Everything after `// ---- test ----` is only the test.
- `//!` comments are measured claims for [../scripts/test-vice.ps1](../scripts/test-vice.ps1). The assembler sees them as comments.
- A page with more than one long program uses an ending, such as `cartridge-modes-16k.asm`.

Build and run one from the root of the repository; `scripts/lib` holds the test macros:

```
java -jar KickAss.jar examples/effects/plasma.asm -libdir scripts/lib
x64sc examples/effects/plasma.prg
```

Files that start with `//! cartridge:` are cartridges, not programs; see [../concepts/cartridge-modes.md](../concepts/cartridge-modes.md).

## routes
| need | read | notes |
|---|---|---|
| a program about a subject | its page, found in [../ROUTE.md](../ROUTE.md) | The page links to the file and holds the facts and limits. |
| The smallest sprite program | [kickassembler-sprite.md](kickassembler-sprite.md) | Tested. More in [../sprites/display.md](../sprites/display.md). |
| BASIC programs: keys, menu, machine code loader, game | [../basic/examples.md](../basic/examples.md) | Tested. |
| A small demo with two parts, music and scroller | [../effects/demo.md](../effects/demo.md) | How parts are put together. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Assemblers | [../asm/INDEX.md](../asm/INDEX.md) | Syntax of the programs. |
| Toolchains | [../toolchains/INDEX.md](../toolchains/INDEX.md) | Build, run and debug. |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Short recipes. |

## rules
- How to write and test an example file: [../STYLE.md](../STYLE.md) `## example-files`.
