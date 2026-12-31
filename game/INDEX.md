---
type: index
domain: game
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Tile-based map encoding, block addressing, world coordinates | [tilemaps.md](tilemaps.md) | Block structure, decode loop, coordinate methods; sourced from Cadaver Rant 4. |
| Multidirectional scrolling, fine/coarse scroll pipeline, doublebuffering | [scrolling.md](scrolling.md) | VIC-II scroll registers, IRQ-staged shifts, color-RAM update; Rant 4 + 4 Ways Scroll. |
| High score comparison, persistence, and display | [hiscore.md](hiscore.md) | Insert in a sorted table of five. Tested code. |
| Scoring mechanics: BCD decimal mode, ASCII digit mode | [scoring.md](scoring.md) | BCD, or a counter on the screen; cycles. Tested code. |
| Game loop, frame sync, lost frames | [../tasks/game-loop.md](../tasks/game-loop.md) | Keeps its speed when frames are lost. Tested code. |
| Starfield rendering | [../effects/starfield.md](../effects/starfield.md) | Four speeds with `ROL` in 16 characters. Tested code. |
| Sprite movement, collision, projectiles | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite discovery hub: hardware setup, collisions, advanced effects. |
| PRNG / pseudo-random number generator | [../effects/rng.md](../effects/rng.md) | X-ABC PRNG; 38 cycles; 8/16-bit output. |
| Speed optimization (cycle budget, loop unrolling, speedcode) | [../optimization/INDEX.md](../optimization/INDEX.md) | Critical for game engines within rastertime budgets. |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Game-loop skeleton, sprite display, keyboard input, file I/O. |
| effects | [../effects/INDEX.md](../effects/INDEX.md) | Effect techniques shared between demos and games (starfield, fire, RNG, multiplexer). |
| sprites | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite hardware, collision detection, advanced sprite effects. |
| irq | [../irq/INDEX.md](../irq/INDEX.md) | Raster interrupt setup and timing. |
| optimization | [../optimization/INDEX.md](../optimization/INDEX.md) | Cycle reduction, loop unrolling, speedcode — critical within game-engine rastertime budgets. |
| algorithms | [../algorithms/INDEX.md](../algorithms/INDEX.md) | Compression (level data), sorting (sprite multiplexer), 3D math. |
