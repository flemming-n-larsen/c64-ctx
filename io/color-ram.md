---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Color RAM at $D800: four bits per character, what a read gives, and a fast fill."
keywords: [color RAM, text color, D800, fill color, upper nibble, four bits]
---

## facts
- Every character on the screen has its color at `$D800` + 40 × row + column. In multicolor bitmaps the same place holds the third color of a cell.
- A cell has four bits. The upper half of a byte is lost.
- **A read gives rubbish in the upper half:** it is the upper half of the byte that the VIC-II has just read. Use `AND #$0F` before you compare.
- Color RAM is always at `$D800`. There is only one, so it cannot be changed with one write as the screen can with `$D018`.

## lookup
| address | holds |
|---|---|
| `$D800`–`$DBE7` | color of the 1000 characters |
| `$DBE8`–`$DBFF` | 24 cells that are never seen: free for small values |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Give all 1000 characters the color in A
fillcolor: {
    ldx #250
!:  sta $d800 - 1,x
    sta $d800 + 249,x
    sta $d800 + 499,x
    sta $d800 + 749,x
    dex
    bne !-
    rts
}
fillcolor_end:

// Read the color of character X in the first 256. Only four bits are real.
getcolor: {
    lda $d800,x
    and #%00001111
    rts
}

// ---- test ----
start:
    TestInit()
    lda #$5e                    // the upper half is lost
    Timed(fillcolor)
    Cycles(6251, 6251)
    ldx #0
!:  jsr getcolor
    cmp #$0e
    Equal()
    lda $d800 + 744,x
    and #15
    cmp #$0e
    Equal()
    inx
    bne !-
    lda #$1b                    // picture on again
    sta $d011

    // the upper half of a read is the upper half of the byte the VIC-II reads
    ldy #$90
    jsr residue
    cmp #$90
    Equal()
    ldy #$30
    jsr residue
    cmp #$30
    Equal()

    lda #$34                    // I/O off: color RAM is gone too, this is normal RAM
    sta $01
    lda #$a7
    sta $d800
    cmp $d800
    Equal()
    lda #$37
    sta $01
    ldx #0
    jsr getcolor                // and the color is as before
    cmp #$0e
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
residue: {
    sty $3fff                   // read below the picture
    lda #$ff
!:  cmp $d012
    bne !-
    ldx #4
!:  dex
    bne !-
    lda $d800
    and #$f0
    rts
}

.errorif fillcolor_end - fillcolor != 18, "size"
#import "measure.asm"
```

## constraints
- I/O MUST be on: with `$01` = `$34` the program writes to the RAM below, and the colors stay.
- In multicolor text a color from 8 to 15 makes a multicolor character, and only colors 0 to 7 are left: see [../graphics/screen-modes.md](../graphics/screen-modes.md).
- The VIC bank does not matter for color RAM.
- Scrolling the colors costs much more time than scrolling the screen: see [../game/scrolling.md](../game/scrolling.md).

## verification
- Covers: the facts on this page, in VICE. Real hardware has not been run.
- The fill and its cycles, the lost half, the rubbish in two cases, and the RAM below.
- All 1024 cells are written and read in [../memory/map.md](../memory/map.md).
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the `AND` after the read.

## links
- colors: [../colors/palette.md](../colors/palette.md)
- screen and banks: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
