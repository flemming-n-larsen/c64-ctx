---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Begin a demo on the blue BASIC screen: letters fall, and black closes over screen and border."
keywords: [demo start, BASIC screen, start screen, blue screen, transition, falling letters, opening effect, intro]
---

# Start from the BASIC screen
Many demos begin on the blue screen with `READY.` and `RUN`, just as the user left it. For a moment nothing happens, and then the screen comes alive. Here are two ways to do it: with the characters themselves, and with a copy of the screen as a bitmap, where every pixel can move.

## facts
- After `RUN` the screen belongs to your program. As long as it writes nothing to the screen, the colors and the VIC, nobody sees that it has taken over. The KERNAL and its interrupt can go without a trace.
- The effect starts from what is on the screen, whatever it is. The user may have typed something, or changed the colors. So read `$D020`, `$D021` and the color of the text in `$0286`.
- The color of an empty place cannot be seen, so it may be another one than that of the text. Give those places the color of the text before a letter moves there.
- You can also draw the whole screen again as a bitmap, and switch to it below the last row. Take the letters from the character ROM, and the copy is the same, pixel for pixel. Then the effect is free of rows and columns.
- Drawing with EOR does two jobs. The same routine draws a letter and takes it away again, also when it lies over another one.
- Black over the screen takes one register: `$D021` in text mode when the letters are gone. In a bitmap the colors come from the cells, so there `$D011` chooses an [invalid mode](../graphics/screen-modes.md), which is black.

## lookup
### The two ways
| | with characters | with a copy as a bitmap |
|---|---|---|
| how letters move | 8 pixels at a time | 1 pixel at a time |
| what moves | a whole column | each letter for itself |
| time for the work in each frame | ends before the top of the picture | the same, with 9 letters at a time |
| memory | the program | the program, 9 KB for the bitmap and its colors, 4 KB for the list of letters and the character set |
| from the first frame to black | 4.1 s | 5.9 s, with the 66 letters of a screen with `RUN` |

### Memory of the version with a bitmap
| address | what |
|---|---|
| `$0801`–`$0E21` | program |
| `$5C00`–`$5FE7` | colors of the cells |
| `$6000`–`$7F3F` | bitmap |
| `$8000`–`$87FF` | column and row of each letter |
| `$8800`–`$8FFF` | copy of the character set |

### The writes for black
| | cycle on which the first write begins |
|---|---|
| with a main program of short instructions | 54–58 |
| with a main program of `INC $C000,X` | up to 61 |

Both are in the border between two lines, and no line had two colors in any picture.

## pictures
| nothing has changed yet | each column falls |
|---|---|
| ![The BASIC start screen with READY and RUN](../images/basic-start-1.png) | ![The letters of the BASIC screen, scattered downwards](../images/basic-start-2.png) |

| black closes over screen and border | the version with a bitmap: letters fall one by one and pile up |
|---|---|
| ![A blue band between two black areas](../images/basic-start-3.png) | ![Half of the letters are on their way down, and others lie in two rows at the bottom](../images/basic-copy-2.png) |

## examples
### With characters
The whole program: [../examples/effects/basic-start.asm](../examples/effects/basic-start.asm)

Empty places get the color of the text, and the colors are kept:

```kickass excerpt
        lda $0400 + i*250,x
        cmp #' '
        bne skip
        lda $0286               // the color that BASIC writes with
        sta $d800 + i*250,x
```

A column moves down by one row:

```kickass excerpt
    .for (var row = 24; row > 0; row--) {
        lda $0400 + (row - 1)*40,x
        sta $0400 + row*40,x
    }
    lda #' '
    sta $0400,x
```

Two interrupts make the black. This one ends the picture, and the other one begins it in the same way. `SCREEN` is `$D021` and `SHUT` is 0:

```kickass excerpt
    ldx #SHUT
    ldy #0
    .fill 14, NOP
off:
    stx SCREEN
    sty $d020
```

The line of the next interrupt goes past 255. Then bit 8 comes first:

```kickass excerpt
    lda $d011                   // bit 8 of the line comes first. With $D012 first, the old bit 8 and the
    and #$7f                    // new line can fit the beam, and an interrupt comes in the wrong place
    bcc !+
    ora #$80
!:  sta $d011
    pla
    sta $d012
```

### With a copy as a bitmap
The whole program: [../examples/effects/basic-copy.asm](../examples/effects/basic-copy.asm). It imports the black from the first one.

The character set is the one on the screen now, with capitals or with small letters:

```kickass excerpt
    lda $d018                   // capitals, or small letters?
    and #2
    asl
    asl
    ora #$d0
    sta from+1
    lda #$33                    // the character ROM
    sta $01
```

One letter, drawn or taken away:

```kickass excerpt
!:  lda glyph: $ffff,x
    eor (p),y
    sta (p),y
    inx
    cpx #8
    beq done
    iny
    cpy #8
    bne !-
```

`main` is free in both programs. A demo can [load its first part](../drive/irq-loader.md) there while the letters fall.

## constraints
- The line of an interrupt for black MUST NOT be a bad line. The program moves it one line further when `line & 7` is 3.
- While black closes, no other interrupt may come, and the handler MUST come straight from `$FFFE`.
- With more than 9 letters at a time the work is not done when the picture begins. Letters near the top can then flicker.
- The first part that is loaded MUST NOT go where the bitmap, its colors or the lists are.
- Sprites that are still on from before are not turned off. They would move the two writes to other cycles.
- The user's screen can have up to 1000 letters. With a bitmap the letters fall 9 at a time, so a full screen takes much longer.
- PAL only: the lines and cycles are made for it.

## verification
- Covers: both programs from the BASIC screen to black, on PAL in VICE. Real hardware and NTSC have not been run.
- The first program checks that every place is empty at the end. The second one counts the pixels of the bitmap before and after the fall. The numbers must be the same, so each letter has only moved.
- Both check that the work in each frame ended before the first row of the picture.
- The screen was compared before the program began and after it had taken over. All 384 × 272 pixels were the same in both programs. The copy was also the same for a screen with small letters, reversed characters and all 16 colors.
- Pictures from 15 moments of the closing in the first program and 16 in the second were checked line by line, outside the test.
- `scripts/test-vice.ps1` runs both programs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with 14 letters at a time fails the test, as it should.

## links
- the letters as fireworks: [fireworks.md](fireworks.md)
- load the first part meanwhile: [multi-part.md](multi-part.md)
- raster interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- fades for the next step: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- bitmaps: [../graphics/screen-modes.md](../graphics/screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the examples of this page.
- The code is this repository's own.
