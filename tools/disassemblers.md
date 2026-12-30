---
type: reference
domain: tools
granularity: disassemblers
summary: "Tools for disassembling and analysing a C64 binary."
keywords: [disassemblers, IDA Pro, Regenerator, binary analysis]
---

## facts
- IDA Pro is the industry-standard commercial disassembler; supports 6502 via processor modules.
- Regenerator is a free C64-specific disassembler that produces re-assemblable 6502 source.

## lookup
| tool | type | notes |
|---|---|---|
| [IDA Pro](https://hex-rays.com/ida-pro/) | Commercial | Industry standard; 6502 module available; powerful cross-reference and analysis. |
| [Regenerator 2000](https://github.com/ricardoquesada/regenerator2000) | Free, Apache-2.0 | Interactive 6502 disassembler in a terminal; follows the design of Regenerator; active in December 2026. [Website](https://retro.moe/regenerator2000/) |
| [JC64dis](https://github.com/ice00/jc64) | Free, GPL-2.0 | Java disassembler from the JC64 project. |
| [Regenerator](https://csdb.dk/release/?id=247992) | Free | C64-specific; outputs labeled, re-assemblable source; CSDB release 247992. |

## links

- illegal opcodes: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md)
- CPU instruction set: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)

## sources

- IDA Pro: https://hex-rays.com/ida-pro/
- Regenerator: https://csdb.dk/release/?id=247992
- Regenerator 2000: https://github.com/ricardoquesada/regenerator2000
- JC64dis: https://github.com/ice00/jc64
- codebase64.net tools page: https://codebase64.net/doku.php?id=tools:start (CC BY-NC-SA 4.0)
