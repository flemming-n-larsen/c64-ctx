---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "A multicolor picture on the whole screen: 35 sprites behind ordinary text or a bitmap."
keywords: [sprite underlay, sprites behind text, background picture, more colors, D01B, D018]
---

## facts
- Sprites behind the picture are seen where the text has background. So the text lies over a picture with three more colors, without FLI.
- Seven sprites with double width cover 336 pixels. With double height, 5 rows cover 210 lines.
- **Pointers without a hurry:** the pointers lie in the last bytes of the screen. Two screens hold the same text but different pointers. One `STA $D018` then changes all 7 pointers at once.
- This store can come anywhere in the last line of a row of sprites, after the sprites of this line have been read. An ordinary interrupt is good enough.
- The next row needs new heights. They are written 41 lines before, just after the row above has started. A sprite looks at its height only when it is not being shown.
- The text can change at any time, but in both screens.

## lookup
| event | raster line (PAL) | cycle |
|---|---:|---:|
| row 1, 2, 3, 4 starts on the line after | 92, 134, 176, 218 | |
| the interrupt reaches the program | 92 | 18–20 |
| `$D018` is written | 92 | 5 cycles later |
| pointers and heights ready | 94 | |

| cost | |
|---|---:|
| sprites 0–6, on each of 210 lines | 17 cycles |
| all sprites, for each frame | 3570 cycles |
| sprite data | 2240 bytes |
| second screen | 1 KB |

| colors in one cell of 8 × 8 pixels | |
|---|---|
| text or hires bitmap in front | 1 |
| sprites behind it | 3 |
| background, where the sprite is empty | 1 |

## pictures
![White text in front of a night sky with a moon, blue mountains and a brown field](../images/behind-text.png)

## examples
The program is complete.

```kickass
// Ordinary text with a large multicolor picture behind it: 7 wide sprites in 5 rows.
BasicUpstart2(start)
//! run: cycles=8000000

.const ROWS   = 5
.const TALL   = 42              // a sprite that is twice as high
.const FIRST  = 51              // first line of the picture
.const screen0 = $0400          // two screens with the same text, but with other sprite pointers
.const screen1 = $2c00
.const sprites = $2000          // 35 of them

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        lda text + p*$100,x
        .if (p == 3) cpx #$e8   // not over the sprite pointers
        .if (p == 3) bcs skip
        sta screen0 + p*$100,x
        sta screen1 + p*$100,x
    skip:
        lda #WHITE
        sta $d800 + p*$100,x
    }
    inx
    bne !-
    ldx #6
!:  lda #sprites/64             // row 0 and row 1
    clc
    adc column,x
    sta screen0 + $3f8,x
    adc #7
    sta screen1 + $3f8,x
    lda #DARK_GRAY
    sta $d027,x
    dex
    bpl !-
    .for (var i = 0; i < 7; i++) {
        lda #<(24 + i*48)
        sta $d000 + i*2
        lda #FIRST - 1
        sta $d001 + i*2
    }
    lda #%01100000              // sprite 5 and 6 are right of 255
    sta $d010
    lda #BLUE
    sta $d025
    lda #BROWN
    sta $d026
    lda #$7f
    sta $d015                   // 7 sprites
    sta $d017                   // twice as high
    sta $d01d                   // twice as wide
    sta $d01c                   // multicolor
    sta $d01b                   // behind the text
    sta $dc0d                   // CIA interrupts off
    lda $dc0d
    lda #$35
    sta $01                     // no KERNAL: interrupts come straight to the program
    lda #$15                    // screen $0400, capital letters
    sta $d018
    lda #<after_start
    sta $fffe
    lda #>after_start
    sta $ffff
    lda #FIRST + 3
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $5000,x
    jmp main

.function Y(row) .return FIRST - 1 + row*TALL
.macro Heights(row) {
    lda #Y(row)
    .for (var i = 0; i < 7; i++) sta $d001 + i*2
}
.macro Pointers(screen, row) {
    ldx #sprites/64 + row*7
    .for (var i = 0; i < 7; i++) {
        stx screen + $3f8 + i
        inx
    }
}
.macro Next(line, routine) {
    lda #<line
    sta $d012
    lda #line > 255 ? $9b : $1b // bit 8 of the line
    sta $d011
    lda #<routine
    sta $fffe
    lda #>routine
    sta $ffff
    asl $d019
    pla
    tax
    pla
    rti
}
// On the last line of a row: show the other screen, and with it the pointers of the next row.
// Then the hidden screen gets the pointers for the row after that, and last come the heights:
// they must not change before the next row has started.
.macro Row(row, show, hidden, later) {
    pha
    lda #show == screen0 ? $15 : $b5
change:
    sta $d018
    txa
    pha
    Pointers(hidden, later)
    Heights(row == 3 ? 0 : row + 2)
}

after_start:                    // line 54: row 0 is on its way
    pha
    txa
    pha
    Heights(1)
    Next(Y(1), row0)
row0:                           //! pal: line=92 cycle=18-20 hits>=100
    Row(0, screen1, screen0, 2)
ready0:                         //! pal: line=94 hits>=100
    Next(Y(2), row1)
row1:
    Row(1, screen0, screen1, 3)
    Next(Y(3), row2)
row2:
    Row(2, screen1, screen0, 4)
    Next(Y(4), row3)
row3:
    Row(3, screen0, screen1, 1)
ready3:                         //! pal: line=220-221 hits>=100
    Next(262, below)
below:                          // the last row has ended: the pointers of row 0 again
                                //! image: pal=05a565b3c6f637bd
                                //! picture: images/behind-text.png
    pha
    txa
    pha
    Pointers(screen0, 0)
    Next(FIRST + 3, after_start)

column: .fill 7, i

// The picture: 84 x 105 dots of 4 x 2 pixels. 0 background, 1 blue, 2 dark gray, 3 brown
.function Dot(x, y) {
    .var far = 62 + 7*sin(x/7) + 4*sin(x/3 + 1)
    .var near = 84 + 6*sin(x/11 + 2) + 2*sin(x/4)
    .if (y > near) .return 3
    .if (y > far) .return 1
    .var mx = (x - 58)*2
    .var my = y - 26
    .if (mx*mx + my*my < 400) {
        .if ((mx + 7)*(mx + 7) + (my + 6)*(my + 6) < 26 || (mx - 6)*(mx - 6) + (my - 7)*(my - 7) < 17) .return 1
        .return 2
    }
    .return mod(x*31 + y*17 + x*y, 97) == 5 ? 2 : 0
}
.encoding "screencode_upper"
text:
.for (var i = 0; i < 25; i++) {
    .if (mod(i, 6) == 1) .text "  THIS IS ORDINARY TEXT: 40 X 25 WHITE  "
    else .if (mod(i, 6) == 2) .text "  LETTERS, ONE COLOR FOR EACH CELL.     "
    else .if (mod(i, 6) == 3) .text "  THE PICTURE BEHIND IT IS 35 SPRITES,  "
    else .if (mod(i, 6) == 4) .text "  AND THE PROGRAM CAN WRITE ON IT.      "
    else .fill 40, $20
}
.fill 24, $20
* = sprites
.for (var s = 0; s < 35; s++) {
    .for (var l = 0; l < 21; l++) .for (var b = 0; b < 3; b++) {
        .var v = 0
        .for (var p = 0; p < 4; p++) .eval v = v*4 + Dot(mod(s, 7)*12 + b*4 + p, floor(s/7)*21 + l)
        .byte v
    }
    .byte 0
}
```

## constraints
- Dots of the picture behind are 4 × 2 pixels. Without double size they are 2 × 1, but 8 sprites cover only 192 pixels then.
- New heights MUST NOT be written before the next row has started, in cycle 55 of the last line. The example writes the pointers first, and that takes long enough.
- The pointers of the first row MUST be written again below the picture. The last row ends on line 260, and the example waits until line 262, so it also works with an open border.
- In a multicolor picture, pair `01` counts as background: sprites are seen in front of it. See [priority.md](priority.md).
- In a hires bitmap, the background of a cell is its second color, and the sprite hides it.
- Only sprite 7 is free for other things.
- Use dark colors behind light text. White on light gray cannot be read.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the text and the picture behind: 0 wrong pixels of 64,000. Its hash is part of the test.
- `scripts/test-vice.ps1` runs the program. It compares the hash of the picture too. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that changes the pointers of one row 3 lines too early.

## links
- which one is in front: [priority.md](priority.md)
- a large object in front, in the same way: [giant-object.md](giant-object.md)
- cycles that sprites take: [cost.md](cost.md)
- sprites and a bitmap together for more colors: [../display-modes/rgbx.md](../display-modes/rgbx.md), [../display-modes/nufli.md](../display-modes/nufli.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
