# TOPICS: candidates we do not cover yet

Not corpus content and not facts: a list to choose from. Agents MUST NOT answer from this file. When a topic gets its tested page, delete its row. Add a row when work on something else turns up a topic without a page.

Scope: the original C64 with a disk drive. Out of scope: special features of the Commodore 64 Ultimate (it is only used for testing), and C compilers.

## Disk drive
| topic | what a tested page would show | where to start |
|---|---|---|
| Known loaders measured | Spindle, Krill, Sparkle and Bitfire with the same data: seconds, and how much time is left for the effect | [tools/irq-loaders.md](tools/irq-loaders.md) has what each one needs |

## Screen tricks
| topic | what a tested page would show | where to start |
|---|---|---|
| A whole program that survives the VSP crash | code, music and graphics arranged so that the bytes at `7` and `F` are safe, run with VICE's model of the crash and on real machines | [effects/dma-delay.md](effects/dma-delay.md) |
