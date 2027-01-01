---
type: reference
domain: tools
granularity: graphics-converters
verified: links
summary: "Tools that turn images into C64 bitmaps, charsets, sprites or runnable pictures."
keywords: [image converter, png2prg, koala converter, NUFLIX, RECOIL, SPOT]
---

# Turn an image into C64 graphics
Tools that turn an image file into a C64 bitmap, character set, sprites or a picture that runs as a program. You can also read how to look up the layout of a picture format in the source of RECOIL.

## facts
- The tools do two different jobs.
- **Converting** starts from a photo or full-color image, and the tool reduces the colors for you.
- **Wiring** starts from a picture that already follows the C64's color rules.

## lookup
| tool | job | input | output |
|---|---|---|---|
| [png2prg](https://github.com/staD020/png2prg) | Wiring | PNG, GIF, JPEG that already follows C64 limits | Hires or multicolor bitmap, charset, PETSCII, ECM, sprites; optional displayer with SID tune |
| [Convertron3000](https://github.com/fieserWolF/convertron3000) | Converting | Any image | Koala or hires, with preview and a list of color clashes. Python. |
| [SPOT](https://github.com/spartaomg/SPOT) | Optimizing | PNG, BMP, KLA | Koala, bitmap, screen and color data arranged to compress better. Windows. |
| [NUFLIX Studio](https://github.com/cobbpg/nuflix-studio) | Converting | Any image | Runnable NUFLIX picture |
| [retropixels](https://github.com/micheldebree/retropixels) | Converting | Any image | C64 formats. Archived: no further development. |
| Mufflon V3.0 | Converting | — | CSDb [237617](https://csdb.dk/release/?id=237617). |
| [RECOIL](https://recoil.sourceforge.net/formats.html) | Viewing, and looking up file layouts | More than 100 C64 picture formats | — |

## sequence — look up a picture format in RECOIL
1. Find the file extension in the [format list](https://recoil.sourceforge.net/formats.html), for example `.afl`.
2. Search the [source, `recoil.fu`](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu) for `Decode` + the extension, for example `DecodeAfl`. The code is open source (MIT).
3. Read the offsets: where the file holds the bitmap, the screens, color RAM, the background color and the sprites, and how a pixel gets its color.

## constraints
- The RECOIL source shows how a **file** is built. It does not show the C64 code or the timing that puts the picture on the screen. Write that yourself and test it in VICE.
- png2prg reads VICE screenshots of 384 × 272 and expects the picture at x=32, y=35. This matches our own PAL measurements with VICE 3.11.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run.

## links

- editors: [graphics-editors.md](graphics-editors.md)
- display modes: [../display-modes/README.md](../display-modes/README.md)
- crunchers: [crunchers.md](crunchers.md)

## sources

- project page: https://github.com/staD020/png2prg
- project page: https://github.com/fieserWolF/convertron3000
- project page: https://github.com/spartaomg/SPOT
- project page: https://github.com/cobbpg/nuflix-studio
- project page: https://github.com/micheldebree/retropixels
- [RECOIL formats](https://recoil.sourceforge.net/formats.html)
- [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), MIT, by Piotr Fusik
- release data: https://csdb.dk/
