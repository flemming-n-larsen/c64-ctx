---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "ECI: two hires FLI pictures in turn, four mixed colors per 8 x 1 pixels, with tested code."
keywords: [ECI, IAFLI, AIFLI, hires FLI interlace, two-frame hires, flicker]
---

## facts
- ECI shows two [AFLI](afli.md) pictures (hires FLI) in turn, one per frame. Each has its own bitmap and its own eight screen matrices.
- Each picture has two free colors per 8 × 1 pixels. Together a group can show four mixes, because every pixel picks one color from each picture.
- There is no shift between the pictures: a hires pixel is already the smallest step.
- The only extra work compared with AFLI is one change of `$DD00` per frame.

| pixel in A | pixel in B | seen |
|---|---|---|
| `1` | `1` | A high nibble + B high nibble |
| `1` | `0` | A high + B low |
| `0` | `1` | A low + B high |
| `0` | `0` | A low + B low |

## pictures
| frame A | frame B | mean of both |
|---|---|---|
| ![Vertical stripes](../images/eci-1.png) | ![Fine horizontal lines](../images/eci-2.png) | ![Mixed colors](../images/eci-eye.png) |

Columns 9 and 10 of the first row, twelve times larger. A has the bitmap byte `%11110000` and B `%11001100`, so every line of a cell shows all four mixes:

| frame A | frame B | mean of both |
|---|---|---|
| ![Two halves with one color each](../images/eci-zoom-1.png) | ![Two colors in turn, new on every line](../images/eci-zoom-2.png) | ![Four mixed colors on every line](../images/eci-zoom-eye.png) |

Column 9, line 0:

| pixels | A | B |
|---|---|---|
| 0–1 | ![green](../images/color-5.png) green | ![black](../images/color-0.png) black |
| 2–3 | ![green](../images/color-5.png) green | ![orange](../images/color-8.png) orange |
| 4–5 | ![light green](../images/color-d.png) light green | ![black](../images/color-0.png) black |
| 6–7 | ![light green](../images/color-d.png) light green | ![orange](../images/color-8.png) orange |

## lookup — file of ECI Graphic Editor, 32,770 bytes
| offset, with the 2-byte load address | size | content |
|---|---:|---|
| `$0002` | 8000 | bitmap A |
| `$2002` | 8 × 1024 | matrices A |
| `$4002` | 8000 | bitmap B |
| `$6002` | 8 × 1024 | matrices B |

## constraints
- The usable width is 296 pixels, because of the FLI bug.
- Timing and flicker are those of [fli.md](fli.md) and [ifli.md](ifli.md).

## examples
```kickass
// ECI: two AFLI pictures (hires FLI), one per frame (PAL).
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
irq1:                           //! pal: line=45 hits>=200
                                //! image: pal=efb84f65a08dd345,748bcc95ed06bb8b
                                //! picture: images/eci-1.png frame=1
                                //! picture: images/eci-2.png frame=2
                                //! blend: images/eci-eye.png from=images/eci-1.png,images/eci-2.png
                                //! zoom: images/eci-zoom-1.png from=images/eci-1.png area=104,35,16,8 scale=12 grid=1x1
                                //! zoom: images/eci-zoom-2.png from=images/eci-2.png area=104,35,16,8 scale=12 grid=1x1
                                //! zoom: images/eci-zoom-eye.png from=images/eci-eye.png area=104,35,16,8 scale=12 grid=1x1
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
    lda $dd00                       // other bank
    eor #%00000010                  // bank $4000 <-> $c000
    sta $dd00
    wait(190 + DELAY)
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

// Two pictures, each with two colors per 8 x 1 pixels.
// Pixels:  1111 0000 in frame A and 1100 1100 in frame B, so every line of a cell shows four mixes.
.for (var f = 0; f < 2; f++) {
    .var bank = f == 0 ? $4000 : $c000
    .for (var k = 0; k < 8; k++) {
        * = bank + k*$400
        .for (var i = 0; i < 1000; i++) {
            .var c = mod(mod(i, 40) + 12, 16)                       // column 4 is color 0
            .var l = mod(floor(i / 40) * 8 + k, 16)
            .byte f == 0 ? c << 4 | mod(c + 8, 16) : l << 4 | mod(l + 8, 16)
        }
    }
    * = bank + $2000
    .fill 8000, f == 0 ? %11110000 : %11001100
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Both frames were compared with a separate model: no wrong pixel in lines 1–199. Line 0 has the difference described in [fli.md](fli.md).
- The test was seen to fail on a copy that never changes the bank.

## links
- one frame: [afli.md](afli.md)
- multicolor version: [ifli.md](ifli.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeEci` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
