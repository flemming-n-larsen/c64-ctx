---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Picture above and text below on one screen: when to write each register for a clean edge."
keywords: [screen split, bitmap and text, split screen, D011, D018, adventure game]
---

# Picture above, text below
How to show a bitmap in the upper part of the screen and text in the lower part. The table says when to write each register so that the edge is clean.

## facts
- The VIC-II reads its registers all the time. If you change them between two lines, the screen has another mode from there on.
- For a clean edge, all stores must fall in a certain time: after the last pixel of the upper part, and before the VIC-II fetches the first row of the lower part.
- There are 18 cycles from the first possible start of a `STA` to the last one. Three stores with their values ready in A, X and Y start within 8 cycles, so 10 cycles are left.
- An ordinary raster interrupt comes 0 to 6 cycles late, which is good enough. You do not need a [stable raster](stable-timing.md).
- Use the same background color in both parts, or write `$D021` as a fourth register with a stable raster.

## lookup
The edge here is at a row of text: line 178 is the last one of the upper part, and line 179 the first one of the lower part. The numbers say where `STA` begins, as the monitor of VICE counts: cycle 0 to 62.

| register | changes | first clean start | last clean start | too early | too late |
|---|---|---|---|---|---|
| `$D011` | bitmap ↔ text | 178, cycle 52 | 179, cycle 8 | right end of line 178 | line 179 |
| `$D018` | screen, characters, bitmap | 178, cycle 51 | 179, cycle 8 | right end of line 178 | **the whole row** |
| `$D016` | multicolor | 178, cycle 53 | 179, cycle 8 | right end of line 178 | line 179 |
| `$D021` | background | 178, cycle 53 | 179, cycle 8 | right end of line 178 | line 179 |
| `$DD00` | VIC bank | 178, cycle 51 | 179, cycle 8 | right end of line 178 | **the whole row** |

After cycle 8 of a bad line the CPU is stopped inside the `STA`, and the store comes 43 cycles later.

## pictures
![A night sky with a moon over mountains with snow, and below it the text of an adventure game](../images/screen-split.png)

Multicolor bitmap in rows 0–15, text in rows 16–24. Both have blue from `$D021`.

## examples
The whole program: [../examples/irq/screen-split.asm](../examples/irq/screen-split.asm)

The most important lines:

```kickass excerpt
.const ROWS   = 16                      // rows of the picture
.const SPLIT  = 51 + ROWS*8 - 1         // its last line
.const SCREEN = $0400                   // rows 0-15: picture colors, rows 16-24: text
.const BITMAP = $2000
// ...
split:                                  // starts at cycle 38 to 44
    lda #$1b                            // text
    ldx #$15                            // characters in ROM
    ldy #$c8                            // no multicolor
    pha                                 // 9 cycles until the line is drawn
    pla
    nop
change:
    sta $d011
    stx $d018
last:
    sty $d016
    lda #<bottom
    ldx #>bottom
    ldy #251
    jmp next

bottom:
    lda #$3b                            // the picture again, for the next frame
    ldx #$18                            // bitmap at $2000
    ldy #$d8
    sta $d011
    stx $d018
    sty $d016
    lda #<split
    ldx #>split
    ldy #SPLIT
next:
    sta $0314
    stx $0315
    sty $d012
    asl $d019
    jmp $ea81
```

## constraints
- The split MUST be at a row of text: 51 + 8 × rows, when YSCROLL is 3. If it is inside a row, the lower part starts with the rest of a row that was read before.
- The interrupt line MUST NOT be a bad line. It is the last line of a row here, so it is not one.
- No sprite may be on the two lines at the edge: it takes cycles away from the stores.
- With the KERNAL vector `$0314` the program starts 29 cycles later than with `$FFFE`. With `$FFFE`, wait 29 cycles more.
- You MUST set the registers back after line 250.
- Both parts share the screen memory and the color memory: 16 rows belong to the picture and 9 to the text. The lower 9 rows of the bitmap are free: 2880 bytes.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- For the table, a stable interrupt changed each register alone, with the store one cycle later in each run. The picture was compared with the two pictures that are never changed: there were 0 wrong pixels inside the limits. The test does not repeat this.
- The picture has the same hash with an irregular main program, which makes the interrupt come at all 7 possible cycles.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments, and the hash of the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that changes one line too early fails the test, as it should.

## links
- setting up the interrupt: [raster-interrupt.md](raster-interrupt.md)
- the same cycle in every frame: [stable-timing.md](stable-timing.md)
- where the VIC-II takes cycles: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- a level with a fixed panel: [../game/scrolling.md](../game/scrolling.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code and the picture are this repository's own.
