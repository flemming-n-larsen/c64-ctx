---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Plasma with blocks of 4 x 1 pixels in 16 colors, 50 pictures per second, with FPP."
keywords: [plasma, FLI plasma, FPP, color plasma, sine sum, D018, DD00]
---

## facts
- A plasma is a wave to the side plus a wave up and down. The two waves are shared between two parts of the program, so nearly nothing is calculated for each block.
- **Up and down:** 16 color matrices hold the same wave to the side, each one step brighter than the one before. On every raster line, a table chooses the matrix.
- **To the side:** once per frame, the first 40 bytes of the 16 matrices are written again with a new wave. That is 640 bytes for 6720 blocks.
- One byte holds two colors, for two blocks of 4 pixels. The bitmap is the same `%01011010` everywhere, and only its first line is used.
- Every line is a bad line that starts before cycle 12, so the VIC-II begins the same row again. See [fpp.md](fpp.md).
- One byte serves two registers: bits 4–7 choose the matrix in `$D018`, and bits 0–1 choose the bank in `$DD00`. `$DD02` is set to 3, so the other bits reach nothing outside the chip.

## lookup
| event | raster line (PAL) |
|---|---:|
| first line of the plasma | 51 |
| last line | 218 |
| calculation finished | 39–40 in the next frame |

| loop, per line | cycles |
|---|---:|
| matrix and bank | 12 |
| `$D011` | 6 |
| free | 2 |

## pictures
| one moment | 41 frames later |
|---|---|
| ![Waves in yellow, orange, brown and blue, made of small blocks](../images/line-plasma-1.png) | ![The waves in another shape](../images/line-plasma-2.png) |

## examples
The program is complete.

```kickass
// Plasma with a new color on every raster line and every 4 pixels, 50 pictures per second (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const FIRST = 51
.const COUNT = 168                      // lines on the screen
.const DELAY = 27                       // the first STA to $D011 must be done before cycle 14 of line 51
.const LEVELS = 16                      // 8 color matrices in each of VIC bank 1 and 3
.const phase_x = $f7
.const phase_y = $f8

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}
.function matrix(level) .return (level < 8 ? $4000 : $c000) + (level & 7) * $400
// the same byte goes to $D018 (bits 4-7: matrix, bit 3: bitmap) and to $DD00 (bits 0-1: bank)
.function which_matrix(level) .return ((level & 7) << 4) | 8 | (level < 8 ? 2 : 0)

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$03                            // the other bits of $DD00 go nowhere now
    sta $dd02
    lda #0
    sta $d020
    sta $d021
    lda #$18                            // multicolor
    sta $d016
    lda #$3c                            // bitmap; YSCROLL 4 keeps line 51 free
    sta $d011
    lda #FIRST - 1
    sta $d012
    lda #1
    sta $d01a
    sta $fd
    lda #$34                            // RAM everywhere
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #0                              // the first line of the bitmap: two blocks in each byte
!:  lda #%01011010
    sta $6000,x
    sta $6040,x
    sta $e000,x
    sta $e040,x
    inx
    bne !-
    jsr calculate
    lda #$35
    sta $01
    asl $d019
    cli
main:                                   // test load: instructions of 2 to 7 cycles in an irregular
    lda $fd                             // order, so the interrupt comes at every possible cycle
    asl
    bcc !+
    eor #$1d
!:  sta $fd
    and #3
    tax
!:  dex
    bpl !-
    inc $0400,x
    lda ($fe),y
    pha
    pla
    lsr $0500
    jmp main
nmi:
    rti

irq:                                    //! pal: line=50 cycle=9-15 hits>=200
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    wait(DELAY)
    .for (var i = 0; i < COUNT; i++) {  // 20 cycles: all a bad line leaves over
        lda which + i
        sta $d018
        sta $dd00
        lda #$38 | mod(FIRST + i, 8)    // a bad line: the colors are read again
        sta $d011
        nop
    }
    .fill 6, $ea                        // not before the last line is fetched
    lda #$7c                            // a forbidden mode: black until the next picture
    sta $d011
    asl $d019
shown:                                  //! pal: line=219 hits>=200
                                        //! picture: images/line-plasma-1.png cycles=9000000
                                        //! picture: images/line-plasma-2.png cycles=9800000
    lda #$34
    sta $01
    jsr calculate
    lda #$35
    sta $01
ready:                                  //! pal: line=39-40 hits>=200
    pla
    tay
    pla
    tax
    pla
    rti

calculate: {
    inc phase_x
    lda phase_y
    sec
    sbc #2
    sta phase_y
    sta down1
    clc
    adc #COUNT/2
    sta down2
    lda #>wave_y
    adc #0
    sta down2+1
    ldx #COUNT/2 - 1                    // which matrix each line shows
lines:
    lda down1: wave_y,x
    sta which,x
    lda down2: wave_y,x
    sta which + COUNT/2,x
    dex
    bpl lines
    lda phase_x                         // colors: the wave to the right + the number of the matrix
    sta right
    ldx #39
columns:
    ldy right: wave_x,x
    .for (var v = 0; v < LEVELS; v++) {
        lda color + v,y
        sta matrix(v),x
    }
    dex
    bpl columns
    rts
}
.align $100
which:  .fill COUNT, 0
.align $100
wave_y: .fill 768, which_matrix(round(7.5 + 4.5*sin(toRadians(i*360*2/256)) + 3*sin(toRadians(i*360*3/256 + 40))))
wave_x: .fill 512, round(28 + 18*sin(toRadians(i*360/256)) + 10*sin(toRadians(i*360*5/256)))
.align $100
.const ramp = List().add(0, 0, 6, 6, 11, 4, 14, 14, 3, 13, 1, 13, 3, 14, 14, 4, 11, 6, 6, 0, 0, 9, 2, 8, 10, 7, 1, 7, 10, 8, 2, 9)
color:  .fill 128, ramp.get(mod(floor(i/2), 32)) * 16 + ramp.get(mod(floor((i + 1)/2), 32))
```

## constraints
- The first store to `$D011` MUST end before cycle 13 of line 51, and the interrupt MUST come straight from `$FFFE`. One store later, the first one or two blocks of line 51 are wrong.
- Bank 0 and 2 cannot be used: the VIC-II sees the character ROM there instead of matrix 4 to 7.
- Writing under the I/O area needs `$01` = `$34`, and no interrupt may come then.
- `$DD02` = 3 cuts the disk drive off. Set it back to `$3F` before the next part is loaded.
- There are 16 steps up and down. More steps need more matrices, and the time for them is not there: 9 lines are left.
- The CPU does nothing else while the picture is drawn.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the waves and colors: 0 wrong pixels of 53,760 in 24 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with 8 lines less.

## links
- how the lines are chosen: [fpp.md](fpp.md)
- plasma in text mode, with the CPU time free: [plasma.md](plasma.md)
- palette for smooth steps: [../colors/luma-clusters.md](../colors/luma-clusters.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
