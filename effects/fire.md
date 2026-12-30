---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Fire in multicolor text mode: each cell is the mean of four cells below it, tested code."
keywords: [fire, flames, heat, neighbour mean, multicolor characters, dithering]
---

## facts
- Each character cell holds a heat value, 0–63. The value is also the character code, so screen RAM is the heat table.
- For every new picture, a cell becomes the mean of the three cells below it and the one two rows below, minus 1. The heat rises and cools.
- The two bottom rows are fuel: each cell is set to 63 or 0 at random.
- The cells are changed in place, one column at a time from the left, and from the top down in each column. No second table is needed. The left neighbor already has its new value when it is read.
- The 64 characters show heat as four colors with dithering between them.

## pictures
| one moment | later |
|---|---|
| ![Yellow, orange and red flames above a row of yellow blocks](../images/fire-1.png) | ![The flames in another shape](../images/fire-2.png) |

| heat | 0 | 21 | 42 | 63 |
|---|---|---|---|---|
| color | ![black](../images/color-0.png) 0 | ![red](../images/color-2.png) 2 | ![orange](../images/color-8.png) 8 | ![yellow](../images/color-7.png) 7 |
| comes from | `$D021` | `$D022` | `$D023` | color RAM (`$0F`: multicolor, yellow) |

## examples
```kickass
// Fire: every character becomes the mean of four characters below it.
BasicUpstart2(start)
//! run: cycles=8000000

.const SCREEN = $0400           // the screen itself holds the heat, 0-63
.const CHARS  = $3000
.const FIRST  = 5               // rows 5-22 are calculated, 23 and 24 are the fuel
.const steps  = $c000

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx steps
    stx steps+1
!:  lda #0
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #15                     // multicolor, yellow
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    lda #2                      // red
    sta $d022
    lda #8                      // orange
    sta $d023
    lda #$d8                    // multicolor text
    sta $d016
    lda #$1c                    // screen $0400, characters $3000
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d

frame:
    lda #251
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/fire-1.png cycles=8000000
                                //! picture: images/fire-2.png cycles=9000000
    ldx #79                     // new fuel: hot or cold, at random
!:  jsr rand8
    and #$3f
    cmp #24
    bcs hot
    lda #0
    beq store
hot:
    lda #63
store:
    sta SCREEN + 23*40,x
    dex
    bpl !-
    ldx #0
cell:
    .for (var r = FIRST; r < 23; r++) {
        lda SCREEN + (r+1)*40 - 1,x     // three below and one two rows below
        clc
        adc SCREEN + (r+1)*40,x
        adc SCREEN + (r+1)*40 + 1,x
        adc SCREEN + (r+2)*40,x
        lsr
        lsr
        tay
        lda cooler,y                    // a little colder
        sta SCREEN + r*40,x
    }
    inx
    cpx #40
    beq !+
    jmp cell
!:  inc steps
    bne !+
    inc steps+1
!:  jmp frame

rand8:
    inc x1
    clc
    lda x1: #$00
    eor c1: #$c2
    eor a1: #$11
    sta a1
    adc b1: #$37
    sta b1
    lsr
    eor a1
    adc c1
    sta c1
    rts

cooler: .fill 64, max(0, i - 1)

* = CHARS "Heat characters"
.var bayer = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.for (var n = 0; n < 64; n++) .for (var y = 0; y < 8; y++) {
    .var v = 0
    .for (var x = 0; x < 4; x++) {      // black, red, orange, yellow with dithering between
        .var level = n * 48 / 63
        .var c = floor(level / 16)
        .if (c < 3 && bayer.get((y & 3)*4 + x) < level - c*16) .eval c = c + 1
        .eval v = v*4 + c
    }
    .byte v
}
```

## constraints
- 18 rows of 40 cells take more than one frame. The example makes a new picture every second frame.
- The neighbors wrap at the sides: column 0 reads column 39 of its own row, and column 39 reads column 0 two rows below.
- Subtract more than 1 for lower flames.
- The random numbers decide the look. See [rng.md](rng.md).

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The screen memory was compared with a separate model after 36 and 66 steps, random fuel included: 0 wrong cells of 1000. The test does not repeat this.
- The test was seen to fail on a copy that starts one line later.

## links
- full-screen waves: [plasma.md](plasma.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- another fire, with 4 × 4 pixel cells: Bitbreaker, listed on codebase64.net [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
