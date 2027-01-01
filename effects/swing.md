---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Tech-tech: each raster line of a picture has its own x position, 0-63 pixels, tested code."
keywords: [tech-tech, techtech, swing, horizontal sine, wide wave, character set switch]
---

# Tech-tech: a picture that swings sideways
Bend a picture or a text into a wide horizontal wave, with a different position on every raster line. The page shows how to move each line by 0 to 63 pixels, although the scroll register alone can only do 7.

## facts
- A tech-tech picture moves sideways like a wave, with a different x position on every raster line.
- `$D016` can move a line only 0–7 pixels. To move further, store the picture several times, each copy 8 pixels further to the right. Each line then shows the copy it needs.
- Each copy is a character set. The VIC-II reads character shapes directly on every line, so you can choose another set with `$D018` on every line. This needs no extra bad lines.
- The picture must use its character codes in order (0, 1, 2 …). Moving the shapes by one character then moves the picture 8 pixels.
- Eight sets fill a 16 KB VIC bank and give 0–63 pixels. The example uses only characters 0–127, and keeps the screen in the free half of the first set.

## facts — the other method
- You can also store the copies as screens instead of character sets. Screen RAM addresses are read only on bad lines, so every line must then be made a bad line, as in [../display-modes/fli.md](../display-modes/fli.md).
- With this method the leftmost 3 columns show the FLI bug, and most of the CPU time is gone.

## pictures
| one moment | later |
|---|---|
| ![Three rows of text bent sideways like a wave](../images/swing-1.png) | ![The same text with the wave moved](../images/swing-2.png) |

Here the picture is four times larger. Every line is a normal line of the text that has only been moved:

![Enlarged text where each pixel line has its own offset](../images/swing-zoom.png)

| wanted position | character set | XSCROLL | `$D018` | `$D016` |
|---:|---:|---:|---|---|
| 3 | 0 | 3 | `$10` | `$0B` |
| 21 | 2 | 5 | `$14` | `$0D` |
| 63 | 7 | 7 | `$1E` | `$0F` |

## examples
The whole program: [../examples/effects/swing.asm](../examples/effects/swing.asm)

The most important lines:

```kickass excerpt
stable:
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    .for (var i = 0; i < COUNT; i++) {
        lda set,x               // 4 cycles
        sta $d018               // 4
        lda scroll,x            // 4
        sta $d016               // 4
        inx                     // 2
        .if ((i & 7) == 0) {
            nop                 // bad line: the VIC takes the rest
        } else {
            .fill 21, NOP       // 18 + 45 = 63 cycles
            bit $00
        }
    }
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
// ...
waves:                          // tables for the next frame
    lda phase
    sta $fb
    ldx #0
!:  ldy $fb
    lda sine,y
    sta offset,x
    and #7
    ora #8
    sta scroll,x
    lda sine,y
    lsr
    lsr
    lsr
    asl
    ora #$10                    // screen at BANK + $0400
    sta set,x
    lda $fb
    clc
    adc #2
    sta $fb
    inx
    cpx #COUNT
    bne !-
```

## constraints
- The code writes both registers before the visible part of each line starts. On a bad line it has 20 cycles for this.
- The code must start at the right time, within a few cycles. `DELAY` = 10 works with `PAD` 0, 1 and 2. `DELAY` = 11 with `PAD` = 1 starts 5 cycles later and gives wrong pixels on the bad lines.
- If you use all 64 positions, the picture must be 8 columns narrower than the screen.
- For a larger movement, use a smaller picture or a second VIC bank.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster position. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places each line of the text at its position in the table: 0 wrong pixels in the 24 lines in 6 frames, with positions from 0 to 63. The test does not repeat this, because the picture changes every frame.
- A copy that starts one line later fails the test, as it should.

## links
- a picture that also bends up and down: [bent-picture.md](bent-picture.md)
- the same kind of effect, but up and down: [fpp.md](fpp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- text on a wave: [dycp.md](dycp.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 7](http://www.ffd2.com/fridge/chacking/c=hacking7.txt), "Tech-tech - more resolution to vertical shift"
- method with screens: Compyx, [TechTech (using FLI routine)](https://codebase64.net/doku.php?id=base:techtech_fli) — CC BY-NC-SA 4.0
