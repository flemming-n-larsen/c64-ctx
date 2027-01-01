---
type: reference
domain: graphics
granularity: atomic
verified: vice
summary: "All eight ECM/BMM/MCM combinations in one tested program: bits, memory and color sources."
keywords: [screen modes, bitmap mode, multicolor, hires, extended color mode, ECM, BMM, MCM]
---

## lookup — the modes
| ECM | BMM | MCM | mode | pixels | colors in one cell |
|:---:|:---:|:---:|---|---|---|
| 0 | 0 | 0 | standard text | 320 × 200 | 2: one free, one for the whole screen |
| 0 | 0 | 1 | multicolor text | 160 × 200, or 320 × 200 in cells with color RAM below 8 | 4: one free (0–7), three for the whole screen |
| 0 | 1 | 0 | standard bitmap | 320 × 200 | 2, both free |
| 0 | 1 | 1 | multicolor bitmap | 160 × 200 | 4: three free, one for the whole screen |
| 1 | 0 | 0 | extended color text (ECM) | 320 × 200 | 2: one free, one of four for the whole screen |
| 1 | 0 | 1 | invalid | — | all black |
| 1 | 1 | 0 | invalid | — | all black |
| 1 | 1 | 1 | invalid | — | all black |

ECM is bit 6 and BMM bit 5 of `$D011`. MCM is bit 4 of `$D016`.

## pictures
The same bytes in memory, shown in all eight modes. Only the three mode bits change, every three rows:

![Bands of patterned cells in different colors, then a black area, then one row of the first pattern](../images/screen-modes.png)

Two neighboring cells from each band, twelve times larger. Every cell has the same eight bytes: four times `%00011011`, two times `%11110000`, then `%10101010` and `%00000000`. The screen code is `$78`. Color RAM is 1 in the left cell and 10 in the right one.

| mode | cells | color of a `0` or `00` | `01` | `10` | `1` or `11` |
|---|---|---|---|---|---|
| standard text | ![Two cells with narrow stripes](../images/screen-modes-0.png) | ![blue](../images/color-6.png) blue, `$D021` | — | — | left ![white](../images/color-1.png) white<br>right ![light red](../images/color-a.png) light red<br>color RAM |
| multicolor text | ![Left cell as before, right cell with wide pixels](../images/screen-modes-1.png) | ![blue](../images/color-6.png) blue, `$D021` | ![green](../images/color-5.png) green, `$D022` | ![purple](../images/color-4.png) purple, `$D023` | ![red](../images/color-2.png) red: color RAM 10 without bit 3 |
| standard bitmap | ![Two equal cells in yellow and orange](../images/screen-modes-2.png) | ![orange](../images/color-8.png) orange, low half of the screen byte | — | — | ![yellow](../images/color-7.png) yellow, high half of the screen byte |
| multicolor bitmap | ![Two cells with wide pixels in four colors](../images/screen-modes-3.png) | ![blue](../images/color-6.png) blue, `$D021` | ![yellow](../images/color-7.png) yellow, high half | ![orange](../images/color-8.png) orange, low half | left ![white](../images/color-1.png) white<br>right ![light red](../images/color-a.png) light red<br>color RAM |
| ECM | ![Two cells with narrow stripes on green](../images/screen-modes-4.png) | ![green](../images/color-5.png) green, `$D022`: the screen code starts with `01` | — | — | left ![white](../images/color-1.png) white<br>right ![light red](../images/color-a.png) light red<br>color RAM |

## lookup — memory
| mode | byte in screen RAM | color RAM | graphics data |
|---|---|---|---|
| standard text | character code | color of the `1` pixels, 0–15 | 2 KB characters |
| multicolor text | character code | bit 3: multicolor on; bits 0–2: color of `11` | 2 KB characters |
| standard bitmap | high half: color of `1`; low half: color of `0` | not used | 8000 bytes |
| multicolor bitmap | high half: color of `01`; low half: color of `10` | color of `11`, 0–15 | 8000 bytes |
| ECM | bits 6–7: background `$D021`–`$D024`; bits 0–5: character | color of the `1` pixels, 0–15 | 512 bytes, 64 characters |

Where the data is found: [../vic/memory-and-banking.md](../vic/memory-and-banking.md).

## examples
```kickass
// The same bytes in all eight mode combinations, one band of three rows each.
BasicUpstart2(start)
//! run: cycles=15000000

.const SCREEN = $0400
.const DATA   = $2000           // character set and bitmap at the same address

* = $0810
start:
    sei
    lda #11
    sta $d020
    lda #6                      // blue, green, purple, gray: four backgrounds
    sta $d021
    lda #5
    sta $d022
    lda #4
    sta $d023
    lda #12
    sta $d024
    lda #$18                    // screen $0400, characters and bitmap $2000
    sta $d018
    ldx #39
fill:
    ldy cells,x
    lda colors,x
    .for (var r = 0; r < 25; r++) sta $d800 + r*40,x
    tya
    .for (var r = 0; r < 25; r++) sta SCREEN + r*40,x
    dex
    bmi frame
    jmp fill

frame:
    ldx #0
band:
    lda lines,x                 // the line above the band
    ldy control1,x
!:  cmp $d012
    bne !-
    lda control2,x
    pha
    pla
    jsr wait                    // the writes land in the border at the right
    sty $d011
    sta $d016
    inx
    cpx #9
    bne band
finished:                       //! pal: line=243 hits>=500
                                //! image: pal=d30785dc2a5963be
                                //! picture: images/screen-modes.png
                                //! zoom: images/screen-modes-0.png from=images/screen-modes.png area=144,35,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-1.png from=images/screen-modes.png area=144,59,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-2.png from=images/screen-modes.png area=144,83,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-3.png from=images/screen-modes.png area=144,107,16,8 scale=12 grid=8x8
                                //! zoom: images/screen-modes-4.png from=images/screen-modes.png area=144,131,16,8 scale=12 grid=8x8
    jmp frame

wait:
    pha
    pla
    pha
    pla
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rts

// Bands 0-7: bit 2 = ECM, bit 1 = BMM, bit 0 = MCM. Entry 8 ends the last band.
lines:    .fill 9, 50 + i*24
control1: .fill 8, $1b | ((i >> 2) & 1) << 6 | ((i >> 1) & 1) << 5
          .byte $1b
control2: .fill 8, $08 | (i & 1) << 4
          .byte $08
cells:    .fill 40, List().add($25, $78, $a3, $f9).get(floor(i / 10))
colors:   .fill 40, mod(floor(i / 5), 2) == 0 ? 1 : 10

* = DATA
.fill 8000, List().add(%00011011, %00011011, %00011011, %00011011, %11110000, %11110000, %10101010, %00000000).get(i & 7)
```

## constraints
- Writes to `$D011` MUST keep the other bits: bit 4 display on, bit 3 for 25 rows, bits 0–2 vertical scroll. In `$D016`, bit 3 is 40 columns and bits 0–2 horizontal scroll.
- To change mode in the middle of the screen, write in the border at the right. A write some cycles earlier changes the end of the line.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the eight modes: 0 wrong pixels of 104,448. The test locks it.
- The same comparison with 6 to 10 `NOP`s in `wait` gave no wrong pixels either. 5 and 12 did.
- The test was seen to fail on a copy with one color changed.

## links
- set a pixel, and where its byte is: [plot.md](plot.md)
- two modes on one screen: [../irq/screen-split.md](../irq/screen-split.md)
- VIC-II hub: [../vic/INDEX.md](../vic/INDEX.md)
- modes made with timing: [unofficial-modes.md](unofficial-modes.md)
- ECM: [../display-modes/ecm.md](../display-modes/ecm.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)
- colors: [../colors/palette.md](../colors/palette.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
