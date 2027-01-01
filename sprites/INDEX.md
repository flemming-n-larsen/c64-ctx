---
type: index
domain: sprites
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| Show a sprite: data, pointer, position, color, size | [display.md](display.md) | All modes in one picture. Tested code. |
| Smallest program with a sprite | [../examples/kickassembler-sprite.md](../examples/kickassembler-sprite.md) | Ready to build. Tested code. |
| In front of or behind the picture and other sprites | [priority.md](priority.md) | `$D01B`, and how a sprite cuts holes in another. Tested code. |
| Hide a part of a sprite: rise from nowhere, fly through a frame | [masking.md](masking.md) | Masks in the background color, or behind the picture. Tested code. |
| One large object from many sprites | [big-objects.md](big-objects.md) | 4 × 4 sprites from four hardware sprites, no gap. Tested code. |
| A giant object that flies over text | [giant-object.md](giant-object.md) | 56 sprites from eight, over bad lines, with all limits. Tested code. |
| A giant object out over all borders and corners | [giant-object-borders.md](giant-object-borders.md) | No text possible. Tested code. |
| Sprites over text and through the side borders | [open-sides-over-text.md](open-sides-over-text.md) | At most four, never sprite 0. Tested code. |
| Cover the whole picture and the borders with sprites | [full-screen.md](full-screen.md) | 88 fields, no text possible. Tested code. |
| Several layers of depth, parallax | [layers.md](layers.md) | Behind and in front of text, with different speeds. Tested code. |
| Has a sprite hit something | [collisions.md](collisions.md) | `$D01E` and `$D01F` in sixteen situations. Tested code. |
| What sprites cost, also when hidden | [cost.md](cost.md) | Choose numbers and Y to save cycles. Tested code. |
| All sprite registers | [../io/vic-ii.md](../io/vic-ii.md) | Addresses and bits. |
| Where a sprite is seen | [../concepts/screen-geometry.md](../concepts/screen-geometry.md) | Corners and edges. Tested code. |
| More than 8 sprites | [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md) | 24 objects, sorted by Y. Tested code. |
| Sprites in the border | [../effects/open-borders.md](../effects/open-borders.md) | Top, bottom and sides. Tested code. |
| A row of sprites at different heights | [../effects/dysp.md](../effects/dysp.md) | DYSP in open side borders. Tested code. |
| Sprites without bad lines | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) | The same timing on every line. Tested code. |
| Eight sprites over text without bad lines | [../effects/text-without-bad-lines.md](../effects/text-without-bad-lines.md) | 80 balloons over 25 rows. Tested code. |
| Sprites as extra colors under a picture | [../display-modes/ufli.md](../display-modes/ufli.md) | Also [../display-modes/nufli.md](../display-modes/nufli.md) and [../display-modes/mufli.md](../display-modes/mufli.md). |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| A multicolor picture on the whole screen: 35 sprites behind ordinary text or a bitmap. | [behind-text.md](behind-text.md) | sprite underlay, sprites behind text, background picture, more colors, D01B, D018 |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| VIC | [../vic/INDEX.md](../vic/INDEX.md) | VIC-II-wide banking, timing, and screen-mode context that sprites depend on. |
| tasks | [../tasks/INDEX.md](../tasks/INDEX.md) | Recipe-first entry point for concrete sprite setup work. |
| effects | [../effects/INDEX.md](../effects/INDEX.md) | Named demo/game sprite techniques such as DYSP and multiplexers. |
| display-modes | [../display-modes/INDEX.md](../display-modes/INDEX.md) | Sprite-underlay picture formats. |
| examples | [../examples/INDEX.md](../examples/INDEX.md) | Buildable sprite examples. |
| sources | [../sources/INDEX.md](../sources/INDEX.md) | Provenance for `mist64/c64ref` and Codebase64-derived local routes. |
