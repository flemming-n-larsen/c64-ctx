---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Full-screen plasma in text mode, 50 updates per second, with tested code."
keywords: [plasma, sine sum, dither characters, text mode effect, double buffer]
---

# Plasma in text mode
Soft bands of color that bend and flow over the whole screen. This version runs in ordinary text mode and draws a new picture 50 times per second.

## facts
- A plasma is made by adding sine waves. Here each character cell adds one wave value for its column to one for its row.
- The sum goes straight to screen RAM as a character code. The character set turns that number into brightness, because character `n` is a dither pattern.
- The patterns go from dark to bright and back to dark, so you see no edge where the numbers wrap.
- Both waves stay below 128. The sum therefore never sets carry, and one `CLC` per column is enough.
- The program draws on one screen while the other is shown, so you never see a half-drawn picture.

## lookup — time
| event in the example | raster line (PAL) |
|---|---:|
| drawing starts | 252 |
| drawing is finished | 189, in the next frame |

The unrolled loop needs 13 cycles per cell. All 1000 cells and the waves together take about four fifths of a frame.

## pictures
| one moment | later |
|---|---|
| ![Blue diagonal bands with dithered edges](../images/plasma-1.png) | ![The bands in another shape](../images/plasma-2.png) |

## examples
The whole program: [../examples/effects/plasma.asm](../examples/effects/plasma.asm)

The most important lines:

```kickass excerpt
.const CHARS = $3000            // character n is a dither pattern with brightness n
.const waveX = $c000            // 40 values
.const waveY = $c030            // 25 values
// ...
.macro fill(screen) {
    ldx #39
column:
    lda waveX,x                 // row 0
    clc                         // both waves are below 128: no carry later
    adc waveY
    sta screen,x
    .for (var r = 1; r < 25; r++) {
        lda waveX,x             // 4 cycles
        adc waveY + r           // 4
        sta screen + r*40,x     // 5
    }
    dex
    bmi ready
    jmp column
ready:
    jmp done
}
```

## constraints
- To make the waves longer or shorter, change the numbers that the two wave loops add (5 and 7). The `INC`/`DEC` lines set the speed.
- Color RAM can hold a second pattern, but the frame has little time left for changing it.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the lines where drawing starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the waves and patterns: 0 wrong pixels of 64,000 in 6 frames. The test does not repeat this, because the picture changes every frame.
- A copy that starts one line later fails the test, as it should.

## links
- smaller blocks, 4 × 1 pixels, in 16 colors: [line-plasma.md](line-plasma.md)
- fire in the same style: [fire.md](fire.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- faster loops: [../optimization/README.md](../optimization/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- other plasma methods: codebase64.net, [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
