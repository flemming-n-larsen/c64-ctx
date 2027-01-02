---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Picture files: Koala, Art Studio, FLI and more with sizes and offsets, and a Koala viewer."
keywords: [Koala, KLA, Art Studio, OCP, picture file format, file offsets, Drazpaint, picture viewer]
---

# Picture files and how to show them
Where the bitmap, the screen and the colors stand in picture files from Koala Painter, Art Studio and other programs. Look up a format here to find its parts when you write a viewer or a converter. The example is a viewer for Koala pictures.

## facts
- A picture file is a copy of the picture's memory, one part after another. Only the order differs from program to program.
- The first two bytes are the load address. All offsets below count them, so subtract 2 to get the place in memory.
- A multicolor picture has 8000 bytes of bitmap, 1000 of screen, 1000 of color RAM and the background color. A hires picture has only the bitmap and the screen.
- The extension does not always tell you the format. Check the size too.

## pictures
![A yellow and orange balloon with the C= sign over green ground](../images/koala.png)

A Koala picture, shown by the example. The bits of each pixel choose the color:

| bits | color from | in the picture |
|---|---|---|
| `00` | background byte | ![blue](../images/color-6.png) blue |
| `01` | screen, high half | ![yellow](../images/color-7.png) yellow |
| `10` | screen, low half | ![orange](../images/color-8.png) orange |
| `11` | color RAM | ![green](../images/color-5.png) green |

## lookup — multicolor, 160 × 200
| format | extension | size | bitmap | screen | color RAM | background |
|---|---|---:|---:|---:|---:|---:|
| **Koala Painter** | `.kla`, `.koa` | 10,003 | `$0002` | `$1F42` | `$232A` | `$2712` |
| Koala, packed | `.gg` | any | as Koala, after unpacking | | | |
| Advanced Art Studio | `.ocp`, `.mpi`, `.mpic` | 10,018 | `$0002` | `$1F42` | `$233A` | `$232B` |
| Blazing Paddles | `.bpl` | 10,242 | `$0002` | `$2002` | `$2402` | `$1F82` |
| name not known | `.dol`, `.bed`, `.vid` | 10,242<br>10,241<br>10,050 | `$0802` | `$0402` | `$0002` | `$07EA` |
| Drazpaint, offsets after unpacking | `.drz`, `.drp` | packed | `$0802` | `$0402` | `$0002` | `$2742` |

In a packed Koala file, a repeated byte is stored as three bytes: `$FE`, the value, and the count. All other bytes stand for themselves.

## lookup — hires, 320 × 200
| format | extension | size | bitmap | screen |
|---|---|---:|---:|---:|
| **Art Studio** and others | `.art`, `.aas`, `.iph`, `.gig`, `.hpc` | 9,009<br>9,002<br>9,003 | `$0002` | `$1F42` |
| Hi-Eddi | `.hed` | — | `$0002` | `$2002` |
| Doodle | `.dd`, `.ddp`, `.het`, `.rph` | 9,218<br>9,026<br>9,217<br>9,346 | `$0402` | `$0002` |
| Doodle, packed as Koala above | `.jj` | any | `$0402` | `$0002` |
| bitmap only, white on black | `.hbm`, `.fgs`, `.mon`, `.gcd` | 8,002<br>8,194 | `$0002` | — |

## lookup — FLI and two pictures in turn
| format | extension | size | where |
|---|---|---:|---|
| FLI | `.fli`, `.fd2` | 17,409<br>17,218 | color RAM `$0002`, eight screens `$0402`, bitmap `$2402` |
| FLI with one background | `.flm` | 17,410 | the same, background `$4381` |
| FLI with a background per line | `.bml` | 17,474 | backgrounds `$0002`, color RAM `$0102`, screens `$0502`, bitmap `$2502` |
| Hires FLI | `.afl` | 16,385 | screens `$0002`, bitmap `$2002`; see [afli.md](afli.md) |
| Big FLI, 400 lines | `b` in the third byte | 33,795 | color RAM `$0003`, screens `$0403` and `$4403`, bitmaps `$2403` and `$6403`. In the lower half everything is moved 24 cells; see [fli-400.md](fli-400.md) |
| Multicolor interlace | `.mci` | 19,434 | screens `$0002` and `$4402`, bitmaps `$0402` and `$2402`, color RAM `$4802`, background `$03EA`; see [interlace.md](interlace.md) |
| Hires interlace | `.hle` | 32,770 | bitmaps `$0002` and `$6002`, screens `$2002` and `$4002` |

## lookup — pictures and logos with four fixed colors
Each dot is two bits, as in a multicolor picture, but the four colors are the same everywhere. The shapes lie cell by cell, 40 cells in a row. In `.ile` and `.mle` the second set is moved one pixel to the right and shown in turn with the first, as in [text-interlace.md](text-interlace.md).

| format | size | pixels | first set | second set | colors for `00`, `01`, `10`, `11` |
|---|---:|---|---:|---:|---|
| `.cle` | 8,194 | 320 × 200 | `$0002` | — | `$1F44`, `$1F42` high half, `$1F42` low half, `$1F43` |
| `.ile` | 4,098 | 320 × 48 | `$0802` | `$0002` | `$0FFE`, `$0FFF`, `$1000`, `$1001` |
| `.mle` | 4,098 | 320 × 56, at most 256 cells | `$0802` | `$0002` | not in the file. RECOIL shows black, brown, orange, green |

For files of UFLI, NUFLI, MUFLI and other modes with sprites, see their pages in [README.md](README.md).

## constraints
- The offsets come from the decoder in RECOIL. Of these formats, only Koala has been shown on the C64 for this page.
- Screen and color RAM are 1000 bytes each. A loop over 4 × 256 bytes copies 24 bytes too many, and the sprite pointers are among them.
- A picture that loads at `$6000` can stay there: use VIC bank 1 with the bitmap at `$6000`.
- Other formats: [how to look them up in RECOIL](../tools/graphics-converters.md).

## examples
The whole program: [../examples/display-modes/file-formats.asm](../examples/display-modes/file-formats.asm)

The most important lines:

```kickass excerpt
.const FILE   = $6000                   // the file without its two-byte load address
.const BITMAP = FILE                    // 8000 bytes
.const CODES  = FILE + 8000             // 1000 bytes: colors of the pairs 01 and 10
.const COLORS = FILE + 9000             // 1000 bytes: color of the pair 11
.const BACK   = FILE + 10000            // 1 byte: color of the pair 00
.const SCREEN = $5c00
// ...
start:
    sei
    lda #$0b                            // display off while copying
    sta $d011
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        .var o = p == 3 ? 744 : p*256   // 1000 bytes: not one more
        lda CODES + o,x
        sta SCREEN + o,x
        lda COLORS + o,x
        sta $d800 + o,x
    }
    inx
    bne !-
    lda BACK
    sta $d021
    lda #0
    sta $d020
    lda #$02                            // VIC bank $4000-$7FFF: the bitmap stays where it is
    sta $dd00
    lda #((SCREEN - $4000) >> 6) | $08  // screen $5C00, bitmap $6000
    sta $d018
    lda #$18                            // multicolor
    sta $d016
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    lda #$3b                            // bitmap on
    sta $d011
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    lda #250
!:  cmp $d012
    bne !-
finished:
    nop
    jmp *
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that reads a 10,003 byte file with the offsets above: 0 wrong pixels.
- A copy that takes the colors 24 bytes too late fails the test, as it should.

## links
- multicolor bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- converters: [../tools/graphics-converters.md](../tools/graphics-converters.md)
- loading a file: [../tasks/load-save-file.md](../tasks/load-save-file.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), decoders for the formats above — MIT
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg), by Alien426 — CC BY-SA 4.0
