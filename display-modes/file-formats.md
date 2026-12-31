---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Picture files: Koala, Art Studio, FLI and more with sizes and offsets, and a Koala viewer."
keywords: [Koala, KLA, Art Studio, OCP, picture file format, file offsets, Drazpaint, picture viewer]
---

## facts
- A picture file is the memory of the picture, one part after another. Only the order differs from program to program.
- The first two bytes are the load address. All offsets below count them: subtract 2 for the place in memory.
- A multicolor picture has 8000 bytes of bitmap, 1000 of screen, 1000 of color RAM and the background color. A hires picture has bitmap and screen only.
- The extension does not always tell the format. Check the size too.

## pictures
![A yellow and orange balloon with the C= sign over green ground](../images/koala.png)

A Koala picture, shown by the example. The bits of each pixel choose the color:

| bits | color from | in the picture |
|---|---|---|
| `00` | background byte | ![blue](../images/color-6.png) blue blue |
| `01` | screen, high half | ![yellow](../images/color-7.png) yellow yellow |
| `10` | screen, low half | ![orange](../images/color-8.png) orange orange |
| `11` | color RAM | ![green](../images/color-5.png) green green |

## lookup — multicolor, 160 × 200
| format | extension | size | bitmap | screen | color RAM | background |
|---|---|---:|---:|---:|---:|---:|
| **Koala Painter** | `.kla`, `.koa` | 10,003 | `$0002` | `$1F42` | `$232A` | `$2712` |
| Koala, packed | `.gg` | any | as Koala, after unpacking | | | |
| Advanced Art Studio | `.ocp`, `.mpi`, `.mpic` | 10,018 | `$0002` | `$1F42` | `$233A` | `$232B` |
| Blazing Paddles | `.bpl` | 10,242 | `$0002` | `$2002` | `$2402` | `$1F82` |
| name not known | `.dol`, `.bed`, `.vid` | 10,242<br>10,241<br>10,050 | `$0802` | `$0402` | `$0002` | `$07EA` |
| Drazpaint, unpacked | `.drz`, `.drp` | packed | `$0802` | `$0402` | `$0002` | `$2742` |

Packed Koala: `$FE`, value, count stands for a repeated byte. All other bytes stand for themselves.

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
| Multicolor interlace | `.mci` | 19,434 | screens `$0002` and `$4402`, bitmaps `$0402` and `$2402`, color RAM `$4802`, background `$03EA`; see [interlace.md](interlace.md) |
| Hires interlace | `.hle` | 32,770 | bitmaps `$0002` and `$6002`, screens `$2002` and `$4002` |

Files for UFLI, NUFLI, MUFLI and other sprite modes: see their pages in [INDEX.md](INDEX.md).

## constraints
- The offsets come from the RECOIL decoder. Of these formats, only Koala has been shown on the C64 for this page.
- Screen and color RAM are 1000 bytes. A loop over 4 × 256 bytes copies 24 bytes too many, among them the sprite pointers.
- A picture at `$6000` can stay there: use VIC bank 1 with the bitmap at `$6000`.
- Other formats: [how to look them up in RECOIL](../tools/graphics-converters.md).

## examples
```kickass
// Shows a picture in Koala format: the file is loaded to $6000, its usual place.
BasicUpstart2(start)
//! run: cycles=5000000

.const FILE   = $6000                   // the file without its two-byte load address
.const BITMAP = FILE                    // 8000 bytes
.const CODES  = FILE + 8000             // 1000 bytes: colors of the pairs 01 and 10
.const COLORS = FILE + 9000             // 1000 bytes: color of the pair 11
.const BACK   = FILE + 10000            // 1 byte: color of the pair 00
.const SCREEN = $5c00

* = $0810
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
finished:                       //! pal: line=250 hits>=1
                                //! image: pal=9d8ac05c556c8823
                                //! picture: images/koala.png
    nop
    jmp *

// Instead of a file: a drawing in the same format. For a real file, load it with
// .import c64 "picture.kla" at this place.
.function balloon(x, y) {               // the balloon of the page big-objects.md
    .var dx = abs(x - 47.5)
    .var r  = sqrt(pow(dx, 2) + pow(y - 32.5, 2))
    .if (y > 73) .return dx < 8 && y < 83 && (y < 75.5 || y > 76.5) ? 1 : 0
    .if (y > 64) .return abs(dx - 8.5 + (y - 64)*0.15) < 0.7 ? 1 : 0
    .if (r > 32.5 && (y < 48 || dx > 28.5 - (y - 48)*1.17)) .return 0
    .var u = (x - 47.5)/0.28 + 65
    .var v = abs(y - 31.5)/0.28
    .var c = sqrt(pow(u - 61, 2) + pow(v, 2))
    .if (c > 32 && c < 61 && u < 78) .return 0
    .if (u >= 78 && v > 3 && v < 27 && u < 103 + v) .return 0
    .return 1
}

.function pair(x, y) {                  // x 0-159, y 0-199: the two bits of a pixel
    .if (y >= 176 + 6*sin(x/18)) .return 3                              // ground
    .var u = (x*2 + 1 - 160)/1.9 + 47.5
    .var v = (y - 12)/1.9
    .if (balloon(u, v) == 1) .return u - v*0.4 + mod(x + y, 2)*9 < 48 ? 1 : 2   // light, shadow
    .return 0                                                           // sky
}
* = FILE
.for (var row = 0; row < 25; row++) {
    .for (var col = 0; col < 40; col++) {
        .for (var l = 0; l < 8; l++) {
            .var b = 0
            .for (var p = 0; p < 4; p++) .eval b = b*4 + pair(col*4 + p, row*8 + l)
            .byte b
        }
    }
}
.fill 1000, $78                         // 01 = yellow, 10 = orange
.fill 1000, 5                           // 11 = green
.byte 6                                 // 00 = blue
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that reads a 10,003 byte file with the offsets above: 0 wrong pixels.
- The test was seen to fail on a copy that takes the colors 24 bytes too late.

## links
- multicolor bitmap: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- converters: [../tools/graphics-converters.md](../tools/graphics-converters.md)
- loading a file: [../tasks/load-save-file.md](../tasks/load-save-file.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), decoders for the formats above — MIT
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
