---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Half Char Bitmap: four new colors in every 4 x 4 pixels, also from color RAM; tested code."
keywords: [HCB, half char bitmap, color RAM per half row, 4x4 colors, forced bad line]
---

## facts
- HCB is a multicolor bitmap where each character row is split in two halves of four lines. Each half has its own screen matrix and its own background color.
- The upper half has its normal bad line. The lower half gets an extra one: the program writes YSCROLL 7 to `$D011` on line 4, after cycle 14.
- **All of color RAM can be changed too.** The VIC-II reads color RAM on bad lines only, so the program has the three other lines for writing. 37 `STA` and at most 16 `LDA #` take 180 cycles.
- With that, every block of 4 × 4 multicolor pixels has four new colors. The background is shared by the whole width.
- FLI changes colors more often, but only two of them. HCB changes all four and needs 2 matrices instead of 8.

| | colors change every | new colors at each change |
|---|---|---|
| multicolor bitmap | 8 lines | `01`, `10`, `11` |
| **HCB, the example** | 4 lines | `01`, `10`, `11`, `00` |
| FLI | 1 line | `01`, `10` |

## pictures
![Diagonal color stripes in small blocks](../images/hcb.png)

Columns 2–5 of the first two rows, ten times larger:

![One column with gray in the lower half, then cells where all colors change in the middle](../images/hcb-zoom.png)

Column 3 in the first row. All eight lines have the bitmap byte `%01101100`:

| lines | `01` | `10` | `11` | `00` |
|---|---|---|---|---|
| 0–3 | ![cyan](../images/color-3.png) cyan | ![yellow](../images/color-7.png) yellow | ![dark gray](../images/color-b.png) dark gray | ![black](../images/color-0.png) black |
| 4–7 | ![purple](../images/color-4.png) purple | ![orange](../images/color-8.png) orange | ![medium gray](../images/color-c.png) medium gray | ![white](../images/color-1.png) white |
| from | matrix, high nibble | matrix, low nibble | color RAM | `$D021` |

## lookup — one character row
| line of the row | what happens |
|---|---|
| 0 | normal bad line: matrix 0 and color RAM are read |
| 0–3 | color RAM gets the colors for the lower half |
| 3, right border | `$D018` = `$18`, new `$D021` |
| 4, after cycle 14 | `$D011` = `$3F`: extra bad line, matrix 1 and color RAM are read |
| 4–7 | `$D011` = `$3B`; color RAM gets the colors for the next row |
| 7, right border | `$D018` = `$08`, new `$D021` |

## lookup — file of the HCB editor, 12,148 bytes
| offset, with the 2-byte load address | size | content |
|---|---:|---|
| `$0802` | 1024 | matrix for lines 0–3 |
| `$0C02` | 1024 | matrix for lines 4–7 |
| `$1002` | 8000 | bitmap |
| `$2F42` | 50 | background colors |

RECOIL does not use the 2,048 bytes before the matrices, and takes pair `11` from the same nibble as `10`.

## constraints
- The usable width is 296 hires pixels: the extra bad line has the FLI bug in the first three columns. Only the lower halves are hit.
- 40 columns of color RAM would take 192 cycles, and there is no room for that.
- The code for a picture is written out by the assembler, about 8 KB. It takes all CPU time while the picture is drawn.

## examples
```kickass
// HCB: new screen, color RAM and background every four raster lines (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 69
.const PAD   = 13
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first FLI line

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d021
    lda #$18                        // multicolor
    sta $d016
    lda #$3b                        // bitmap on; YSCROLL 3: line 51 is a normal bad line
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $3000,x
    jmp main
count:  .byte 0
nmi:
    rti

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=47 cycle=3 hits>=200
    HalfColors(0)                   // color RAM for the first half row
    lda #$08
    sta $d018
    lda #bgcolor(0)
    sta $d021
    wait(DELAY)                     // to line 51, just before its bad line
rows:                           //! pal: line=51 cycle=55 hits>=200
    .for (var r = 0; r < 25; r++) {
        // first line of the row: a normal bad line has just read the colors
        HalfColors(r*2 + 1)         // 180 cycles
        lda #$18
        sta $d018
        lda #bgcolor(r*2 + 1)
        sta $d021                   // in the border, just before line 4 of the row
        wait(PAD)
        lda #$3f                    // bad line again, after cycle 14: screen 2, same bitmap row
        sta $d011
        lda #$3b                    // line 0 of the next row gets its normal bad line
        sta $d011
        .if (r < 24) {
            HalfColors(r*2 + 2)
            lda #$08
            sta $d018
            lda #bgcolor(r*2 + 2)
            sta $d021
            wait(12)
        }
    }
    wait(180)
    lda #0
    sta $d021
frameend:                       //! pal: line=250 hits>=200
                                //! image: pal=2b3e316ce986da76
                                //! picture: images/hcb.png
                                //! zoom: images/hcb-zoom.png from=images/hcb.png area=48,35,32,16 scale=10 grid=8x8
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti

// Test picture. h is the half row, 0-49, and c the column.
.function color01(h, c) { .return mod(c + h, 16) }
.function color10(h, c) { .return mod(c + h + 4, 16) }
.function color11(h, c) { .return mod(c + h + 8, 16) }     // color RAM
.function bgcolor(h)    { .return mod(h, 16) }

// Writes the 37 colors of half row h to color RAM: one LDA per color, 180 cycles.
.macro HalfColors(h) {
    .var used = 0
    .for (var v = 0; v < 16; v++) {
        .var first = true
        .for (var c = 3; c < 40; c++) .if (color11(h, c) == v) {
            .if (first) { lda #v }
            .if (first) .eval used++
            .eval first = false
            sta $d800 + floor(h / 2)*40 + c
        }
    }
    wait((16 - used)*2)
}

.for (var s = 0; s < 2; s++) {
    * = $4000 + s*$400
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) {
        .byte color01(r*2 + s, c) << 4 | color10(r*2 + s, c)
    }
}
* = $6000
    .fill 8000, %01101100
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: no wrong pixel in columns 3–39 in all 200 lines.
- The test was seen to fail on a copy with `PAD` = 15.

## links
- new colors on every line: [fli.md](fli.md)
- color of the bug area: [fli-background.md](fli-background.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeHcb` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
