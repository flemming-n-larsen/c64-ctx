---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "DYCP scroller: every character of the text has its own height, drawn into a charset."
keywords: [DYCP, different Y character position, sine scroller, wobble scroller, character graphics]
---

## facts
- DYCP means Different Y Character Position. Each character of a scrolling text has its own vertical position, usually from a sine table, so the text moves like a wave.
- It is not a color effect. The VIC-II cannot move single characters up or down, so the program draws the text again at new heights every frame.
- The screen area is used as a small bitmap: each column has its own character codes, and the glyphs are drawn into those characters.
- A glyph at a height that is not a multiple of 8 covers two characters, so two characters per column are enough: 80 for 40 columns.

## sequence
1. Wait for a raster line below the scroll area, so the drawing is not seen.
2. Step the fine scroll in `$D016`. After 8 pixels, move to the next character of the text and step the sine phase by one column, so each letter keeps its height.
3. Clear the 80 characters.
4. For each column, get the height from the sine table. `height / 8` picks the screen row, and `height and 7` is the offset inside the character.
5. Write the column's two character codes to the screen, with an empty character above and below to erase the old position.
6. Copy the 8 glyph bytes to the character pair, starting at the offset.

## constraints
- The wave may move at most one character row per frame. Otherwise the empty character above and below does not erase the old position.
- The area needs one row more than the glyphs can reach, because the row below is cleared too. The example uses 6 rows for heights 0–31.
- All drawing MUST finish before the raster reaches the scroll area again.
- The message in the example is 256 characters long, so its index wraps by itself.

## facts — timing
| event in the example | raster line (PAL) |
|---|---:|
| drawing starts | 116 |
| drawing is finished | 60, in the next frame |
| scroll area starts | 67 |

- Drawing 40 columns this way takes most of a PAL frame. For music and more effects, unroll the copy loop or use fewer columns.

## pictures
| one moment | later |
|---|---|
| ![White text shaped like a wave](../images/dycp-1.png) | ![The text moved to the left, on the same kind of wave](../images/dycp-2.png) |

## examples
```kickass
// DYCP scroller: every character has its own height.
//! run: cycles=9000000
BasicUpstart2(start)

.const COLUMNS = 40
.const TOP    = 2               // first screen row of the scroll area
.const ROWS   = 6               // sine range 0-31, 2-row glyph cell, 1 row to clear
.const SCREEN = $0400 + TOP*40
.const FONT   = $3000           // copy of the ROM font
.const GFX    = $3800           // charset shown on screen: 2 chars per column
.const BLANK  = 80              // empty character code
.const LINE   = 51 + (TOP+ROWS)*8 // first line below the scroll area
.const ptr    = $fb

* = $0810
start:
    sei
    lda #$33                    // character ROM visible at $D000
    sta $01
    ldx #0
!:  lda $d000,x
    sta FONT,x
    lda $d100,x
    sta FONT+$100,x
    inx
    bne !-
    lda #$37
    sta $01
    ldx #0                      // clear screen and the display charset
!:  lda #BLANK
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    lda #0
    sta GFX,x
    sta GFX+$100,x
    sta GFX+$200,x
    inx
    bne !-
    lda #0
    sta $d020
    sta $d021
    sta phase
    lda #$1e                    // screen $0400, charset $3800
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $4000,x
    jmp main

irq:                            //! pal: line=116 hits>=200
                                //! picture: images/dycp-1.png cycles=8000000
                                //! picture: images/dycp-2.png cycles=8250000
    asl $d019
    dec fine                    // move left one pixel per frame
    bpl !+
    lda #7                      // after 8 pixels: next text character
    sta fine
    inc first
    lda phase                   // each character keeps its own height
    clc
    adc #4
    sta phase
!:  lda fine                    // 38 columns, x-scroll 0-7
    sta $d016
    inc phase

    lda #0                      // clear the glyph cells
    ldx #79
!:  .for (var i = 0; i < 8; i++) sta GFX + i*80,x
    dex
    bpl !-

    ldx #COLUMNS-1
column:
    txa                         // y = sine[phase + 4*column], 0-31
    asl
    asl
    clc
    adc phase
    tay
    lda sine,y
    sta height
    lsr
    lsr
    lsr
    tay
    lda rowlo,y
    sta ptr
    lda rowhi,y
    sta ptr+1
    txa                         // blank above, two glyph cells, blank below
    tay
    lda #BLANK
    sta (ptr),y
    tya
    clc
    adc #120
    tay
    lda #BLANK
    sta (ptr),y
    tya
    sec
    sbc #80
    tay
    txa
    asl
    sta (ptr),y
    ora #1
    sta cell
    tya
    clc
    adc #40
    tay
    lda cell
    sta (ptr),y

    txa                         // source glyph = message[first + column]
    clc
    adc first
    tay
    lda message,y
    asl
    asl
    asl
    sta src+1
    lda #>FONT
    adc #0
    sta src+2
    lda height                  // target = cell start + (y & 7)
    and #7
    ora gfxlo,x
    sta ptr
    lda gfxhi,x
    sta ptr+1
    ldy #7
src:
    lda FONT,y
    sta (ptr),y
    dey
    bpl src
    dex
    bpl column
finished:                       //! pal: line=60 hits>=200
    jmp $ea81

count:  .byte 0
fine:   .byte 7
first:  .byte 0
phase:  .byte 0
height: .byte 0
cell:   .byte 0
rowlo:  .fill ROWS, <(SCREEN - 40 + i*40)
rowhi:  .fill ROWS, >(SCREEN - 40 + i*40)
gfxlo:  .fill COLUMNS, <(GFX + i*16)
gfxhi:  .fill COLUMNS, >(GFX + i*16)
        .align $100
sine:   .fill 256, round(15.5 + 15.5*sin(toRadians(i*360/256)))
        .encoding "screencode_upper"
message:
        .for (var i = 0; i < 4; i++) {
            .text "DIFFERENT Y CHARACTER POSITION, MEASURED IN VICE, NOT GUESSED.  "
        }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster lines where drawing starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places the ROM font at the expected heights: 0 wrong pixels in the scroll area in 6 frames with different fine scroll and text position. The test does not repeat this, because the picture changes every frame.
- Both checks were seen to fail: the raster test on a copy that starts one line earlier, and the picture check on a copy that uses a wrong offset inside the character.

## links
- a logo that bends in both directions: [bent-picture.md](bent-picture.md)
- large letters as sprites: [sprite-wave.md](sprite-wave.md)
- vertical positions for sprites: [dysp.md](dysp.md)
- plain text scroller: [scrolltext.md](scrolltext.md)
- interrupt setup: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 6](http://www.ffd2.com/fridge/chacking/c=hacking6.txt), "DYCP - Horizontal Scrolling"
- codebase64.net, which points to that article: [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
