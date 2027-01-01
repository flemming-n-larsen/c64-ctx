---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Flexible Line Interpretation: new bitmap colors on every raster line, with tested code."
keywords: [FLI, flexible line interpretation, FLI bug, forced bad line, 23-cycle loop, per-line color]
---

## facts
- In a normal bitmap the VIC-II reads the colors in screen RAM once per character row, on a bad line. FLI makes every raster line a bad line, so the colors are read again on every line.
- A line is a bad line when the lowest three bits of the raster line equal YSCROLL (`$D011` bits 0–2). FLI writes the matching YSCROLL on every line.
- FLI also writes `$D018` on every line, to select one of eight screen matrices. Line `k` of every character row takes its colors from matrix `k`.
- In multicolor mode, bit pairs `01` and `10` then get new colors for each 4 × 1 pixel group. Color RAM (`11`) cannot change per line: there is no time to rewrite it.
- A PAL line has 63 cycles and a bad line takes 40, so 23 are left. The loop in the example uses exactly 23.

## facts — limits seen in the picture
| area | what the example shows |
|---|---|
| columns 3–39, lines 0–196 | Correct colors on every line |
| columns 0–2 (24 pixels) | Light gray for bit pair `01`, whatever the matrices hold. This is the FLI bug. |
| columns 0–2 on line 0 | Depends on the start cycle: `DELAY` 42 gives no gray column, 43 one, 44 two |
| lines 197–199 | Repeat the colors of line 196: raster lines 248–250 are past the last possible bad line, 247 |

- The matrix value seen in columns 0–2 is `$FF`. Bit pair `11` gets its color there from the next opcode; see [fli-background.md](fli-background.md).
- Give those three columns a fixed look, or cover them.

## pictures
![Colored stripes that change on every line, with a gray strip at the left](../images/fli.png)

The top left corner, ten times larger: six characters wide and two high. The gray lines are the character borders.

![Three gray characters, then characters with a new color on each line](../images/fli-zoom.png)

Column 8 in the first character row shows how it works. All eight lines have the same bitmap data, and the color comes from another matrix on each line:

| line in character row | screen matrix | `$D018` | color |
|---:|---|---|---|
| 0 | `$4000` | `$08` | ![orange](../images/color-8.png) 8 |
| 1 | `$4400` | `$18` | ![brown](../images/color-9.png) 9 |
| 2 | `$4800` | `$28` | ![light red](../images/color-a.png) 10 |
| 3 | `$4C00` | `$38` | ![dark gray](../images/color-b.png) 11 |
| 4 | `$5000` | `$48` | ![medium gray](../images/color-c.png) 12 |
| 5 | `$5400` | `$58` | ![light green](../images/color-d.png) 13 |
| 6 | `$5800` | `$68` | ![light blue](../images/color-e.png) 14 |
| 7 | `$5C00` | `$78` | ![light gray](../images/color-f.png) 15 |

## lookup
| part | size | address in the example (VIC bank `$4000`) |
|---|---|---|
| screen matrices 0–7 | 8 × 1000 bytes | `$4000`, `$4400`, … `$5C00` |
| bitmap | 8000 bytes | `$6000` |
| color RAM | 1000 bytes | `$D800` |

| line in character row | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| `$D018` | `$08` | `$18` | `$28` | `$38` | `$48` | `$58` | `$68` | `$78` |

## sequence
1. Put the eight matrices and the bitmap in one VIC bank. Bank 1 or 3 is easiest: banks 0 and 2 show the character ROM at offset `$1000`, where matrix 4 belongs.
2. Set bitmap mode with a YSCROLL that does not match the line before the picture, so no early bad line starts.
3. Get a stable raster; see [../irq/stable-timing.md](../irq/stable-timing.md).
4. Wait so the first `$D018` and `$D011` writes land right for line 51.
5. Run the 23-cycle loop for 200 lines.
6. Restore `$D011` after the last line.

## constraints
- The loop MUST start on the same cycle in every frame. In the example 3 start positions work (`DELAY` 42–44); others give wrong colors.
- The table reads (`lda d018,x`) MUST NOT cross a page, or they take one more cycle.
- Sprites on FLI lines take cycles the loop does not have.
- The processor does nothing else while the picture is drawn: in the example from line 47 to 249, of 312.

## examples
The test picture gives every cell and line its own expected color: `(column + row + line in row) and 15`.

```kickass
// FLI, multicolor bitmap: a new screen matrix on every raster line (PAL).
//! run: cycles=9000000
BasicUpstart2(start)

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
stable:                             //! pal: line=47 cycle=3 hits>=200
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
frameend:                           //! pal: line=249 hits>=200
                                    //! image: pal=113c14b1086237f4
                                    //! picture: images/fli.png
                                    //! zoom: images/fli-zoom.png from=images/fli.png area=32,35,48,16 scale=10 grid=8x8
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

// Test picture: line k of every cell takes its color from screen matrix k.
// Expected color at (column, line) = (column + row + k) & 15.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .fill 1000, mod(mod(i, 40) + floor(i / 40) + k, 16) << 4
}
* = $6000
    .fill 8000, %01010101
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. `cycle=` shows that the raster is stable, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the picture was locked, it was compared with a separate model, using colors read from an ordinary text screen: 0 wrong pixels in lines 0–196, including the gray columns.
- `DELAY` 41 to 45 were run the same way: 42–44 are correct in lines 1–196, 41 and 45 are not. The test repeats only 43.
- The test was seen to fail on a copy with `DELAY` = 40.

## links
- bad lines that start earlier, without the FLI bug: [../effects/fpp.md](../effects/fpp.md)
- two frames of FLI: [ifli.md](ifli.md)
- hires version: [afli.md](afli.md)
- FLI with sprites under it: [ufli.md](ufli.md), [nufli.md](nufli.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- editors that save FLI pictures: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 4](http://www.ffd2.com/fridge/chacking/c=hacking4.txt), "FLI - more color to the screen"
- codebase64.net: [FLI](https://codebase64.net/doku.php?id=base:fli) — CC BY-NC-SA 4.0
