---
type: index
domain: vic
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| Registers and their bits | [../io/vic-ii.md](../io/vic-ii.md) | All 47 registers, what unused bits give back. Tested code. |
| Banks, `$DD00`, `$D018`, character ROM | [memory-and-banking.md](memory-and-banking.md) | Formula for both registers, picture of all four banks. Tested code. |
| Screen modes: ECM, BMM, MCM | [../graphics/screen-modes.md](../graphics/screen-modes.md) | All eight combinations in one picture. Tested code. |
| Modes made with timing (FLI and others) | [../display-modes/INDEX.md](../display-modes/INDEX.md) | One page for each technique. |
| Cycles per line, cost of sprites and bad lines | [timing.md](timing.md) | All 256 sprite combinations. Tested code. |
| When a line is a bad line | [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md) | The three conditions. Tested code. |
| Avoid all bad lines and keep sprites | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) | Display off only in line 48. Tested code. |
| Borders, raster lines, sprite coordinates | [../concepts/screen-geometry.md](../concepts/screen-geometry.md) | Corners and edges. Tested code. |
| PAL, NTSC, old NTSC, PAL-N | [variants.md](variants.md) | Lines, cycles, detection. Tested code. |
| Raster interrupt | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) | With and without the KERNAL. Tested code. |
| Color values and palette naming | [../colors/palette.md](../colors/palette.md) | Pair with `io/vic-ii.md` when a register stores a color index. |
| Sprite setup and sprite-specific behavior | [../sprites/INDEX.md](../sprites/INDEX.md) | Setup, priority, collisions, cost. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| I/O | [../io/INDEX.md](../io/INDEX.md) | Chip-level register references beyond the curated VIC route. |
| graphics | [../graphics/INDEX.md](../graphics/INDEX.md) | Display-mode-first routing when the question is specifically about picture modes. |
| display-modes | [../display-modes/INDEX.md](../display-modes/INDEX.md) | Per-technique format/spec pages such as FLI, NUFLI, and UFLI. |
| concepts | [../concepts/INDEX.md](../concepts/INDEX.md) | Cross-domain constraints for memory, geometry, color mixing, and interrupts. |
| tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Practical setup sequences that use VIC-II features. |
| sources | [../sources/INDEX.md](../sources/INDEX.md) | Provenance for `mist64/c64ref` and derived local routes. |
