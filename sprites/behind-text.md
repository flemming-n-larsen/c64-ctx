---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "A multicolor picture on the whole screen: 35 sprites behind ordinary text or a bitmap."
keywords: [sprite underlay, sprites behind text, background picture, more colors, D01B, D018]
---

# A sprite picture behind text
How to put a multicolor picture behind a whole screen of ordinary text or a bitmap. The picture is made of 35 sprites: seven hardware sprites, used again in five rows.

## facts
- Sprites behind the text show through wherever the text has background. This puts the text on top of a picture with three more colors, without FLI.
- Seven sprites with double width cover 336 pixels. With double height, 5 rows cover 210 lines.
- The sprite pointers choose the image of each sprite. They lie in the last bytes of the screen, so the program uses two screens with the same text but different pointers. One `STA $D018` then changes all 7 pointers at once.
- This store can come anywhere in the last line of a row of sprites, once the VIC-II has read the sprites of that line. An ordinary interrupt is good enough.
- The next row needs new heights (Y). The program writes them 41 lines before, just after the row above has started. This is safe because a sprite only looks at its height when it is not being shown.
- You can change the text at any time, but you have to change it in both screens.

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
```

## constraints
- Each dot of the picture behind is 4 × 2 pixels. Without double size a dot is 2 × 1, but then 8 sprites cover only 192 pixels.
- You MUST NOT write new heights before the next row has started, in cycle 55 of the last line. The example writes the pointers first, which takes long enough.
- Below the picture, you MUST write the pointers of the first row again. The last row ends on line 260. The example waits until line 262, so it also works with an open border.
- In a multicolor picture, bit pair `01` counts as background, so sprites are seen in front of it. See [priority.md](priority.md).
- In a hires bitmap, the background of a cell is its second color, and the sprite hides it.
- Only sprite 7 is free for other things.
- Use dark colors behind light text. Nobody can read white on light gray.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the text and the picture behind: 0 wrong pixels of 64,000. Its hash is part of the test.
- `scripts/test-vice.ps1` runs the program and also compares the hash of the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that changes the pointers of one row 3 lines too early fails the test, as it should.

## links
- which one is in front: [priority.md](priority.md)
- the same method for a large object in front: [giant-object.md](giant-object.md)
- cycles that sprites take: [cost.md](cost.md)
- sprites and a bitmap together for more colors: [../display-modes/rgbx.md](../display-modes/rgbx.md), [../display-modes/nufli.md](../display-modes/nufli.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
