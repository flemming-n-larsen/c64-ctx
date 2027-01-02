---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Fade text in pixel by pixel through the character set, or turn one set into another."
keywords: [fade in, dissolve, charset blend, charset morph, pixel fade, scattered order]
---

# Fade text in pixel by pixel
The text appears as scattered dots that fill in until every letter is complete. The page shows how to do this by changing only the character set, and how to fade out again. The second program turns one picture into another in the same way.

## facts
- The text on the screen does not change. The character set starts empty, and each step copies one pixel position into all 64 characters.
- After 64 steps every pixel has been copied, and the text is complete.
- The pixels must come in a scattered order, and each one exactly once. The formula `next = (5 × pixel + 17) mod 64` does this without a table.
- To turn one set into another, keep a third set with only the pixels that are different: first EOR second. Each step turns some of them with EOR. After 64 steps the other set is there, and 64 steps more bring the first one back.
- To fade out, clear the pixels in the same order instead of copying them.

## pictures
| after 24 steps | after 49 steps | complete |
|---|---|---|
| ![Text made of a few scattered dots](../images/fade-1.png) | ![Text with holes, almost readable](../images/fade-2.png) | ![Complete text](../images/fade-3.png) |

| about 15 steps | about 30 steps | about 45 steps | complete |
|---|---|---|---|
| ![Rings with scattered holes and dots](../images/morph-1.png) | ![Half ring and half star](../images/morph-2.png) | ![Stars with some dots missing](../images/morph-3.png) | ![Stars](../images/morph-4.png) |

## examples
The whole program: [../examples/effects/blending.asm](../examples/effects/blending.asm)

The most important lines:

```kickass excerpt
.const FONT  = $3000            // copy of the first 64 ROM characters
.const SHOWN = $3800            // the set on the screen
.const step  = $c000
// ...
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
```

One set turns into another: [../examples/effects/charset-morph.asm](../examples/effects/charset-morph.asm). Here each character has its own order, moved by 11 places from the one before, so no pattern can be seen in the dots.

```kickass excerpt
    lda CHANGE,y
    and mask
    eor SHOWN,y                 // turn the pixel, if the sets differ here
    sta SHOWN,y
```

One step takes about 5,500 cycles for 64 characters, which is more than a quarter of a frame.

## constraints
- The steps of the second program work from the set that is on the screen. If something else changes that set halfway, wrong pixels stay.
- The scattered order must contain all numbers 0–63 exactly once. With `next = (a × pixel + c) mod 64` this is true when `c` is odd and `a - 1` can be divided by 4.
- `5 × pixel` can go above 255 and set carry, so the example needs the second `CLC`. Without it some pixels never appeared.
- All text on the screen that uses these characters fades at the same time.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the order and the ROM characters: 0 wrong pixels of 64,000 at steps 0, 15, 47 and 64. The test does not repeat this.
- The program with two sets compares all 512 bytes with the second set after 64 steps. A copy that leaves out one of the 64 places never gets there and fails.
- A copy that starts one line later fails the test, as it should.

## links
- random numbers: [rng.md](rng.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Monte Carlos, [Blend charsets](https://codebase64.net/doku.php?id=base:8x8_charset_pixel-blend-in) — CC BY-NC-SA 4.0
