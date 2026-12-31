---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "A plot area of 128 x 128 pixels made of 256 characters; one plot in 29 cycles, tested."
keywords: [character matrix, 16x16 matrix, plot area, plot pixel, software bitmap, char bitmap]
---

## facts
- 16 × 16 different characters side by side work as a small bitmap of 128 × 128 pixels. It is normal text mode.
- The characters are numbered **down the columns**: 0–15, then 16–31 beside them. The 128 bytes of one column then follow each other from top to bottom.
- So Y is added directly. A bitmap has a jump of 312 bytes after every eighth line.
- One plot takes 29 cycles with three tables of 128 bytes.
- The area is 2 KB, a quarter of a bitmap: quick to clear, and double buffering needs one `$D018` write.
- The area can be anywhere on the screen, and it moves when the screen codes move.

## pictures
![Dotted curves in a square area, with a new color every two character rows](../images/char-matrix.png)

2048 plots. Each character cell can have its own color, here one color for two rows.

## lookup — address of a pixel
| part | value |
|---|---|
| byte | character set + (X / 8) × 128 + Y |
| bit | `$80` shifted right by X modulo 8 |
| character at column c, row r of the area | 16 × c + r |

## constraints
- All 256 characters are in use. Text beside the area needs another character set, changed by a raster interrupt.
- Cells outside the area show a character too. The example gives them the background color, so nothing is seen.
- X and Y must be 0–127. The routine does not check.
- One color per cell of 8 × 8 pixels, with a common background.

## examples
```kickass
// A plot area of 128 x 128 pixels made of 16 x 16 characters. The program measures the plot
// routine, then draws eight curves.
BasicUpstart2(start)
//! run: cycles=9000000

.const CHARS  = $3000                   // character set
.const LEFT   = 12                      // place on the screen
.const TOP    = 4
.const ptr    = $fb

.macro plot() {                         // sets pixel X, Y; both 0-127
    lda low,x
    sta ptr
    lda high,x
    sta ptr + 1
    lda (ptr),y
    ora mask,x
    sta (ptr),y
}

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0
    stx $d020
    stx $d021
!:  lda #0
    .for (var p = 0; p < 8; p++) sta CHARS + p*256,x
                                        // around the area: background color, because the
                                        // area uses all 256 characters
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    .for (var r = 0; r < 16; r++) {     // columns: 0-15 downwards, then 16-31, and so on
        ldx #15
    !:  lda first,x
        ora #r
        sta $0400 + (TOP + r)*40 + LEFT,x
        lda colors + r
        sta $d800 + (TOP + r)*40 + LEFT,x
        dex
        bpl !-
    }

    lda #$0b                            // display off: no bad lines while measuring
    sta $d011
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    ldx #5
    ldy #5
    lda #$ff
    sta $dc04
    sta $dc05
    lda #%00011001                      // start timer A, once
    sta $dc0e
    lda $dc04                           // time for nothing
    sta empty
    lda #%00011001
    sta $dc0e
    plot()
    lda $dc04
    sta full
    lda empty
    sec
    sbc full
    cmp #29                             // cycles for one plot
    beq right
wrong:
    inc $d020
    jmp wrong
right:                          //! pal: line=1 hits>=1
    lda #0
    sta CHARS + 5
    lda #$1b
    sta $d011
    lda #$1c                            // character set at $3000
    sta $d018

curves:                                 // x = sin(3t), y = sin(2t + phase)
    ldx xpos
    lda sine,x
    pha
    ldx ypos
    lda sine,x
    tay
    pla
    tax
    plot()
    lda xpos
    clc
    adc #3
    sta xpos
    lda ypos
    clc
    adc #2
    sta ypos
    inc count
    bne curves
    lda ypos
    clc
    adc #5
    sta ypos
    dec turns
    bne curves

frame:
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    lda #250
!:  cmp $d012
    bne !-
finished:                       //! image: pal=77dc632d70ad1a3c
                                //! picture: images/char-matrix.png
    nop
    jmp frame

empty:  .byte 0
full:   .byte 0
xpos:   .byte 0
ypos:   .byte 0
count:  .byte 0
turns:  .byte 8
colors: .byte 2, 2, 10, 10, 8, 8, 7, 7, 13, 13, 3, 3, 14, 14, 4, 4
first:  .fill 16, i*16
    .align $100
low:    .fill 128, <(CHARS + floor(i/8)*128)
high:   .fill 128, >(CHARS + floor(i/8)*128)
mask:   .fill 128, $80 >> mod(i, 8)
    .align $100
sine:   .fill 256, round(63.5 + 60*sin(toRadians(i*360/256)))
```

The program reaches `right` only when one plot takes exactly 29 cycles, measured with a CIA timer.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels.
- The test was seen to fail on a copy with 128 replaced by 64 in the table `low`.

## links
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- text and bitmap modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- idea: codebase64.net, [16x16 Char Matrix](https://codebase64.net/doku.php?id=base:16x16_char_matrix) — CC BY-NC-SA 4.0
