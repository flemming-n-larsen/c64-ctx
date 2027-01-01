---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Tech-tech: each raster line of a picture has its own x position, 0-63 pixels, tested code."
keywords: [tech-tech, techtech, swing, horizontal sine, wide wave, character set switch]
---

## facts
- A tech-tech picture moves sideways like a wave, with a different x position on every raster line.
- `$D016` can move a line only 0–7 pixels. For the rest, the picture is stored several times, each copy 8 pixels further to the right, and each line shows the copy it needs.
- Each copy is a character set. The VIC-II reads character shapes directly on every line, so `$D018` can change the set on every line. No extra bad lines are needed.
- The picture must use its character codes in order (0, 1, 2 …), so that moving the shapes one character moves the picture 8 pixels.
- Eight sets fill a 16 KB VIC bank and give 0–63 pixels. The example uses only characters 0–127, and keeps the screen in the free half of the first set.

## facts — the other method
- Screen RAM addresses are read only on bad lines. If the copies are screens instead of character sets, every line must be made a bad line, as in [../display-modes/fli.md](../display-modes/fli.md). The leftmost 3 columns then show the FLI bug, and most of the CPU time is gone.

## pictures
| one moment | later |
|---|---|
| ![Three rows of text bent sideways like a wave](../images/swing-1.png) | ![The same text with the wave moved](../images/swing-2.png) |

Four times larger. Every line is a normal line of the text, only moved:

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
.const LINE  = 80               // stable raster: irq1 here, irq2 on the next line
.const ROW   = 4                // rows 4-6 hold the picture
.const FIRST = 51 + ROW*8       // its first raster line, a bad line
.const COUNT = 24
.const DELAY = 10
.const PAD   = 1
.const BANK  = $4000            // eight character sets, one per 8 pixels
.const SCREEN = $4400           // in the unused half of the first set
.const from  = $f7
.const to    = $f9
.const offset = $c000
// ...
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
    rts
```

## constraints
- The code writes both registers before the visible part of each line. On a bad line it has 20 cycles for this.
- The start must be right within a few cycles. `DELAY` = 10 works with `PAD` 0, 1 and 2. `DELAY` = 11 with `PAD` = 1 starts 5 cycles later and gives wrong pixels on the bad lines.
- The picture must be 8 columns narrower than the screen when all 64 positions are used.
- For a larger movement, use a smaller picture or a second VIC bank.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the raster position. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that places each line of the text at its position in the table: 0 wrong pixels in the 24 lines in 6 frames, with positions from 0 to 63. The test does not repeat this, because the picture changes every frame.
- The test was seen to fail on a copy that starts one line later.

## links
- up and down at the same time: [bent-picture.md](bent-picture.md)
- the same up and down: [fpp.md](fpp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)
- wave text: [dycp.md](dycp.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- technique: Pasi Ojala, [C= Hacking 7](http://www.ffd2.com/fridge/chacking/c=hacking7.txt), "Tech-tech - more resolution to vertical shift"
- method with screens: Compyx, [TechTech (using FLI routine)](https://codebase64.net/doku.php?id=base:techtech_fli) — CC BY-NC-SA 4.0
