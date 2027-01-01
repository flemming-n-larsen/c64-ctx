---
type: reference
domain: tools
granularity: emulators
verified: links
summary: "C64 emulators for PC, and which one to test raster code with."
keywords: [emulators, VICE, x64sc, HOXS64, CCS64]
---

# Emulators
Programs that act as a C64 on your PC, and which one to test raster code with.

## facts
- Use `x64sc` from VICE. Its makers call it the accurate C64 emulator, and everything measured in this repository was measured with it.
- `x64` was VICE's fast C64 emulator. Since version 3.4 it is not in the normal downloads.
- To start VICE, script it and measure with it, see [../toolchains/vice.md](../toolchains/vice.md).

## lookup
| emulator | runs on | notes |
|---|---|---|
| [VICE](https://vice-emu.sourceforge.io/) | Windows, macOS, Linux | `x64sc` for the C64, `xscpu64` with a SuperCPU, `x128`, `vsid` for SID tunes. Open source. |
| [Hoxs64](https://www.hoxs64.net/) v1.1.2.9 | Windows | David Horrocks, July 2026. A second opinion on timing. |
| [CCS64](http://www.ccs64.com/) | Windows | Per Håkan Sundell, since 1995. Shareware. |

## constraints
- An emulator is not a C64. The analog things differ most: colors, the filters of the SID, and chips that behave differently from machine to machine.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01. The programs have not been run. VICE 3.11 is used for all tests in this repository.

## links
- debuggers: [debuggers.md](debuggers.md)
- real machines: [transfer.md](transfer.md)

## sources
- VICE manual: https://vice-emu.sourceforge.io/vice_1.html
- project page: https://www.hoxs64.net/
- project page: http://www.ccs64.com/
