---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Four ways to mix hires bitmap colors: checkerboard, inverted, line pairs, four colors."
keywords: [DCM, ALM, checkerboard dither, RGBA demo, 136 colors, PAL delay line, frame blending]
---

## facts
All four methods use an ordinary hires bitmap. They need two screens at most and one `$D018` write per frame, so almost all CPU time stays free.

| band in the example | bitmap pattern | screen 0 | screen 1 | colors per cell |
|---|---|---|---|---:|
| 0 static checkerboard | `$AA`, `$55` | a, b | the same | 2 |
| 1 inverted checkerboard | `$AA`, `$55` | a, b | b, a | 2 |
| 2 alternating lines | `$FF`, `$00` | a, b | the same | 2 |
| 3 four colors | `$AA`, `$55` | a, b | c, d | 4 |

- Band 1 inverts the checkerboard without touching the bitmap: screen 1 holds the same two colors with the nibbles swapped.
- Band 1 is called DCM (Dynamic Chequerboard Method) and band 2 ALM (Alternate Line Method) in [../concepts/color-mixing.md](../concepts/color-mixing.md).
- Two colors give 136 mixes: 120 pairs plus the 16 plain colors.
- The mix belongs to a whole 8 × 8 cell, so resolution is 40 × 25 when every cell has its own mix.
- Seen in a demo: *RGBA* by DaCapo (2011) uses a static checkerboard with a separate color pair per cell. Its name does not mean an alpha channel; we saw no transparency in it.

## pictures
| frame 1 | frame 2 | mean of both |
|---|---|---|
| ![Four bands of patterned cells](../images/hires-mix-1.png) | ![The same bands in the next frame](../images/hires-mix-2.png) | ![The bands mixed](../images/hires-mix-eye.png) |

One cell from each band, twelve times larger. Bands 0–2 mix white and cyan; band 3 mixes four colors.

| band | frame 1 | frame 2 | mean of both |
|---|---|---|---|
| 0 static checkerboard | ![Band 0, frame 1](../images/hires-mix-band0-1.png) | ![Band 0, frame 2](../images/hires-mix-band0-2.png) | ![Band 0, mean](../images/hires-mix-band0-eye.png) |
| 1 inverted checkerboard | ![Band 1, frame 1](../images/hires-mix-band1-1.png) | ![Band 1, frame 2](../images/hires-mix-band1-2.png) | ![Band 1, mean](../images/hires-mix-band1-eye.png) |
| 2 alternating lines | ![Band 2, frame 1](../images/hires-mix-band2-1.png) | ![Band 2, frame 2](../images/hires-mix-band2-2.png) | ![Band 2, mean](../images/hires-mix-band2-eye.png) |
| 3 four colors | ![Band 3, frame 1](../images/hires-mix-band3-1.png) | ![Band 3, frame 2](../images/hires-mix-band3-2.png) | ![Band 3, mean](../images/hires-mix-band3-eye.png) |

Only band 1 is even in the mean. In the other bands the pixels keep different colors, and the eye or the PAL signal must do the rest of the mixing.

## facts — flicker
Measured from the two frames of the example, as change in brightness between frames (0–255, colors of [../colors/palette.md](../colors/palette.md)):

| band | mean change per pixel | mean change per cell | largest change per cell |
|---|---:|---:|---:|
| 0 static checkerboard | 0 | 0 | 0 |
| 1 inverted checkerboard | 71.8 | 0 | 0 |
| 2 alternating lines | 0 | 0 | 0 |
| 3 four colors | 17.6 | 9.6 | 29.3 |

- Band 1 changes every pixel, but the brightness of a whole cell stays constant.
- Band 3 keeps the change small by choosing colors that are neighbors in brightness and crossing them: frame 0 shows the darker of one pair with the lighter of the other, and frame 1 the opposite.
- Brightness order, dark to light: 0, 6, 9, 2, 11, 4, 8, 14, 12, 5, 10, 3, 15, 13, 7, 1. In this palette 2/11, 4/8, 5/10 and 3/15 are practically equal.

## examples
```kickass
// Four ways to mix colours in a hires bitmap, one per band of five character rows.
// All of them only need two screens and one $d018 write per frame.
.const SCREEN0 = $4000
.const SCREEN1 = $4400
.const BITMAP  = $6000
// Colours from dark to light.
.var light = List().add(0, 6, 9, 2, 11, 4, 8, 14, 12, 5, 10, 3, 15, 13, 7, 1)

BasicUpstart2(start)

        * = $0810 "Code"
start:  sei
        lda #$7f
        sta $dc0d
        lda $dc0d
        lda #0
        sta $d020
        sta $d015
        lda #$3b                        // bitmap mode
        sta $d011
        lda #$c8                        // hires
        sta $d016
        lda #$c6                        // VIC bank 1: $4000-$7fff
        sta $dd00
        lda #$08                        // screen $4000, bitmap $6000
        sta $d018
        lda #<irq
        sta $0314
        lda #>irq
        sta $0315
        lda #251
        sta $d012
        lda #1
        sta $d01a
        asl $d019
        cli
main:   inc $02                         // irregular load
        lda $02,x
        inx
        jmp main

//! run: cycles=9000000
irq:    asl $d019               //! pal: line=251 hits>=250
        lda $d018
        eor #$10                        // screen $4000 <-> $4400
        sta $d018
frameend:                       //! image: pal=72029f1fa2e9a72b,d2cb765f61bb1961
                                //! picture: images/hires-mix-1.png frame=1
                                //! picture: images/hires-mix-2.png frame=2
                                //! blend: images/hires-mix-eye.png from=images/hires-mix-1.png,images/hires-mix-2.png
                                //! zoom: images/hires-mix-band0-1.png from=images/hires-mix-1.png area=176,35,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band0-2.png from=images/hires-mix-2.png area=176,35,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band0-eye.png from=images/hires-mix-eye.png area=176,35,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band1-1.png from=images/hires-mix-1.png area=176,83,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band1-2.png from=images/hires-mix-2.png area=176,83,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band1-eye.png from=images/hires-mix-eye.png area=176,83,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band2-1.png from=images/hires-mix-1.png area=176,131,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band2-2.png from=images/hires-mix-2.png area=176,131,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band2-eye.png from=images/hires-mix-eye.png area=176,131,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band3-1.png from=images/hires-mix-1.png area=176,179,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band3-2.png from=images/hires-mix-2.png area=176,179,8,8 scale=12 grid=1x1
                                //! zoom: images/hires-mix-band3-eye.png from=images/hires-mix-eye.png area=176,179,8,8 scale=12 grid=1x1
        jmp $ea81

// Pair n of the 136 pairs with a <= b, as screen byte a * 16 + b.
.function pairs() {
        .var l = List()
        .for (var a = 0; a < 16; a++) .for (var b = a; b < 16; b++) .eval l.add(a * 16 + b)
        .return l
}
// Four colours: two neighbours in brightness from each end, crossed between the frames.
.function quads(f) {
        .var l = List()
        .for (var i = 0; i < 15; i++) .for (var j = i; j < 15; j++) {
            .eval l.add(light.get(i + f) * 16 + light.get(j + 1 - f))
        }
        .return l
}
.var pair = pairs()
.var quad = List().add(quads(0), quads(1))

// Byte for cell c (0-199) of band b in frame f.
.function cell(b, c, f) {
        .if (b == 3) .return c < 120 ? quad.get(f).get(c) : 0
        .if (c >= 136) .return 0
        .var p = pair.get(c)
        .return b == 1 && f == 1 ? mod(p, 16) * 16 + floor(p / 16) : p
}
.macro Screen(f) {
        .for (var r = 0; r < 25; r++) .for (var x = 0; x < 40; x++) {
            .var b = floor(r / 6)
            .byte mod(r, 6) == 5 || b > 3 ? 0 : cell(b, mod(r, 6) * 40 + x, f)
        }
}
        * = SCREEN0 "Screen 0"
        Screen(0)
        * = SCREEN1 "Screen 1"
        Screen(1)
        * = BITMAP "Bitmap"
        // Bands 0, 1, 3: checkerboard. Band 2: alternating lines.
.for (var r = 0; r < 25; r++) .for (var x = 0; x < 40; x++) .for (var y = 0; y < 8; y++) {
        .byte floor(r / 6) == 2 ? (mod(y, 2) == 0 ? $ff : $00) : (mod(y, 2) == 0 ? $aa : $55)
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. The picture is taken before any video signal exists, so blending by a PAL signal or a screen is not part of it.
- `scripts/test-vice.ps1` assembles and runs the example. `image:` locks both frames, and `line=` states where the interrupt runs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Before the images were locked, both frames were compared with a separate model of the four bands: 0 wrong pixels of 64,000 in each frame.
- The flicker table comes from the same two frames. The test does not repeat it.
- The test was seen to fail on a copy with one bitmap pattern changed.
- *RGBA* was run in VICE and sampled at three points: bitmap mode (`$D011` = `$3B`) and two-color checkerboards that change from cell to cell.

## links
- three colors over three frames: [rgbx.md](rgbx.md)
- color mixing: [../concepts/color-mixing.md](../concepts/color-mixing.md)
- interlaced FLI: [ifli.md](ifli.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- PAL line blending: [Old VIC-II Colors and Color Blending](https://ilesj.wordpress.com/2016/03/30/old-vic-ii-colors-and-color-blending/), Ilkka Sjöstedt, 2016
- *RGBA* by DaCapo, Evoke 2011: [scene.org](https://files.scene.org/view/parties/2011/evoke11/wild/rgba.prg), [Pouët](https://www.pouet.net/prod.php?which=57524)
