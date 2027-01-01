---
type: index
domain: concepts
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| PAL screen dimensions, raster ranges, border heights, sprite Y offset | [screen-geometry.md](screen-geometry.md) | Use when writing border effects or placing sprites in the border area. |
| Banking ROM, RAM, I/O, character ROM | [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | All eight values of `$01`, tested. |
| IRQ/NMI vectors and interrupt constraints | [../irq/overview.md](../irq/overview.md) | Canonical interrupt route now lives in `/irq`. |
| Screen matrix and color RAM relationship | [../vic/memory-and-banking.md](../vic/memory-and-banking.md) | Banks, `$D018` and the character ROM. |
| PETSCII vs screen code vs keyboard matrix | [../charset/INDEX.md](../charset/INDEX.md) | Agents MUST NOT conflate code spaces. |
| VIC-II bad lines and CPU cycle theft | [vic-bad-lines.md](vic-bad-lines.md) | Use before writing cycle-exact or raster-timed code. |
| Avoid all bad lines and keep sprites | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) | Display off only in line 48. Tested code. |
| Good to know: short facts that save cycles and time | [good-to-know.md](good-to-know.md) | Each links to the tested page. |
| Color mixing — raster tricks, FLI, interlacing, sprite underlay, dithering | [color-mixing.md](color-mixing.md) | The 5 fundamental techniques for expanding beyond 16 hardware colors. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Make a cartridge of 8 or 16 KB: start code, and what the CPU sees in each mode. | [cartridge-modes.md](cartridge-modes.md) | cartridge, EXROM, GAME, CBM80, ROML, ROMH, Ultimax, cartridge start |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Memory | [../memory/INDEX.md](../memory/INDEX.md) | Address ranges and symbols. |
| I/O | [../io/INDEX.md](../io/INDEX.md) | VIC-II, SID, CIA, processor port. |
| IRQ | [../irq/INDEX.md](../irq/INDEX.md) | Canonical interrupt overview, raster setup, stable timing, advanced flow. |
| Charset | [../charset/INDEX.md](../charset/INDEX.md) | Character encodings and keyboard data. |
| Tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Practical recipes that combine concepts. |
