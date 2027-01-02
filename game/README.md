---
type: index
domain: game
source: codebase64.net
---

# Games
Parts that most games need: levels built from tiles, scrolling, collisions, points and high scores. The routines are written so they fit together in a loop that runs once per frame.

Start with the [game loop](../tasks/game-loop.md). Moving figures are in [sprites](../sprites/README.md).

![Part of a level with hills and trees, and a panel with score, lives and time below it](../images/scrolling.png)

## pages
### Levels
| topic | page | what you get |
|---|---|---|
| Level built from tiles; what is at a place | [tilemaps.md](tilemaps.md) | Level of 160 × 96 characters from 960 bytes; collisions |
| Scroll a large level in all directions | [scrolling.md](scrolling.md) | Two screens, color RAM in the same frame, fixed panel |
| Scroll a level larger than memory, and faster | [scroll-tiles.md](scroll-tiles.md) | 1024 × 256 characters from 16 KB, 8 pixels per frame |
| Keep track of where things are | [positions.md](positions.md) | Tile and place in the tile: collision lookup in 26 cycles, sprite X in 73 |

### Movement and speed
| topic | page | what you get |
|---|---|---|
| Game loop, frame sync, lost frames | [tasks/game-loop.md](../tasks/game-loop.md) | Keeps its speed when frames are lost |
| Game logic in every second frame, movement in every frame | [half-rate.md](half-rate.md) | Half the work, and the movement is just as smooth |
| Sprites: movement, collisions, shots | [sprites](../sprites/README.md) | Starting page for everything about sprites |
| Make it faster | [optimization](../optimization/README.md) | Count cycles, unroll loops, generate code |

### Points
| topic | page | what you get |
|---|---|---|
| Count points and show them | [scoring.md](scoring.md) | With BCD, or with a counter directly on the screen; cycles |
| High score table | [hiscore.md](hiscore.md) | Insert a score in a sorted table of five |
| Names in the high score table | [hiscore-names.md](hiscore-names.md) | Written with the joystick, and the table is saved on disk |

### Extras
| topic | page | what you get |
|---|---|---|
| Sound effects while music plays | [music/sound-effects.md](../music/sound-effects.md) | One write starts an effect, with priorities |
| Starfield | [effects/starfield.md](../effects/starfield.md) | Four speeds with `ROL` in 16 characters |
| Random numbers | [effects/rng.md](../effects/rng.md) | 8 or 16 bits in 38 cycles |

## related
- [Tasks](../tasks/README.md): a game loop to start from, sprites, keyboard and files.
- [Effects](../effects/README.md): starfield, fire, random numbers and more than 8 sprites.
- [IRQ](../irq/README.md): raster interrupt setup and timing.
- [Algorithms](../algorithms/README.md): packing level data, sorting sprites and 3D math.
