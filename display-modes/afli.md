---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Hires FLI: two new colors in every 8 x 1 pixels, with tested code."
keywords: [AFLI, advanced FLI, hires FLI, HFLI, AFL, per-line color]
---

## facts
- AFLI is FLI with a **hires** bitmap: 1 bit per pixel instead of 2. The program is the one in [fli.md](fli.md) with one changed value, `$D016` = `$08` instead of `$18`.
- Every group of 8 × 1 pixels has two free colors, both from the screen matrix of that line: `1` pixels take the high nibble, `0` pixels the low.
- Color RAM and `$D021` are not used.
- The usable width is 296 pixels: the FLI bug takes the first three columns. Both pixel values are light gray there.

| mode | pixel width | colors in 8 × 1 pixels | from |
|---|---|---:|---|
| hires bitmap | 1 | 2, the same in all 8 lines | one screen matrix |
| **AFLI** | 1 | 2 | eight screen matrices |
| FLI | 2 | 4, two of them new on each line | eight matrices, color RAM, `$D021` |

## pictures
![Narrow color stripes that change on every line, gray at the left](../images/afli.png)

Columns 2–5 of the first two rows, ten times larger. Each cell is split in the middle: left half `1` pixels, right half `0` pixels.

![One gray column, then cells with two colors on every line](../images/afli-zoom.png)

Column 3 in the first row. All eight lines have the bitmap byte `%11110000`:

| line | matrix | byte | `1` pixels | `0` pixels |
|---:|---|---|---|---|
| 0 | `$4000` | `$3B` | ![cyan](../images/color-3.png) cyan | ![dark gray](../images/color-b.png) dark gray |
| 1 | `$4400` | `$4C` | ![purple](../images/color-4.png) purple | ![medium gray](../images/color-c.png) medium gray |
| 2 | `$4800` | `$5D` | ![green](../images/color-5.png) green | ![light green](../images/color-d.png) light green |
| 3 | `$4C00` | `$6E` | ![blue](../images/color-6.png) blue | ![light blue](../images/color-e.png) light blue |
| 4 | `$5000` | `$7F` | ![yellow](../images/color-7.png) yellow | ![light gray](../images/color-f.png) light gray |
| 5 | `$5400` | `$80` | ![orange](../images/color-8.png) orange | ![black](../images/color-0.png) black |
| 6 | `$5800` | `$91` | ![brown](../images/color-9.png) brown | ![white](../images/color-1.png) white |
| 7 | `$5C00` | `$A2` | ![light red](../images/color-a.png) light red | ![red](../images/color-2.png) red |

## lookup — file of AFLI-Editor (`.afl`)
| offset, with the 2-byte load address | size | content |
|---|---:|---|
| `$0002` | 8 × 1024 | screen matrices for line 0–7 of the cells |
| `$2002` | 8000 | bitmap |

## constraints
- All timing rules of [fli.md](fli.md) apply: same loop, same start cycle, no sprites on these lines.

## examples
```kickass
// AFLI, hires bitmap: a new screen matrix on every raster line (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 43                   // measured: 42, 43 and 44 give a correct picture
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
    lda #$08                        // hires
    sta $d016
    lda #$3c                        // bitmap on; YSCROLL 4 keeps line 51 free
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
    wait(200 + DELAY)
    ldx #0
line:                               // 23 cycles: all a bad line leaves over
    lda d018,x
    sta $d018
    lda d011,x
    sta $d011
    inx
    cpx #200
    bne line
    lda #$3c
    sta $d011
frameend:                       //! pal: line=249 hits>=200
                                //! image: pal=c148b7ba83cfbb68
                                //! picture: images/afli.png
                                //! zoom: images/afli-zoom.png from=images/afli.png area=48,35,32,16 scale=10 grid=8x8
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

    .align $100
d018:   .fill 200, (mod(i, 8) << 4) | $08
    .align $100
d011:   .fill 200, $38 | mod(FIRST + i, 8)

// Test picture: in line k of a cell the left half (1 bits) is color (column + row + k) & 15,
// and the right half (0 bits) is 8 more. Both nibbles come from matrix k.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .for (var i = 0; i < 1000; i++) {
        .var c = mod(mod(i, 40) + floor(i / 40) + k, 16)
        .byte c << 4 | mod(c + 8, 16)
    }
}
* = $6000
    .fill 8000, %11110000
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: no wrong pixel in lines 1–199. On line 0 the gray area is one column wide, as in [fli.md](fli.md).
- The test was seen to fail on a copy with `DELAY` = 40.

## links
- multicolor version and the timing: [fli.md](fli.md)
- two AFLI pictures in turn: [eci.md](eci.md)
- editors: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeAfl` and `DecodeC64HiresFrame` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
