---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "XFLI: hires FLI over eight multicolor sprites, with a new sprite color every second line."
keywords: [XFLI, XIFLI, extended FLI, multicolor sprites under FLI, 192 pixels, late bad line]
---

# XFLI: hires FLI over multicolor sprites
XFLI puts eight multicolor sprites under a hires FLI bitmap. The picture is 192 pixels wide, and each group of 8 × 1 pixels gets three colors from the sprites and two from the bitmap. This page explains where the colors come from and how the few free cycles are used.

## facts
- XFLI has a [hires FLI](afli.md) bitmap, with two new colors in every 8 × 1 pixels. Under it lie eight multicolor sprites side by side.
- The sprites cover 192 pixels and add three colors under each group of 8 × 1: two that all sprites share, and the sprite's own.
- As in [SHFLI](shfli.md), the [bad line](../concepts/vic-bad-lines.md) starts late, at column 12. The CPU gets 16 cycles per line.
- 12 of them go to `$D018` and `$D011`. In the other 4, the program loads a value on one line and stores it on the next. That gives one new sprite color every second line.

| bitmap pixel | sprite pixels | color from |
|---|---|---|
| `1` | any | matrix of the line, high nibble |
| `0` | `00` | matrix of the line, low nibble |
| `0` | `01` | `$D025` |
| `0` | `10` | `$D027`–`$D02E` |
| `0` | `11` | `$D026` |

## pictures
![Test pattern of 192 pixels in many colors, and a gray bar at the left](../images/xfli.png)

Columns 16–19, lines 9–24, eight times larger. Two pixels in each cell are bitmap `1`. The rest shows the sprite, or bitmap color `0`:

![Cells with one narrow stripe, new on every line, and wider blocks from the sprites](../images/xfli-zoom.png)

The gray bar is the FLI bug, in columns 12–14. Column 15 is not used.

## lookup — how the 4 cycles are used
| lines, in rounds of 42 | work |
|---|---|
| 0 | load the next Y |
| 1–8 | store it in one sprite each |
| 9–41 | load a color, store it, load the next, … |

## facts — memory
- Double-high sprites show each row on two lines. FLI shows eight matrices in turn, and each has its own sprite pointers. So 64 sprites are enough for the whole picture, and the program writes no pointers.
- The sprites lie in parts of the bitmap and the matrices that are not seen.

XFLI files, `.xfl`, are 192 × 167 pixels. They have a table that names a color register and a color for every second line. XIFLI is two pictures in turn, by its name on C64-Wiki.

## examples
The whole program: [../examples/display-modes/xfli.asm](../examples/display-modes/xfli.asm)

The most important lines:

```kickass excerpt
.const DELAY = 220
.const COL   = 16                   // left column of the picture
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
        .if (loads(y)) {
            ldx #value(y + 1)
            nop
        } else .if (register(y) != 0) {
            stx register(y)         // before the beam reaches the picture
        } else {
            nop
            nop
        }
        lda #matrix(y + 1) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + y, 8)
        sta $d011                   // the bad line starts here, at column 12
    }
    lda #$7b                        // ECM with bitmap: black below the picture
    sta $d011
    lda #$08
    sta $d018
// ...
// ---- what the 4 cycles of each line are used for, in a pattern of 42 lines ----
// line 0: load the new Y; 1-8: move the sprites 42 lines down; 9-41: load a color, store it, ...
.function loads(y) { .var n = mod(y, 42); .return n == 0 || (n > 8 && mod(n, 2) == 1) }
.function number(y) { .return floor(y / 42)*16 + (mod(y, 42) - 10) / 2 }
.function register(y) {
    .var n = mod(y, 42)
    .if (n == 0 || loads(y)) .return 0
    .if (n <= 8) .return y < 126 ? $d001 + (n - 1)*2 : 0
    .return $d025 + mod(number(y), 10)
}
.function value(y) {
    .if (mod(y, 42) <= 8) .return SPRY + (floor(y / 42) + 1)*42
    .return mod(number(y)*3 + 2, 16)
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels, including the gray bar.
- A copy with `DELAY` = 219 fails the test, as it should.

## links
- why a late bad line gives time: [shfli.md](shfli.md)
- hires FLI alone, in full width: [afli.md](afli.md)
- what sprites cost: [../sprites/cost.md](../sprites/cost.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- file layout: [RECOIL source](https://sourceforge.net/p/recoil/code/ci/master/tree/recoil.fu), `DecodeXfl` — MIT
- name: c64-wiki.com, [Graphics Modes](https://www.c64-wiki.com/wiki/Graphics_Modes) — GFDL
