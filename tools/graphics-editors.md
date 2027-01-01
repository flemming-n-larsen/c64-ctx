---
type: reference
domain: tools
granularity: graphics-editors
verified: links
summary: "Editors for bitmaps, sprites, charsets and PETSCII, on PC and on the C64 itself."
keywords: [pixel editor, CharPad, SpritePad, Pixcen, Multipaint, Petmate, Koala Painter, FLI editor]
---

# Graphics editors
Programs for drawing bitmaps, sprites, character sets and PETSCII, on a PC and on the C64 itself. For the C64 programs the tables also show the file extension and picture size, and link to pages about the extended display modes.

## facts
- Pick the display mode first, then an editor that saves that mode. The file format decides how your displayer, the code that shows the picture, must lay out memory.
- To turn a finished image into C64 data, see [graphics-converters.md](graphics-converters.md).

## lookup — PC and browser
| tool | runs on | use | notes |
|---|---|---|---|
| [Pixcen](https://github.com/Hammarberg/pixcen) | Windows | Bitmap and pixel art | Open source, GPL-3.0. [Website](http://binarybone.com/pixcen) |
| [Multipaint](https://multipaint.kameli.net/) | Windows, macOS, Linux | Drawing within the color limits of the C64 and other machines | Shows color clash; exports programs and source. Needs Java. |
| [CharPad](https://subchristsoftware.itch.io/charpad-c64-free) | Windows | Charsets, tiles, maps | The free edition is marked as an old version. |
| [SpritePad Pro](https://subchristsoftware.itch.io/spritepad-c64-pro) | Windows | Sprites, animation, overlays | Paid. |
| [Spritemate](https://www.spritemate.com/) | Browser | Sprites | [Open source](https://github.com/Esshahn/spritemate), MIT; reads and writes SpritePad files. |
| [VChar64](https://github.com/ricardoquesada/vchar64) | Windows, macOS, Linux | Charsets, tiles, maps, bitmaps | 5 VIC-II modes, including ECM. [Website](https://retro.moe/vchar64/) |
| [Petmate 9](https://github.com/wbochar/petmate9) | Windows, macOS, Linux | PETSCII | Active continuation of [Petmate](https://nurpax.github.io/petmate/), MIT. |
| [NUFLIX Studio](https://github.com/cobbpg/nuflix-studio) | PC (Unity) | NUFLIX pictures | Converts and exports a runnable program; open source, MIT. |
| Timanthes 3.0 Beta | PC | Bitmap painting | Focus, 2009. CSDb [75871](https://csdb.dk/release/?id=75871). |
| Project One | PC | Bitmap painting | Oswald. CSDb [39261](https://csdb.dk/release/?id=39261). |
| OxPaint | PC | Bitmap painting | Oxidy. CSDb [52822](https://csdb.dk/release/?id=52822). |
| HermIRES | PC | Bitmap painting | Hermit. CSDb [128693](https://csdb.dk/release/?id=128693). |

## lookup — on the C64, standard bitmaps
The extensions and sizes are those listed by RECOIL, a picture viewer that reads these formats.

| tool | saves as | size | CSDb |
|---|---|---|---|
| Koala Painter | `KOA`, `KLA`, `GIG` | 160 × 200 | [236354](https://csdb.dk/release/?id=236354) |
| Advanced Art Studio | `OCP`, `MPI`, `MPIC` | 160 × 200 | [212492](https://csdb.dk/release/?id=212492) |
| Art Studio | `AAS`, `ART` | 320 × 200 | — |
| Amica Paint V1.4 | `AMI` | 160 × 200 | [140483](https://csdb.dk/release/?id=140483) |
| Drazpaint V2.0 | `DRZ`, `DRP` | 160 × 200 | [97376](https://csdb.dk/release/?id=97376) |
| Face Painter V1.0 | `FCP`, `FPT` | 160 × 200 | [30873](https://csdb.dk/release/?id=30873) |
| Vidcom 64 | `VID` | 160 × 200 | [21555](https://csdb.dk/release/?id=21555) |
| Blazing Paddles | `PI`, `BPL` | 160 × 200 | — |
| Saracen Paint | `SAR` | 160 × 200 | — |
| Zoomatic | `ZOM` | 160 × 200 | [7967](https://csdb.dk/release/?id=7967) |
| Doodle V1.1 | `DD`, `DDP` | 320 × 200 | [134381](https://csdb.dk/release/?id=134381) |
| Hi-Eddi | `HED` | 320 × 200 | [180430](https://csdb.dk/release/?id=180430) |
| Interpaint | `IPT` / `IPH` | 160 × 200 / 320 × 200 | [13467](https://csdb.dk/release/?id=13467) |

## lookup — on the C64, extended modes
"Frames" is the number of pictures that alternate. With two frames the picture flickers.

| tool | mode page | saves as | size | frames | CSDb |
|---|---|---|---|---:|---|
| FLI Graph V2.2 | [fli](../display-modes/fli.md) | `BML`, `FLG` | 148 × 200 | 1 | [3773](https://csdb.dk/release/?id=3773) |
| FLI Designer V2.0 | [fli](../display-modes/fli.md) | `FD2` | 148 × 200 | 1 | [31592](https://csdb.dk/release/?id=31592) |
| AFLI-Editor V2.1 | [afli](../display-modes/afli.md) | `AFL` | 296 × 200 | 1 | [158847](https://csdb.dk/release/?id=158847) |
| Hires FLI Designer | [afli](../display-modes/afli.md) | `HFC`, `HFD` | 296 × 112 | 1 | [98268](https://csdb.dk/release/?id=98268) |
| CFLI Designer V1.0 | — | `CFLI` | 296 × 200 | 1 | [97112](https://csdb.dk/release/?id=97112) |
| Funpaint II | [ifli](../display-modes/ifli.md) | `FUN`, `FP2` | 296 × 200 | 2 | [11126](https://csdb.dk/release/?id=11126) |
| Gunpaint V1.2 | [ifli](../display-modes/ifli.md) | `GUN`, `IFL` | 296 × 200 | 2 | [255746](https://csdb.dk/release/?id=255746) |
| Pixel Perfect | [ifli](../display-modes/ifli.md) | `PP`, `PPP` | 296 × 200 | 2 | [55304](https://csdb.dk/release/?id=55304) |
| Drazlace V1.0 | — | `DRL`, `DLP` | up to 320 × 200 | 2 | [48353](https://csdb.dk/release/?id=48353) |
| SHFLI-Editor V1.0 | [shfli](../display-modes/shfli.md) | `SHF` | up to 208 × 167 | 1 | [12668](https://csdb.dk/release/?id=12668) |
| SHIFLI-Editor V1.0 | [shfli](../display-modes/shfli.md) | `SIF` | 96 × 167 | 2 | [12669](https://csdb.dk/release/?id=12669) |
| UFLI-Editor V1.0 | [ufli](../display-modes/ufli.md) | `UFL` | 288 × 200 | 1 | [12670](https://csdb.dk/release/?id=12670) |
| UIFLI-Editor V1.0 | [ufli](../display-modes/ufli.md) | `UIF` | 288 × 200 | 2 | [22847](https://csdb.dk/release/?id=22847) |
| MUFLI Editor V1.0 | [mufli](../display-modes/mufli.md) | `MUF`, `MUP` | 296 × 200 | 1 | [35737](https://csdb.dk/release/?id=35737) |
| NUFLI Editor V1.12 | [nufli](../display-modes/nufli.md) | `NUF`, `NUP` | 320 × 200 | 1 | [95473](https://csdb.dk/release/?id=95473) |

## constraints
- Several C64 programs exist in many patched versions (mouse, REU, NTSC). The CSDb number is one of them, not necessarily the original.
- CharPad stores attributes apart from character data. Check the load order in your displayer.
- You MUST place sprite data at a multiple of 64 bytes in the VIC-II bank.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run. File extensions and sizes are those in the RECOIL list.

## links

- converters: [graphics-converters.md](graphics-converters.md)
- display modes: [../display-modes/README.md](../display-modes/README.md)
- sprites: [../sprites/README.md](../sprites/README.md)
- graphics modes reference: [../graphics/README.md](../graphics/README.md)

## sources

- project page: https://github.com/Hammarberg/pixcen
- project page: https://multipaint.kameli.net/
- project page: https://github.com/Esshahn/spritemate
- project page: https://www.spritemate.com/
- project page: https://github.com/ricardoquesada/vchar64
- project page: https://github.com/wbochar/petmate9
- project page: https://github.com/nurpax/petmate
- project page: https://github.com/cobbpg/nuflix-studio
- project page: https://subchristsoftware.itch.io/charpad-c64-free
- release data: https://csdb.dk/
- file extensions and sizes: [RECOIL formats](https://recoil.sourceforge.net/formats.html)
- which editor belongs to which FLI mode: [codebase64.net GFX editors and converters](https://codebase64.net/doku.php?id=vic:gfx_editors_and_converters), and the tools' own names
- codebase64.net tools page: https://codebase64.net/doku.php?id=tools:start (CC BY-NC-SA 4.0)
