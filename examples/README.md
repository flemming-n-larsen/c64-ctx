---
type: index
domain: examples
source: cross-domain
---

# Example programs
Complete programs you can build and run, sorted in folders by subject: effects, sprites, games, math and more. Every program has been run in VICE, and the page that belongs to it explains how it works.

Pick a subject, read its page first, and then open the program.

## files
A program has the same path as the page that explains it:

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

## related
| domain | read | why |
|---|---|---|
| Assemblers | [../asm/README.md](../asm/README.md) | Syntax of the programs. |
| Toolchains | [../toolchains/README.md](../toolchains/README.md) | Build, run and debug. |
| Tasks | [../tasks/README.md](../tasks/README.md) | Short recipes. |

## rules
- How to write and test an example file: [../STYLE.md](../STYLE.md) `## example-files`.
