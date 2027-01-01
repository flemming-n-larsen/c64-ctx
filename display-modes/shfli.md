---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "SHFLI: hires FLI under two sprite layers, eight sprites and a bad line on every line."
keywords: [SHFLI, SHIFLI, SHF-XL, super hires FLI, FLI with sprites, late bad line]
---

# SHFLI: hires FLI under two layers of sprites
SHFLI is Super Hires with new bitmap colors on every line. Eight sprites and a bad line leave almost no time, so the program starts each bad line late. This page explains that trick, what it costs, and how 64 sprites are shown without writing a pointer.

## facts
- SHFLI is [Super Hires](sh.md) with its bitmap in hires FLI, [AFLI](afli.md). Two of the four colors are new on every line.
- Eight sprites and a whole [bad line](../concepts/vic-bad-lines.md) leave the CPU 1 cycle per line. SHFLI starts the bad line **late**, at column 12. The VIC-II then reads only the last 28 characters, and the CPU gets 16 cycles.
- 16 cycles are just enough. `LDA #` + `STA` for `$D018` and `$D011` take 12, and one `STY` moves one sprite down for the next row.
- The price is width: nothing new can be shown left of column 12, and columns 12–14 have the FLI bug. That leaves room for a picture of 96 pixels, from column 15.

| | free cycles | from–to |
|---|---:|---|
| line with 8 sprites | 44 | 11–54 |
| the same with a bad line from column 12 | 16 | 11–26 |

## pictures
![A gray ball in front of a sky with thin color lines, and a gray bar at the left](../images/shfli.png)

The gray bar is the FLI bug. The edge of the ball, eight times larger:

![Fine gray dots of the ball, and a new sky color on every line](../images/shfli-zoom.png)

The ball has one color from each source. The sky is made of the `0` pixels of the bitmap:

| pixel | color from | in the example |
|---|---|---|
| upper sprites | `$D027`–`$D02A` | ![white](../images/color-1.png) white |
| lower sprites | `$D02B`–`$D02E` | ![medium gray](../images/color-c.png) medium gray |
| bitmap `1` | matrix of the line, high nibble | ![dark gray](../images/color-b.png) dark gray |
| bitmap `0` | matrix of the line, low nibble | line 60 ![purple](../images/color-4.png) purple<br>61 ![red](../images/color-2.png) red |

## facts — 64 sprites without writing a pointer
- FLI shows another matrix on each of 8 lines, and every matrix has its own eight sprite pointers. So eight sets of sprites are shown in turn.
- Sprite rows repeat after 21 lines, and matrices after 8. Together they repeat only after 168 lines, so no row of a sprite is needed twice before that.
- One line is lost, because the VIC-II reads the pointers at the end of the line before. The picture has 167 lines.
- The 64 sprites lie in parts of the bitmap and the matrices that are not seen.

## lookup — formats
From the RECOIL decoders:

| file | size | content |
|---|---|---|
| `.shf` | 96 × 167 | SHFLI; one color for each sprite layer |
| `.sif`, SHIFLI | 96 × 167 | two SHFLI pictures in turn |
| `.shx`, SHF-XL | 144 × 168 | six sprites side by side, one layer |

## constraints
- The program uses every cycle between the lines. It can do nothing else while the picture is drawn.

## examples
The whole program: [../examples/display-modes/shfli.asm](../examples/display-modes/shfli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 220
.const COL   = 15                   // left column of the picture
.const LINES = 167
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 52                   // first line of the picture
.const SPRY  = FIRST - 1
// ...
stable:
    lda #$3b
    sta $d011
    lda #SPRY
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:
    .for (var y = 0; y < LINES; y++) {      // 16 cycles per line are free, 11-26
        lda #matrix(y + 1) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + y, 8)
        .if (sprite(y) >= 0) {
            sty $d001 + sprite(y)*2 // one sprite per line is moved 21 lines down
        } else .if (mod(y, 21) == 0) {
            ldy #SPRY + 21 + y
            nop
        } else {
            wait(4)
        }
        sta $d011                   // the bad line starts here, at column 12
    }
    lda #$7b                        // ECM with bitmap: black below the picture
    sta $d011
    lda #$08
    sta $d018
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels, including the gray bar.
- A copy with `DELAY` = 219 fails the test, as it should.

## links
- without FLI: [sh.md](sh.md)
- sprites under the bitmap instead: [xfli.md](xfli.md)
- FLI and its bug: [fli.md](fli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeShf`, `DecodeC64Sif`, `DecodeShx` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
