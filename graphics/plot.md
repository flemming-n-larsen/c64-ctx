---
type: reference
domain: graphics
granularity: recipe
verified: vice
summary: "Set one pixel anywhere in a bitmap: 40 cycles in hires, 74 in multicolor. And where its byte is."
keywords: [plot, pixel, bitmap address, set pixel, hires, multicolor, 320x200]
---

# Set one pixel in a bitmap
Two routines that set a dot at any x and y, one for hires and one for multicolor. This page also shows how to find the byte and the bit of a pixel, and how to remove a pixel instead.

## facts
- A bitmap is not stored line by line. 8 bytes make one cell of 8 × 8 pixels, from top to bottom. The next 8 bytes are the cell to the right of it.
- So the byte is `bitmap + 320 × (y / 8) + 8 × (x / 8) + (y AND 7)`, and the bit is `$80 >> (x AND 7)`.
- A table with one entry for each y holds everything that depends on y. What is left is x without its lowest 3 bits. That number is already the distance to the right byte: 8 × (x / 8).
- So x goes into the Y register with one `AND #$F8`, and nothing has to be multiplied or shifted.
- x goes up to 319, so it needs a ninth bit. The routine adds it to the high byte of the address.
- In multicolor, a dot is two pixels wide, so there are 160 × 200 dots. Each dot has two bits, and the routine must remove the old ones first.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `plot` | one pixel in hires | X = low byte of x, `x_high` = high byte, Y = y | the bitmap | 25 | 40–42 |
| `plot_multi` | one dot in multicolor | A = bit pair 0–3, X = x from 0 to 159, Y = y | the bitmap | 52 | 74–80 |

The bytes include `RTS`. The cycles do not include `JSR` and `RTS`, which take 12 together, and they are for code without bad lines.

| step | bytes further |
|---|---:|
| one line down, inside the cell | 1 |
| one line down, from line 7 to the next cell | 313 |
| 8 pixels to the right | 8 |
| 8 lines down | 320 |

| to | instead of `ORA bit_of,X` |
|---|---|
| remove a pixel | `AND` with a table of the other 7 bits |
| invert a pixel | `EOR bit_of,X` |

## pictures
![Five ellipses around the middle of the screen, drawn pixel by pixel](../images/plot.png)

## examples
The whole program: [../examples/graphics/plot.asm](../examples/graphics/plot.asm)

The most important lines:

```kickass excerpt
// One pixel in a hires bitmap. X = low byte of x, x_high = high byte, Y = y from 0 to 199
plot: {
    lda row_low,y
    sta p
    lda row_high,y
    clc
    adc x_high
    sta p+1
    txa
    and #$f8                    // the 8 bytes of a cell lie together: column * 8
    tay
    lda (p),y
    ora bit_of,x
    sta (p),y
    rts
}
plot_end:

// One dot in a multicolor bitmap. A = bit pair 0 to 3, X = x from 0 to 159, Y = y
plot_multi: {
    stx x
    asl
    asl
    sta pair
    lda row_low,y
    sta p
    lda row_high,y
    sta p+1
    txa
    asl                         // a dot is two pixels: column * 8 again
    bcc !+
    inc p+1
!:  and #$f8
    tay
    lda x: #0
    and #3
    tax
    lda (p),y
    and clear,x                 // remove the old dot
    sta keep
    txa
    ora pair: #0
    tax
    lda dots,x
    ora keep: #0
    sta (p),y
    rts
}
plot_multi_end:
```

## constraints
- The routines do not check x and y: x above 319 or y above 199 writes somewhere else.
- The tables `row_low`, `row_high` and `bit_of` take 656 bytes. `bit_of` MUST start on a page, or some calls take one cycle more.
- `plot` takes 42 cycles instead of 40 for some lines, because `row_low` and `row_high` cross a page here.
- For lines, circles and many pixels side by side, do not call this routine for each pixel. Walk from byte to byte: [../algorithms/line.md](../algorithms/line.md).
- The color belongs to the cell of 8 × 8 pixels: two colors in hires and four in multicolor. See [screen-modes.md](screen-modes.md).
- You can write to a bitmap under the KERNAL or the I/O area at any time, but to read it you must change `$01` first.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `plot` draws all 64,000 pixels. After each one the test compares the byte, and it finds the address by counting, not with the formula. At the end every bit is set, and nothing behind the bitmap has changed.
- `plot_multi` draws all 32,000 dots in all four bit pairs, and the test compares every byte.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the ninth bit of x fails the test, as it should.

## links
- lines: [../algorithms/line.md](../algorithms/line.md)
- a smaller area where a column is 128 bytes in a row: [../display-modes/char-matrix.md](../display-modes/char-matrix.md)
- bitmap modes: [screen-modes.md](screen-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
