---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Fade text in pixel by pixel through the character set, with tested code."
keywords: [fade in, dissolve, charset blend, pixel fade, scattered order]
---

## facts
- The text on the screen does not change. The character set starts empty, and each step copies one pixel position into all 64 characters.
- After 64 steps every pixel has been copied, and the text is complete.
- The pixels must come in a scattered order, and each one exactly once. `next = (5 × pixel + 17) mod 64` does this without a table.
- To fade out, clear the pixels in the same order instead of copying them.

## pictures
| after 24 steps | after 49 steps | complete |
|---|---|---|
| ![Text made of a few scattered dots](../images/fade-1.png) | ![Text with holes, almost readable](../images/fade-2.png) | ![Complete text](../images/fade-3.png) |

## examples
```kickass
// Fade: the 64 pixels of every character appear one after another in a scattered order.
BasicUpstart2(start)
//! run: cycles=8000000

.const FONT  = $3000            // copy of the first 64 ROM characters
.const SHOWN = $3800            // the set on the screen
.const step  = $c000

* = $0810
start:
    sei
    lda #$33                    // character ROM visible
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
    lda #$1e                    // screen $0400, characters $3800
    sta $d018
    ldx #0                      // text on the screen
!:  txa
    and #63
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    jsr clear
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:
    asl $d019
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/fade-1.png cycles=7319656
                                //! picture: images/fade-2.png cycles=7791400
                                //! picture: images/fade-3.png cycles=8675920
    lda step
    cmp #64
    bcc more
    inc wait                    // complete: wait 128 frames, then start again
    bpl done
    lda #0
    sta wait
    jsr clear
    jmp done
more:
    lda pixel                   // next pixel = 5 * pixel + 17, modulo 64
    asl
    asl
    clc
    adc pixel
    clc
    adc #17
    and #63
    sta pixel
    and #7                      // column in the character
    tay
    lda bit,y
    sta mask
    lda pixel
    lsr
    lsr
    lsr
    tax                         // line in the character
!:  lda FONT,x                  // copy this pixel in all 64 characters
    and mask
    ora SHOWN,x
    sta SHOWN,x
    lda FONT+$100,x
    and mask
    ora SHOWN+$100,x
    sta SHOWN+$100,x
    txa
    clc
    adc #8
    tax
    bcc !-
    inc step
done:
    jmp $ea81

clear:
    lda #0
    tax
!:  sta SHOWN,x
    sta SHOWN+$100,x
    inx
    bne !-
    sta step
    rts

wait:   .byte 0
pixel:  .byte 0
mask:   .byte 0
bit:    .fill 8, $80 >> i
```

## constraints
- The scattered order needs all numbers 0–63 exactly once. With `next = (a × pixel + c) mod 64` this is true when `c` is odd and `a - 1` can be divided by 4.
- `5 × pixel` can pass 255 and set carry. The second `CLC` in the example is needed: without it some pixels never came.
- All text on the screen with these characters fades at the same time.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the order and the ROM characters: 0 wrong pixels of 64,000 at steps 0, 15, 47 and 64. The test does not repeat this.
- The test was seen to fail on a copy that starts one line later.

## links
- random numbers: [rng.md](rng.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- technique: Monte Carlos, [Blend charsets](https://codebase64.net/doku.php?id=base:8x8_charset_pixel-blend-in) — CC BY-NC-SA 4.0
