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
| what the viewer sees | with a grid along the sprite edges |
|---|---|
| ![A smooth yellow balloon with the C= sign over gray dots](../images/big-object-1-zoom.png) | ![The same balloon divided by dotted lines into 4 x 4 fields](../images/big-object-2-zoom.png) |

The whole screen:

![The balloon at the right side of a screen full of dots](../images/big-object-1.png)

16 sprite images, 4 hardware sprites. The object is ![yellow](../images/color-7.png) yellow yellow and moves over ![dark gray](../images/color-b.png) dark gray dark gray dots. The program shows the grid half of the time: it has a second set of 16 images.

## facts — the seam
A sprite with Y = `n` is seen on lines `n+1` to `n+21`. The next row has Y = `n+21`.

| what | when | why |
|---|---|---|
| new Y | from line `n+1`, before cycle 55 of line `n+21` | the VIC-II compares Y at the end of line `n+21`; the row being shown is not disturbed |
| new pointers | on line `n+21`, after the sprites are read and before they are read again | pointers are read for every line, so a change is seen at once |
| new X | on line `n+21` as well, if the rows have different X | X acts at once |

With sprites 0–3 that leaves cycles 3–54 on line `n+21`. Four times `LDA` from zero page + `STA` takes 28.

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
The whole program: [../examples/sprites/big-objects.asm](../examples/sprites/big-objects.asm)

The most important lines:

```kickass excerpt
.const TOP  = 80                // sprite Y of the first row; no seam may be a bad line
.const ROWS = 4
.const LAST = 251               // below the picture
.const ptr  = $10               // 16 image pointers, zero page to save cycles
// ...
// Runs on the last line before a row. The pointers must be changed on exactly this line,
// after the four sprites have been read (cycle 2) and before they are read again (cycle 58).
.macro seam(row, next) {
    pha
    .for (var c = 0; c < 4; c++) {
        lda ptr + row*4 + c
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
seam0: seam(0, seam1)           // line TOP, just before the first row
seam1: seam(1, seam2)
seam2: seam(2, seam3)
seam3: seam(3, 0)
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that draws one balloon of 96 × 84 pixels: 0 wrong pixels at 5 moments, with and without the grid. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `TOP` = 81, where all seams come one line later.

## links
- eight sprites wide, and moving up and down: [giant-object.md](giant-object.md)
- the whole picture: [full-screen.md](full-screen.md)
- many loose objects: [../effects/sprite-multiplexer.md](../effects/sprite-multiplexer.md)
- sprites on a whole picture: [../display-modes/nufli.md](../display-modes/nufli.md)
- cycles per line: [cost.md](cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
