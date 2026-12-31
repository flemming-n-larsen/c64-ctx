---
type: index
domain: display-modes
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| ECM — extended color mode | [ecm.md](ecm.md) | Text with four backgrounds; 64 characters. Tested code. |
| FLI — per-line `$D018` color trick | [fli.md](fli.md) | Forced bad line on every line; 8 screen matrices; FLI bug. Tested code. |
| IFLI — interlaced FLI (Gunpaint, Funpaint, Pixel Perfect) | [ifli.md](ifli.md) | Two FLI pictures in turn, one hires pixel apart. Tested code. |
| UFLI / UIFLI — FLI over six wide sprites | [ufli.md](ufli.md) | Three colors in 8 × 2 pixels, 288 wide. Tested code. |
| NUFLI / NUIFLI — sprite colors change too, full width | [nufli.md](nufli.md) | 320 × 200 without flicker; the FLI bug is covered. Tested code. |
| MUFLI / MUIFLI — hires or multicolor sprites under FLI | [mufli.md](mufli.md) | Mode and color of each sprite change every two lines. Tested code. |
| ECI / IAFLI — two hires FLI pictures in turn | [eci.md](eci.md) | Four mixed colors in 8 × 1 pixels. Tested code. |
| HCB — half char bitmap | [hcb.md](hcb.md) | Four new colors in every 4 × 4 pixels; color RAM rewritten every four lines. Tested code. |
| MCI — multicolor interlace (Drazlace, True Paint) | [interlace.md](interlace.md) | Two multicolor pictures in turn, half a pixel apart, two writes per frame. Tested code. |
| XFLI / XIFLI — FLI over eight multicolor sprites | [xfli.md](xfli.md) | 192 pixels wide; a new sprite color every second line. Tested code. |
| SHFLI / SHIFLI / SHF-XL — FLI under two sprite layers | [shfli.md](shfli.md) | Eight sprites and a late bad line on every line. Tested code. |
| SH / SHI — hires with two sprite layers | [sh.md](sh.md) | Four colors at full resolution on 96 pixels, no FLI. Tested code. |
| AFLI — hires FLI | [afli.md](afli.md) | Two new colors in every 8 × 1 pixels. Tested code. |
| FLI with a new background on every line; color of the FLI bug | [fli-background.md](fli-background.md) | `$D021`, `$D018` and `$D011` in 23 cycles. Tested code. |
| MRFLI — multi-resolution FLI | [mrfli.md](mrfli.md) | Per-line MCM toggle for mixed hires/multicolor regions |
| TRIFLI — tri-interlaced FLI | [trifli.md](trifli.md) | 3-frame rotation; ~200–300 perceived colors |
| ASSLACE — alternating sprite sieve interlace | [asslace.md](asslace.md) | Sprite grid sieve toggled between frames |
| RGBX — colored sprites behind black text | [rgbx.md](rgbx.md) | Mode of the demo *Colors* (X'2026); 64 mixed colors, 3-frame cycle; verified example |
| Hires color mixing — checkerboard, DCM, ALM, four colors | [hires-color-mixing.md](hires-color-mixing.md) | 136 two-color mixes or 4 colors per cell; one `$D018` write per frame; verified example |
| Megatext — oversized bitmap text | [megatext.md](megatext.md) | Large glyphs rendered into bitmap; no special VIC trick |
| Software screen modes (16×16 char matrix) | [software-screen-modes.md](software-screen-modes.md) | Custom pixel grid via charset design; no VIC register trick; includes scroll variant |

## pages
<!-- GENERATED:routes -->
_Every page in this domain is reached from `## routes` above._
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Graphics | [../graphics/INDEX.md](../graphics/INDEX.md) | Hardware mode register reference (8 official modes) + unofficial modes index |
| VIC | [../graphics/screen-modes.md](../graphics/screen-modes.md) | All eight mode combinations, tested. |
| Graphics | [../graphics/unofficial-modes.md](../graphics/unofficial-modes.md) | Full name/abbreviation table with links back to these spec pages |
| Concepts | [../concepts/color-mixing.md](../concepts/color-mixing.md) | The 5 underlying color-expansion techniques |
| Effects | [../effects/INDEX.md](../effects/INDEX.md) | Runtime demo/game visual effects (rasterbars, fire, plasma, etc.) |
| Tasks | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) | IRQ setup required by most display modes |
| Effects | [../irq/stable-timing.md](../irq/stable-timing.md) | Prerequisite for cycle-exact display mode work |
| Effects | [../effects/open-borders.md](../effects/open-borders.md) | Border opening trick used by SHIFXL and similar |
