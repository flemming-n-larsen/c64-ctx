---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Interlaced FLI: two FLI pictures in turn, shifted one hires pixel, with tested code."
keywords: [IFLI, interlaced FLI, Gunpaint, Funpaint, Pixel Perfect, flicker, color mixing]
---

## facts
- IFLI shows two complete FLI pictures in turn, one per frame. Each has its own bitmap and its own eight screen matrices.
- The second picture is moved one hires pixel to the right with XSCROLL. Multicolor pixels are two hires pixels wide, so the two pictures together give steps of one hires pixel.
- The eye mixes the two colors of each pixel. 16 colors give 136 mixes: 120 pairs and the 16 plain colors.
- Color RAM is shared: there is only one, and no time to rewrite it. A `11` pixel has the same color in both pictures.
- Each picture is shown 25 times a second on PAL. The larger the difference in brightness between the two colors, the more it flickers; see [../colors/luma-clusters.md](../colors/luma-clusters.md).

| changes | value in frame A | value in frame B |
|---|---|---|
| on every line, as in FLI | `$D018`, `$D011` | the same values |
| on every frame: VIC bank, `$DD00` bits 0–1 | `10`: `$4000` | `00`: `$C000` |
| on every frame: XSCROLL, `$D016` bits 0–2 | 0 | 1 |

## pictures
Frame A has one color per column, frame B one per line. Together 16 lines show all pairs of colors.

| frame A | frame B | mean of both |
|---|---|---|
| ![Vertical stripes](../images/ifli-1.png) | ![Horizontal lines](../images/ifli-2.png) | ![All color mixes](../images/ifli-eye.png) |

Columns 9 and 10 of the first row, twelve times larger. The last two pixels of each cell are black, and that gap shows the shift:

| frame A | frame B | mean of both |
|---|---|---|
| ![A black gap of two pixels](../images/ifli-zoom-1.png) | ![The gap one pixel further right](../images/ifli-zoom-2.png) | ![Only one pixel is quite black, with a mixed pixel on both sides](../images/ifli-zoom-eye.png) |

| pixels in a cell | frame A | frame B | seen |
|---|---|---|---|
| 1–5 | picture A | picture B | mix |
| 6 | black | picture B | half as bright |
| 7 | black | black | black |
| 0 of the next cell | picture A | black | half as bright |

## lookup — memory
| part | frame A | frame B |
|---|---|---|
| screen matrices 0–7 | `$4000`–`$5FFF` | `$C000`–`$DFFF` |
| bitmap | `$6000` | `$E000` |
| color RAM, shared | `$D800` | `$D800` |

## lookup — files, unpacked
Offsets include the load address or header.

| part | Pixel Perfect, 33,602 bytes | Gunpaint, 33,602 or 33,603 | Funpaint II, 33,694 |
|---|---|---|---|
| matrices A | `$0402` | `$0002` | `$0012` |
| bitmap A | `$2402` | `$2002` | `$2012` |
| color RAM | `$0002` | `$4002` | `$4012` |
| matrices B | `$4402` | `$4402` | `$43FA` |
| bitmap B | `$6402` | `$6402` | `$63FA` |
| background | one, `$4381` | one per line, `$3F51` and `$47EA` | black |

Gunpaint changes `$D021` on every line; [fli-background.md](fli-background.md) shows how.

## constraints
- Matrices B lie under the I/O area, `$D000`–`$DFFF`. The VIC-II reads the RAM there, but the CPU must switch I/O off to write it.
- Change bank and XSCROLL before the picture starts. The example does it on line 47.
- The other timing rules are those of [fli.md](fli.md).

## examples
```kickass
// IFLI: two FLI pictures, one per frame, the second one hires pixel to the right (PAL).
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
    lda #$18                        // multicolor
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
irq1:                           //! pal: line=45 hits>=200
                                //! image: pal=78eb7d5e05a4b1c5,b143fb5c15013ec9
                                //! picture: images/ifli-1.png frame=1
                                //! picture: images/ifli-2.png frame=2
                                //! blend: images/ifli-eye.png from=images/ifli-1.png,images/ifli-2.png
                                //! zoom: images/ifli-zoom-1.png from=images/ifli-1.png area=104,35,16,8 scale=12 grid=1x1
                                //! zoom: images/ifli-zoom-2.png from=images/ifli-2.png area=104,35,16,8 scale=12 grid=1x1
                                //! zoom: images/ifli-zoom-eye.png from=images/ifli-eye.png area=104,35,16,8 scale=12 grid=1x1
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
    lda $dd00                       // other bank, other pixel shift
    eor #%00000010                  // bank $4000 <-> $c000
    sta $dd00
    lda $d016
    eor #%00000001                  // XSCROLL 0 <-> 1
    sta $d016
    wait(180 + DELAY)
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
frameend:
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

// Two pictures. Frame A: color = column. Frame B: color = line, so 16 lines hold all 256 mixes.
// The last pixel pair of every character is black: this shows the shift.
.function colA(i, k) { .return mod(mod(i, 40) + 12, 16) }          // column 4 is color 0
.function colB(i, k) { .return mod(floor(i / 40) * 8 + k, 16) }
.for (var f = 0; f < 2; f++) {
    .var bank = f == 0 ? $4000 : $c000
    .for (var k = 0; k < 8; k++) {
        * = bank + k*$400
        .fill 1000, (f == 0 ? colA(i, k) : colB(i, k)) << 4
    }
    * = bank + $2000
    .fill 8000, %01010100
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Both frames were compared with a separate model: no wrong pixel in lines 1–199, including the gray FLI bug area. Line 0 has the difference described in [fli.md](fli.md).
- The test was seen to fail on a copy without the XSCROLL change.

## links
- one frame: [fli.md](fli.md)
- hires version: [eci.md](eci.md)
- the same idea without FLI, and almost no CPU time: [interlace.md](interlace.md)
- editors: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeIfli`, `DecodeGun`, `DecodeC64Fun`, `DecodePp` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
