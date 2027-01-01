---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Picture above and text below on one screen: when to write each register for a clean edge."
keywords: [screen split, bitmap and text, split screen, D011, D018, adventure game]
---

## facts
- The VIC-II reads its registers all the time. Change them between two lines, and the screen has another mode from there on.
- For a clean edge, all stores must fall between the last pixel of the upper part and the moment the VIC-II fetches the first row of the lower part.
- There are 18 cycles from the first possible start of a `STA` to the last one. Three stores with their values ready in A, X and Y start within 8 cycles. So 10 cycles are left, and an ordinary raster interrupt, which comes 0 to 6 cycles late, is good enough. No stable raster is needed.
- Use the same background color in both parts, or write `$D021` as a fourth register with a stable raster.

## lookup
The edge here is at a row of text: line 178 is the last one of the upper part, and line 179 the first one of the lower part. The numbers are where `STA` begins, as the monitor of VICE counts: cycle 0 to 62.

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
The program is complete.

```kickass
// A multicolor picture above, text below. One simple raster interrupt does the change.
BasicUpstart2(start)
//! run: cycles=8000000

.const ROWS   = 16                      // rows of the picture
.const SPLIT  = 51 + ROWS*8 - 1         // its last line
.const SCREEN = $0400                   // rows 0-15: picture colors, rows 16-24: text
.const BITMAP = $2000

* = $0810
start:
    sei
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        lda screen + p*250,x
        sta SCREEN + p*250,x
        lda colors + p*250,x
        sta $d800 + p*250,x
    }
    inx
    cpx #250
    bne !-
    lda #1
    sta $fb
    lda #6                              // one background for both parts
    sta $d021
    lda #0
    sta $d020
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<split
    sta $0314
    lda #>split
    sta $0315
    lda #SPLIT
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli

main:                                   // test load: instructions of 2 to 7 cycles in an irregular
    lda $fb                             // order, so the interrupt comes at every possible cycle
    asl
    bcc !+
    eor #$1d
!:  sta $fb
    and #3
    tax
!:  dex
    bpl !-
    inc $c000,x
    lda ($fc),y
    pha
    pla
    lsr $fd
    jmp main

split:                                  // starts at cycle 38 to 44
    lda #$1b                            // text
    ldx #$15                            // characters in ROM
    ldy #$c8                            // no multicolor
    pha                                 // 9 cycles until the line is drawn
    pla
    nop
change:                                 //! pal: line=178 cycle=53-59 hits>=100
    sta $d011
    stx $d018
last:                                   //! pal: line=178-179 hits>=100
    sty $d016
    lda #<bottom
    ldx #>bottom
    ldy #251
    jmp next

bottom:                                 //! pal: line=251 hits>=100
                                        //! image: pal=ac0ca26932366dfb
                                        //! picture: images/screen-split.png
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

// ---- the picture: night sky, moon, mountains with snow, and a hill ----
.struct Peak { x, top, slope }
.const peaks = List().add(Peak(30, 34, 1.4), Peak(66, 52, 1.1), Peak(112, 26, 1.5), Peak(146, 58, 1.0))
.function pixel(x, y) {                 // 0 = blue, 1 = first color of the cell, 2 = gray, 3 = green
    .if (y > 104 + 7 * sin(x / 21)) .return 3
    .for (var i = 0; i < peaks.size(); i++) {
        .var p = peaks.get(i)
        .var depth = y - p.top - abs(x - p.x) * p.slope
        .if (depth >= 0) .return y < p.top + 14 + 3 * mod(x, 3) ? 1 : 2
    }
    .if (pow((x - 84) * 2, 2) + pow(y - 18, 2) < 150) .return 1
    .return mod(x * 37 + y * 91, 397) == 0 ? 1 : 0
}
.encoding "screencode_upper"
.const text = List().add(
    "YOU STAND BY THE OLD ROAD.              ",
    "THE MOUNTAINS ARE WHITE IN THE MOON.    ",
    "A LAMP BURNS IN THE HOUSE BELOW.        ",
    "                                        ",
    "> GO NORTH                              ",
    "THE SNOW IS TOO DEEP.                   ",
    "                                        ",
    "> LOOK                                  ",
    "                                        ")
screen:
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) {
        .if (r >= ROWS) .text text.get(r - ROWS).charAt(c)
        else .byte (r < 5 && c > 17 && c < 25 ? $70 : $10) | 11
    }
    .fill 24, 0
colors:
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte r >= ROWS ? 1 : 5

* = BITMAP
    .for (var r = 0; r < ROWS; r++) .for (var c = 0; c < 40; c++) .for (var y = 0; y < 8; y++) {
        .var b = 0
        .for (var x = 0; x < 4; x++) .eval b = b * 4 + pixel(c * 4 + x, r * 8 + y)
        .byte b
    }
```

## constraints
- The split MUST be at a row of text: 51 + 8 × rows, when YSCROLL is 3. Inside a row, the lower part starts with the rest of a row that was read before.
- The interrupt line MUST NOT be a bad line. It is the last line of a row here, so it is not one.
- No sprite may be on the two lines at the edge: it takes cycles away from the stores.
- With the KERNAL vector `$0314` the program starts 29 cycles later than with `$FFFE`. With `$FFFE`, wait 29 cycles more.
- The program MUST set the registers back after line 250.
- Both parts share the screen memory and the color memory: 16 rows belong to the picture, 9 to the text. The lower 9 rows of the bitmap are free: 2880 bytes.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The table: each register was changed alone, by a stable interrupt, with the store one cycle later in each run. The picture was compared with the two pictures that are never changed: 0 wrong pixels inside the limits. The test does not repeat this.
- The picture has the same hash with an irregular main program, which makes the interrupt come at all 7 possible cycles.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments, and the hash of the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that changes one line too early.

## links
- setting up the interrupt: [raster-interrupt.md](raster-interrupt.md)
- the same cycle in every frame: [stable-timing.md](stable-timing.md)
- where the VIC-II takes cycles: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- a level with a fixed panel: [../game/scrolling.md](../game/scrolling.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code and the picture are this repository's own.
