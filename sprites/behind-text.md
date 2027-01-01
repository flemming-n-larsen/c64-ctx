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
The whole program: [../examples/sprites/behind-text.asm](../examples/sprites/behind-text.asm)

The most important lines:

```kickass excerpt
.const ROWS   = 5
.const TALL   = 42              // a sprite that is twice as high
.const FIRST  = 51              // first line of the picture
.const screen0 = $0400          // two screens with the same text, but with other sprite pointers
.const screen1 = $2c00
.const sprites = $2000          // 35 of them
// ...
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
row0:
    Row(0, screen1, screen0, 2)
ready0:
    Next(Y(2), row1)
row1:
    Row(1, screen0, screen1, 3)
    Next(Y(3), row2)
row2:
    Row(2, screen1, screen0, 4)
    Next(Y(4), row3)
row3:
    Row(3, screen0, screen1, 1)
ready3:
    Next(262, below)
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
