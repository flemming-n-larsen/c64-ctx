---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "FLI with a new background color on every line: three free colors per line, with tested code."
keywords: [FLI background, FLI bars, FED, Gunpaint, Flash FLI, FLI bug color, D021 per line]
---

## facts
- FLI leaves 23 cycles per line. Three writes with ready values take 18: `LDA #` and `STA` for `$D021`, `$D018` and `$D011`. So the background can change on every line too, and 5 cycles are left.
- There is no time for a loop or a table. The code is written out for all 200 lines: 200 × 15 bytes and the padding.
- Pair `00` then has a new color on every line, the same in the whole width. `01` and `10` have new colors in every cell and line, and `11` stays for a whole cell.
- After raster line 247 there are no bad lines. The last three lines need 40 cycles more of waiting, or the colors come too early.

## facts — color of the FLI bug
In the first three columns the VIC-II does not get its data from memory. Pairs `01` and `10` are light gray, 15. Pair `11` takes the **low nibble of the opcode after `STA $D011`**:

| next instruction | opcode | color of pair `11` |
|---|---|---|
| `BIT $00` (the example) | `$24` | ![purple](../images/color-4.png) purple |
| `NOP` | `$EA` | ![light red](../images/color-a.png) light red |
| `INX` | `$E8` | ![orange](../images/color-8.png) orange |
| `LDA $02` | `$A5` | ![green](../images/color-5.png) green |
| `LDA #` ([hcb.md](hcb.md)) | `$A9` | ![brown](../images/color-9.png) brown |

So the bug area has three usable colors on each line: light gray, the background, and one chosen by an instruction.

## pictures
![Color stripes, and thin lines in all colors between them](../images/fli-background.png)

Columns 2–4 of the first two rows, ten times larger. Every cell has the pairs `01`, `10`, `11`, `00`:

![Gray cell, then two cells with four stripes each](../images/fli-background-zoom.png)

Column 3 in the first row:

| line | `01` | `10` | `11` | `00` |
|---:|---|---|---|---|
| 0 | ![cyan](../images/color-3.png) cyan | ![dark gray](../images/color-b.png) dark gray | ![green](../images/color-5.png) green | ![black](../images/color-0.png) black |
| 1 | ![purple](../images/color-4.png) purple | ![medium gray](../images/color-c.png) medium gray | ![green](../images/color-5.png) green | ![white](../images/color-1.png) white |
| 2 | ![green](../images/color-5.png) green | ![light green](../images/color-d.png) light green | ![green](../images/color-5.png) green | ![red](../images/color-2.png) red |
| from | matrix of the line, high | matrix of the line, low | color RAM | `$D021` of the line |

## lookup — formats that do this
| format | frames | background colors |
|---|---:|---|
| FLI Editor bars, `.fed`, 17,665 bytes | 1 | 200 at offset `$08` |
| Flash FLI, `.ffli`, 26,115 bytes | 2, with one bitmap | 200 at `$03`, 200 at `$6503` |
| Gunpaint, `.gun` | 2 | see [ifli.md](ifli.md) |

## examples
```kickass
// FLI with a new background color on every raster line too (PAL).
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
    ldx #0                          // color RAM: green
    lda #5
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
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
    .for (var i = 0; i < 200; i++) {    // 23 cycles per line, unrolled
        lda #mod(i, 16)                 // the picture's own background for this line
        sta $d021
        lda #mod(i, 8) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + i, 8)
        sta $d011
        wait(FIRST + i < 248 ? 5 : 45)  // no bad line after line 247: wait those 40 cycles
    }
    lda #0
    sta $d021
    lda #$3c
    sta $d011
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=64e79a2b33b81ec5
                                //! picture: images/fli-background.png
                                //! zoom: images/fli-background-zoom.png from=images/fli-background.png area=48,35,24,16 scale=10 grid=8x8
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

// Test picture: pairs 01, 10, 11, 00 in every cell. In line k, 01 and 10 come from matrix k,
// 11 from color RAM (the same in all lines) and 00 from the background of the line.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .fill 1000, mod(mod(i, 40) + k, 16) << 4 | mod(mod(i, 40) + k + 8, 16)
}
* = $6000
    .fill 8000, %01101100
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: no wrong pixel from column 3 on. The four other rows of the opcode table were run by changing that instruction.
- The test was seen to fail on a copy with `DELAY` = 48.

## links
- how FLI works: [fli.md](fli.md)
- new background every four lines: [hcb.md](hcb.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeFed`, `DecodeFfli`, `DecodeGun` — MIT
