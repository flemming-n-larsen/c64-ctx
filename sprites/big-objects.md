---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "One large object from many sprites, reused row by row without a gap; tested."
keywords: [big sprite object, sprite rows, seamless sprites, sprite grid, large sprite, multiplexing]
---

## facts
- Sprites placed edge to edge look like one object: 24 pixels apart in X, 21 lines apart in Y.
- The rows can use the same hardware sprites. Four sprites make an object of 96 × 84 pixels here, and four are still free.
- It is simpler than a multiplexer for loose objects: all changes come at known lines, and nothing is sorted.
- There is no gap to work in. The image pointers must change on one exact line, the last line of each row.

## pictures
| one moment | later |
|---|---|
| ![A big yellow balloon with the C= sign over gray text](../images/big-object-1.png) | ![The balloon further to the right](../images/big-object-2.png) |

16 sprite images, 4 hardware sprites. The object is ![yellow](../images/color-7.png) yellow yellow and moves over ![dark gray](../images/color-b.png) dark gray dark gray text.

## facts — the seam
A sprite with Y = `n` is seen on lines `n+1` to `n+21`. The next row has Y = `n+21`.

| what | when | why |
|---|---|---|
| new Y | from line `n+1`, before cycle 55 of line `n+21` | the VIC-II compares Y at the end of line `n+21`; the row being shown is not disturbed |
| new pointers | on line `n+21`, after the sprites are read and before they are read again | pointers are read for every line, so a change is seen at once |
| new X | on line `n+21` as well, if the rows have different X | X acts at once |

With sprites 0–3 that leaves cycles 3–54 on line `n+21`. Four times `LDA #` + `STA` takes 24.

## constraints
- The seam lines MUST NOT be bad lines: the CPU would lose 40 cycles there. The example has Y = 80, so the seams are lines 80, 101, 122 and 143. With YSCROLL 3, bad lines are 51, 59, 67 and so on.
- With eight sprites, or an object that moves up and down, use two screens: write the new pointers in the one that is not shown, and change `$D018` on the seam. See [../display-modes/sh.md](../display-modes/sh.md).
- The example keeps X below 256. For the full width, also update `$D010`.

## lookup — sizes
| hardware sprites side by side | width | width with `$D01D` |
|---:|---:|---:|
| 4 | 96 | 192 |
| 6 | 144 | 288 |
| 8 | 192 | 384 |

## examples
```kickass
// One big balloon, 96 x 84 pixels, made of 4 x 4 sprites from only four hardware sprites.
// It swings from side to side over a text screen (PAL).
BasicUpstart2(start)
//! run: cycles=8000000

.const TOP  = 80                // sprite Y of the first row; no seam may be a bad line
.const ROWS = 4
.const LAST = 251               // below the picture

// The 24 x 21 balloon, enlarged four times and cut into 4 x 4 sprites
.var balloon = List()
.eval balloon.add(%00000000, %01111111, %00000000)
.eval balloon.add(%00000001, %11111111, %11000000)
.eval balloon.add(%00000011, %11111111, %11100000)
.eval balloon.add(%00000011, %11100111, %11100000)
.eval balloon.add(%00000111, %11011001, %11110000)
.eval balloon.add(%00000111, %11011111, %11110000)
.eval balloon.add(%00000111, %11011001, %11110000)
.eval balloon.add(%00000011, %11100111, %11100000)
.eval balloon.add(%00000011, %11111111, %11100000)
.eval balloon.add(%00000011, %11111111, %11100000)
.eval balloon.add(%00000010, %11111111, %10100000)
.eval balloon.add(%00000001, %01111111, %01000000)
.eval balloon.add(%00000001, %00111110, %01000000)
.eval balloon.add(%00000000, %10011100, %10000000)
.eval balloon.add(%00000000, %10011100, %10000000)
.eval balloon.add(%00000000, %01001001, %00000000)
.eval balloon.add(%00000000, %01001001, %00000000)
.eval balloon.add(%00000000, %00111110, %00000000)
.eval balloon.add(%00000000, %00111110, %00000000)
.eval balloon.add(%00000000, %00111110, %00000000)
.eval balloon.add(%00000000, %00011100, %00000000)
.function dot(x, y) {
    .return (balloon.get(floor(y/4)*3 + floor(x/32)) >> (7 - mod(floor(x/4), 8))) & 1
}
.function part(col, row, i) {   // byte i of the sprite in this column and row
    .var x = col*24 + mod(i, 3)*8
    .var y = row*21 + floor(i/3)
    .var b = 0
    .for (var p = 0; p < 8; p++) .eval b = b*2 + dot(x + p, y)
    .return b
}

* = $0810
start:
    sei
    lda #$35                    // own interrupt vector: a faster start
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #0
!:  txa                         // a screen full of characters
    and #$3f
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #11
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    stx $d020
    stx $d021
    stx $d010
    stx $d017
    stx $d01b
    stx $d01c
    stx $d01d
    ldx #3
!:  lda #7
    sta $d027,x
    lda #TOP
    dex
    bpl !-
    lda #%00001111
    sta $d015
    jsr below
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *
nmi:
    rti

// Runs on the last line before a row. The pointers must be changed on exactly this line,
// after the four sprites have been read (cycle 2) and before they are read again (cycle 58).
.macro seam(row, next) {
    pha
    .for (var c = 0; c < 4; c++) {
        lda #PARTS/64 + row*4 + c
        sta $07f8 + c
    }
    .fill 12, NOP               // now the VIC-II has started the new row
    lda #TOP + (row + 1)*21     // Y for the row after it
    .if (row < ROWS - 1) {
        .for (var c = 0; c < 4; c++) sta $d001 + c*2
        sta $d012
        lda #<next
        sta $fffe
        lda #>next
        sta $ffff
    } else {
        lda #LAST
        sta $d012
        lda #<bottom
        sta $fffe
        lda #>bottom
        sta $ffff
    }
    asl $d019
    pla
    rti
}
seam0: seam(0, seam1)           // line TOP, just before the first row//! pal: line=80 hits>=100
seam1: seam(1, seam2)           //! pal: line=101 hits>=100
seam2: seam(2, seam3)           //! pal: line=122 hits>=100
seam3: seam(3, 0)               //! pal: line=143 hits>=100

bottom:
    pha
    txa
    pha
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/big-object-1.png cycles=7100000
                                //! picture: images/big-object-2.png cycles=8300000
    inc angle
    jsr below
    asl $d019
    pla
    tax
    pla
    rti

below:                          // X of all rows, and Y of the first
    ldx angle
    lda sine,x
    .for (var c = 0; c < 4; c++) {
        sta $d000 + c*2
        .if (c < 3) {
            clc
            adc #24
        }
    }
    lda #TOP
    .for (var c = 0; c < 4; c++) sta $d001 + c*2
    sta $d012
    lda #<seam0
    sta $fffe
    lda #>seam0
    sta $ffff
    rts

angle:  .byte 0
    .align $100
sine:   .fill 256, round(104 + 76*sin(toRadians(i*360/256)))

* = $3000
PARTS:
.for (var row = 0; row < ROWS; row++) {
    .for (var col = 0; col < 4; col++) {
        .fill 63, part(col, row, i)
        .byte 0
    }
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws one balloon, four times as large: 0 wrong pixels at 4 moments. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `TOP` = 81, where all seams come one line later.

## links
- many loose objects: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)
- sprites on a whole picture: [../display-modes/nufli.md](../display-modes/nufli.md)
- cycles per line: [cost.md](cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
