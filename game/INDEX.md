---
type: index
domain: game
source: codebase64.net
---

## routes
| need | read | notes |
|---|---|---|
| Level built from tiles; what is at a place | [tilemaps.md](tilemaps.md) | Level of 160 × 96 characters from 960 bytes; collisions. Tested code. |
| Scroll a large level in all directions | [scrolling.md](scrolling.md) | Two screens, color RAM in the same frame, fixed panel. Tested code. |
| High score comparison, persistence, and display | [hiscore.md](hiscore.md) | Insert in a sorted table of five. Tested code. |
| Scoring mechanics: BCD decimal mode, ASCII digit mode | [scoring.md](scoring.md) | BCD, or a counter on the screen; cycles. Tested code. |
| Game loop, frame sync, lost frames | [../tasks/game-loop.md](../tasks/game-loop.md) | Keeps its speed when frames are lost. Tested code. |
| Starfield rendering | [../effects/starfield.md](../effects/starfield.md) | Four speeds with `ROL` in 16 characters. Tested code. |
| Sprite movement, collision, projectiles | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite discovery hub: hardware setup, collisions, advanced effects. |
| PRNG / pseudo-random number generator | [../effects/rng.md](../effects/rng.md) | X-ABC PRNG; 38 cycles; 8/16-bit output. |
| Speed optimization (cycle budget, loop unrolling, speedcode) | [../optimization/INDEX.md](../optimization/INDEX.md) | Critical for game engines within rastertime budgets. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Game logic in every second frame, and movement in every frame: half the work, same smoothness. | [half-rate.md](half-rate.md) | interpolation, half rate, 25 Hz logic, smooth movement, frame time |
| Names in the high score table with the joystick, and the table on disk. | [hiscore-names.md](hiscore-names.md) | high score, enter name, initials, save scores, scratch file, drive status, file exists |
| Keep positions as tile and place in the tile: collision lookup in 26 cycles, sprite X in 73. | [positions.md](positions.md) | object position, world coordinates, map collision, subpixel, sprite position |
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
