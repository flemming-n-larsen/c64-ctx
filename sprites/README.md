---
type: index
domain: sprites
source: c64ref
---

# Sprites
Sprites are small pictures that the VIC-II draws by itself, in front of or behind the rest of the screen. There are eight, each 24 × 21 pixels, and you can use each of them again further down the screen.

Begin with [show a sprite](display.md). After that the folder goes from collisions and priority to giant objects that fly over text and out through the borders.

![A giant yellow balloon with the C= sign over lines of text](../images/giant-object-1.png)

## pages
### First steps
| topic | page | what you get |
|---|---|---|
| Show a sprite: data, pointer, position, color, size | [display.md](display.md) | All modes in one picture |
| Smallest program with a sprite | [examples/kickassembler-sprite.md](../examples/kickassembler-sprite.md) | Ready to build |
| In front of or behind the picture and other sprites | [priority.md](priority.md) | `$D01B`, and how a sprite cuts holes in another |
| Has a sprite hit something | [collisions.md](collisions.md) | `$D01E` and `$D01F` in sixteen situations |
| Where a sprite is seen | [concepts/screen-geometry.md](../concepts/screen-geometry.md) | Corners and edges |
| All sprite registers | [io/vic-ii.md](../io/vic-ii.md) | Addresses and bits |

### More than eight
| topic | page | what you get |
|---|---|---|
| More than 8 sprites | [effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md) | 24 objects, sorted by Y |
| Several layers of depth, parallax | [layers.md](layers.md) | Behind and in front of text, with different speeds |
| What sprites cost, also when hidden | [cost.md](cost.md) | Choose numbers and Y to save cycles |
| Cover the whole picture and the borders with sprites | [full-screen.md](full-screen.md) | 88 fields, no text possible |

### Large objects and masks
| topic | page | what you get |
|---|---|---|
| One large object from many sprites | [big-objects.md](big-objects.md) | 4 × 4 sprites from four hardware sprites, no gap |
| A giant object that flies over text | [giant-object.md](giant-object.md) | 56 sprites from eight, over bad lines, with all limits |
| A giant object out over all borders and corners | [giant-object-borders.md](giant-object-borders.md) | No text possible |
| Hide a part of a sprite: rise from nowhere, fly through a frame | [masking.md](masking.md) | Masks in the background color, or behind the picture |

### In the borders and without bad lines
| topic | page | what you get |
|---|---|---|
| Sprites in the border | [effects/open-borders.md](../effects/open-borders.md) | Top, bottom and sides |
| Sprites over text and through the side borders | [open-sides-over-text.md](open-sides-over-text.md) | At most four, never sprite 0 |
| A row of sprites at different heights | [effects/dysp.md](../effects/dysp.md) | DYSP in open side borders |
| Sprites without bad lines | [effects/no-bad-lines.md](../effects/no-bad-lines.md) | The same timing on every line |
| Eight sprites over text without bad lines | [effects/text-without-bad-lines.md](../effects/text-without-bad-lines.md) | 80 balloons over 25 rows |

### More colors
| topic | page | what you get |
|---|---|---|
| A multicolor picture behind ordinary text or a bitmap | [behind-text.md](behind-text.md) | 35 sprites cover the whole screen |
| Sprites as extra colors under a picture | [display-modes/ufli.md](../display-modes/ufli.md) | Also [../display-modes/nufli.md](../display-modes/nufli.md) and [../display-modes/mufli.md](../display-modes/mufli.md) |

## related
- [VIC](../vic/README.md): banking, timing and screen modes, which also decide what sprites can do.
- [Tasks](../tasks/README.md): step by step to the first sprite.
- [Effects](../effects/README.md): more than 8 sprites, DYSP and other named tricks.
- [Display modes](../display-modes/README.md): picture formats with sprites under the picture.
- [Examples](../examples/README.md): complete sprite programs to build.
