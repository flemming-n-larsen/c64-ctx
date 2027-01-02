---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Multicolor FLI in all 40 columns: one sprite lies over the FLI bug and shows the picture there."
keywords: [FLI, FLI bug, covered FLI bug, sprite pointers, full width, multicolor sprite, 18 cycles]
---

# Multicolor FLI in all 40 columns
A FLI picture is broken in its first three columns. Here one multicolor sprite lies over them and shows that part of the picture, so 160 × 192 dots are right. The page explains which cycles pay for it and where the sprite data fit in memory.

## facts
- The FLI bug spoils columns 0–2, which are 24 pixels. One sprite is exactly that wide.
- The bitmap is empty in these columns, so the VIC-II shows the background color there. The sprite lies in front.
- A multicolor sprite has dots of the same size as a multicolor bitmap, and three colors besides the background. The strip at the left therefore looks like the rest of the picture.
- A bad line leaves 23 cycles, and one sprite takes 5 of them. Of the 18 that are left, `$D018` and `$D011` need 12.
- **The last 6 cycles are one `LDA #` and one `STA` on each line.** They give the sprite a new color, move it down or change its pointer.
- FLI shows eight matrices in turn, and each has its own sprite pointers. The sprite therefore takes its data from eight different places, line by line.
- The sprite has double height: each of its 21 rows is used on two lines. The two lines use different matrices, so they still show different data.
- It is moved down 42 lines at a time. Eight sprites of 64 bytes are enough for 168 lines. After that, the same data would come again.
- For lines 168–191 the program changes the eight pointers, so that they point to two other sprites. Each pointer is changed after its last line in the first part.

## lookup
| one line | cycles |
|---|---:|
| sprite color, sprite Y or a pointer | 6 |
| `$D018`: the colors of this line | 6 |
| `$D011`: a bad line | 6 |
| **all** | **18** |

| what the free writes do in the example | lines |
|---|---:|
| move the sprite | 4 |
| change a pointer | 8 |
| new colors | when a line needs a color that is in none of the three registers |

| memory in VIC bank `$4000` | |
|---|---|
| eight matrices, 24 rows | `$4000`–`$5FFF` |
| bitmap, 24 rows | `$6000`–`$7DFF` |
| eight sprites for lines 0–167 | `$7E00`–`$7FFF` |
| two sprites for lines 168–191 | `$43C0` and `$47C0`: row 24 of two matrices, which is not shown |

## pictures
![A white sun at the left edge over water, behind it a sky from blue to yellow](../images/fli-full-width.png)

Where the sprite ends and the bitmap begins, eight times larger. The first gray line is that border:

![The edge of the sun goes on over the border without a break](../images/fli-full-width-zoom.png)

## examples
The whole program: [../examples/display-modes/fli-full-width.asm](../examples/display-modes/fli-full-width.asm). Kick Assembler calculates the picture, chooses the registers for the sprite colors and finds free lines for the other writes.

The most important lines:

```kickass excerpt
    .for (var y = 0; y < LINES; y++) {      // 18 cycles: a bad line and one sprite leave no more
        .if (target.get(y) != 0) {
            lda #value.get(y)               // a color of the sprite, its Y, or a pointer
            sta target.get(y)
        } else {
            .fill 3, $ea
        }
        lda #mod(y, 8) << 4 | $08           // the colors of this line
        sta $d018
        lda #$38 | mod(FIRST + y, 8)        // a bad line
        sta $d011
    }
// ...
.function sprite(y) {
    .var k = mod(y + 7, 8)
    .return y > changed.get(k) ? EXTRA + mod(k, 2)*$400 : SPRITES + k*64
}
```

## constraints
- The VIC-II reads the pointer at the end of the line before. Line `y` therefore takes its sprite data from the matrix of line `y - 1`.
- The strip can get at most one new color per line. In each line it has three colors and the background, for all three columns together. The rest of the picture can have two new colors in each group of 4 × 1 dots.
- The loop MUST start on one of 3 cycles in a row. In the example `DELAY` 231, 232 and 233 are right, 230 and 234 are wrong.
- The example shows 192 lines. The last row of the bitmap and of the matrices is needed for the sprites, and FLI can't give new colors on lines 197–199 anyway.
- Hide the sprite below the picture. Its last part is 42 lines high, but only 24 of them have data.
- The CPU does nothing else from line 47 to 243.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The screen was compared with the picture calculated by a separate program: 0 wrong pixels of 61,440, with each of the 3 start cycles. The test does not repeat this.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with `DELAY` = 230 fails the test, as it should.

## links
- FLI itself, and the FLI bug: [fli.md](fli.md)
- the same idea for hires: [nufli.md](nufli.md), [ufli.md](ufli.md)
- new background colors on each line: [fli-background.md](fli-background.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
