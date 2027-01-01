---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Full-screen plasma in text mode, 50 updates per second, with tested code."
keywords: [plasma, sine sum, dither characters, text mode effect, double buffer]
---

## facts
- A plasma is the sum of sine waves. Here every character cell gets one wave value for its column plus one for its row.
- The sum is written straight to screen RAM as a character code. The character set turns the number into brightness: character `n` is a dither pattern.
- The patterns go from dark to bright and back to dark, so there is no visible edge where the numbers wrap.
- Both waves stay below 128, so the sum never sets carry and one `CLC` per column is enough.
- Two screens are used: one is shown while the other is drawn, so a half-drawn picture is never seen.

## lookup — time
| event in the example | raster line (PAL) |
|---|---:|
| drawing starts | 252 |
| drawing is finished | 189, in the next frame |

One cell takes 13 cycles in the unrolled loop. All 1000 cells and the waves take about four fifths of a frame.

## pictures
| one moment | later |
|---|---|
| ![Blue diagonal bands with dithered edges](../images/plasma-1.png) | ![The bands in another shape](../images/plasma-2.png) |

## examples
```kickass
// Plasma: the sum of two sine waves in every character, 40 x 25, one update per frame.
BasicUpstart2(start)
//! run: cycles=8000000

.const CHARS = $3000            // character n is a dither pattern with brightness n
.const waveX = $c000            // 40 values
.const waveY = $c030            // 25 values

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    lda #14                     // one color; the pattern makes the shades
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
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
    lda screens                 // show the screen that is ready
    eor #1
    sta screens
    tax
    lda pointer,x
    sta $d018
finished:                       //! pal: line=252 hits>=100
                                //! picture: images/plasma-1.png cycles=8000000
                                //! picture: images/plasma-2.png cycles=8900000
    inc phase1                  // move the waves
    dec phase2
    dec phase2
    ldy phase1
    ldx #0
!:  lda sine,y
    sta waveX,x
    tya
    clc
    adc #5
    tay
    inx
    cpx #40
    bne !-
    ldy phase2
    ldx #0
!:  lda sine,y
    sta waveY,x
    tya
    clc
    adc #7
    tay
    inx
    cpx #25
    bne !-
    lda screens                 // draw into the hidden screen
    beq !+
    jmp low
!:
    fill($2400)
low:
    fill($0400)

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
done:                           //! pal: line=189 hits>=100
    jmp $ea81

screens: .byte 0
pointer: .byte $1c, $9c         // screens $0400 and $2400, characters $3000
phase1: .byte 0
phase2: .byte 0
    .align $100
sine:   .fill 256, round(63.5 + 63.5*sin(toRadians(i*360/256)))

* = CHARS "Dither characters"
.var bayer = List()
.for (var y = 0; y < 8; y++) .for (var x = 0; x < 8; x++) {
    .var v = 0
    .for (var b = 0; b < 3; b++) {
        .var p = (x >> b) & 1
        .var q = (y >> b) & 1
        .eval v = v + ((((p ^ q) << 1) | q) << (4 - 2*b))
    }
    .eval bayer.add(v)
}
.for (var n = 0; n < 256; n++) {
    .var level = n < 128 ? n/2 : (255 - n)/2       // dark, bright, dark again
    .for (var y = 0; y < 8; y++) {
        .var v = 0
        .for (var x = 0; x < 8; x++) .eval v = v*2 + (bayer.get(y*8 + x) < level ? 1 : 0)
        .byte v
    }
}
```

## constraints
- Change the numbers added in the two wave loops (5 and 7) for longer or shorter waves, and the `INC`/`DEC` lines for speed.
- Color RAM can hold a second pattern, but there is little time left to change it in the same frame.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks the lines where drawing starts and ends. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model of the waves and patterns: 0 wrong pixels of 64,000 in 6 frames. The test does not repeat this, because the picture changes every frame.
- The test was seen to fail on a copy that starts one line later.

## links
- smaller blocks, 4 × 1 pixels, in 16 colors: [line-plasma.md](line-plasma.md)
- fire in the same style: [fire.md](fire.md)
- custom characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- faster loops: [../optimization/INDEX.md](../optimization/INDEX.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- other plasma methods: codebase64.net, [Demo Programming](https://codebase64.net/doku.php?id=vic:demo_programming) — CC BY-NC-SA 4.0
