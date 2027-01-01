---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Letters of 2 × 2 characters with round corners, made from the character ROM, and a scroller."
keywords: [2x2 font, big letters, 16x16 font, scroller, round corners, Scale2x, character ROM]
---

# Large letters and a scroller two rows high
How to make a font of 16 × 16 pixels from the letters that are already in the C64, and how to scroll it. The program makes the font when it starts, so no font has to be drawn or loaded.

## facts
- A large letter is four characters. Letter `c` is the character `c` at the upper left, `c + 64` to the right of it, `c + 128` below and `c + 192` below to the right. 64 letters fill a whole character set.
- With this order, the screen code of each part is found with `ORA`: `#$40` for the right half and `#$80` for the lower half.
- The space is code 32, 96, 160 and 224. All four are empty, so a screen full of `$20` stays empty with this font.
- Doubled pixels give a large letter, but its corners look like stairs. The rule Scale2x rounds them: where the pixels above and to the left are equal, and differ from those below and to the right, the corner between them takes their color. The same goes for the other three corners.
- With one bit per pixel, `EOR` and `AND` do this for eight pixels at once.
- The scroller works like [the one with small letters](scrolltext.md), with two rows to move and two columns for each letter.
- A black border on a black screen hides the step from 40 to 38 columns.

## lookup
| | measured |
|---|---|
| time to make one font, with the screen on | 217,000 cycles: 11 frames, or 0.22 seconds |
| memory | 2048 bytes for the font |
| moving both rows by one column | ends 18 lines below the scroller, in every fourth frame at 2 pixels per frame |

## pictures
![Three lines of large letters: a grey one with round corners, a yellow and orange scroller, and a grey one with doubled pixels](../images/big-letters.png)

| round corners | doubled |
|---|---|
| ![The letters C, O and R with round corners](../images/big-letters-round.png) | ![The same letters with corners like stairs](../images/big-letters-doubled.png) |

## examples
The whole program: [../examples/effects/big-letters.asm](../examples/effects/big-letters.asm)

To make a font at `$3000`, with interrupts off: A = `$30`, X = `$FF` for round corners or 0 for doubled pixels, then `JSR make_font`. To use it with the screen at `$0400`, write `$1C` to `$D018`.

How it finds the corners. `rows` holds the letter, with an empty row above and below:

```kickass excerpt
row:
    lda rows+1,x                // 8 pixels at once: the row itself
    sta e
    asl
    eor e
    sta differs_right           // where the pixel to the right is another
    lda e
    lsr
    sta l
    eor e
    sta differs_left
    eor differs_right           // left and right differ from each other
    sta m
    lda rows,x
    eor rows+2,x                // and above and below do too: a corner
    and m
    and round: #0
    sta m
    lda l
    eor rows,x                  // 0: left is like above, so the corner is upper left or lower right
    and m
    sta other
    eor m
    sta same
```

How the scroller moves the rows and gets the next half letter:

```kickass excerpt
    ldx #0                      // 8 pixels done: both rows one column to the left
!:  lda TEXT+1,x
    sta TEXT,x
    lda TEXT+41,x
    sta TEXT+40,x
    inx
    cpx #39
    bne !-
    lda half                    // a letter is two columns wide
    eor #$40
    sta half
    bne second
    inc next
    bne second
    inc next+1
second:
    lda next: message - 1       // letters of 0 to 63
    bpl !+
    lda #<message               // the end: start again
    sta next
    lda #>message
    sta next+1
    lda message
!:  ora half: #$40              // right half: + 64
    sta TEXT+39
    ora #$80                    // lower half: + 128
    sta TEXT+79
```

## constraints
- Only the screen codes 0 to 63 have large letters: A to Z, digits and punctuation, without lower case and graphics.
- While the font is switched on, small letters cannot be shown. Change `$D018` between the lines of text, as the example does for its two fonts.
- The colors stand still while the letters move. A color for each letter means moving the color RAM too.
- Keep the interrupts off while the character ROM is switched in, because the I/O chips are not there.
- `SPEED` MUST be 1, 2, 4 or 8.
- At the edge of a letter the neighbors count as empty, so lines that should join two letters get round ends. Scale2x itself repeats the edge pixel there.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- Both fonts were compared with a model on the PC that reads VICE's file of the character ROM: 0 wrong pixels in 64 letters each. The program adds up all bytes of both fonts and goes on only when the sums are those of the model.
- `scripts/test-vice.ps1` runs the program and checks the raster lines. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with one wrong instruction in the corner rule fails the test, as it should.

## links
- a scroller with small letters: [scrolltext.md](scrolltext.md)
- large letters as sprites on a wave: [sprite-wave.md](sprite-wave.md)
- your own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- the letters in the ROM: [../charset/chargen-primary.md](../charset/chargen-primary.md)

## sources
- Andrea Mazzoleni: [Scale2x, the algorithm](https://www.scale2x.it/algorithm), made in 2001 for AdvanceMAME. The rule for the corners.
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The program is this repository's own. The shapes of the letters come from the character ROM of the C64, which the program reads while it runs.
