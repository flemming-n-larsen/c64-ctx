---
type: index
domain: optimization
source: codebase64.net
---

# Faster and smaller code
A PAL frame has 19,656 cycles, and a large effect needs most of them. These pages compare the plain way with the fast way and give measured cycles for both, so you can see what each trick is worth.

## pages
### Speed
| topic | page | what you get |
|---|---|---|
| Fill or copy fast, unroll a loop, keep a loop inside a page | [speed.md](speed.md) | Eleven methods measured, 37,547 to 4,014 cycles |
| Save a few cycles in a small piece of code | [advanced.md](advanced.md) | Each trick next to the plain way |
| Let code change itself (self-modifying code) | [self-modifying-code.md](self-modifying-code.md) | Number, address, opcode, jump, register |
| Let a program write fast code | [speedcode.md](speedcode.md) | 91 bytes write 6,001 |
| Creative use of undocumented opcodes, flags and the stack pointer | [secret-opcodes.md](secret-opcodes.md) | Bytes and cycles against the plain way |

### Size
| topic | page | what you get |
|---|---|---|
| Make a program small | [sizecoding.md](sizecoding.md) | ROM routines and what they change |

### Cycles from the video chip
| topic | page | what you get |
|---|---|---|
| Get the cycles of the bad lines back | [effects/no-bad-lines.md](../effects/no-bad-lines.md) | 1,075 cycles per PAL frame |
| Choose sprites that cost less | [sprites/cost.md](../sprites/cost.md) | Neighboring numbers |

### Background
| topic | page | what you get |
|---|---|---|
| The instruction set | [cpu/6502](../cpu/6502/README.md) | Cycles for every instruction |
| Effects | [effects](../effects/README.md) | Where the speed is used |
| Common tasks | [tasks](../tasks/README.md) | Fill and copy memory |
