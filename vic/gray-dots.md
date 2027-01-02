---
type: reference
domain: vic
granularity: atomic
verified: vice
summary: "The 8565 in newer C64s shows a gray pixel at each write to a color register; how to hide it."
keywords: [gray dots, grey dots, 8565, C64C, color register, raster splits]
---

# Gray dots on the newer C64
The 8565, the VIC-II in the C64C and other newer PAL machines, shows a light gray pixel when a program writes to a color register while that color is being drawn. The older 6569 does not. A raster effect that is clean on one machine can have dots on the other.

## facts
- The dot is one pixel wide, and it has color 15, light gray. It comes at the start of a group of 8 pixels, and the new color begins with the next pixel.
- On the 6569 that pixel still has the old color. The new color starts at the same place on both chips.
- The dot also comes when the new color is the same as the old one. What counts is the write.
- You only see the dot if its pixel is drawn with the register that is written. Under a character, or when the register is not in use, there is no dot.
- A change to light gray hides it. The gray area is then one pixel wider than on a 6569.

## lookup
| write in cycle | first pixel, sprite X | character column |
|---:|---:|---:|
| 13 | 0 | in the left border |
| 16 | 24 | 0 |
| 46 | 264 | 30 |
| 55 | 336 | 39 |
| 59 | 368 | in the right border |

Each cycle is 8 pixels. The cycle is the one in which the store writes, the fourth and last of `STA $D021`. Cycles are counted from 1 as in [timing.md](timing.md).

| to avoid the dot | why it works |
|---|---|
| write in cycles 60–63 or 1–11 | the pixel is outside the visible picture |
| write where a character or bitmap pixel covers the background | the pixel has another register |
| write only when the color changes | fewer writes, fewer dots |
| let light gray be one of the two colors | the dot looks like part of the gray |

## pictures
![Blue screen with seven lines of text. Thin light gray marks follow the first two lines and the last one](../images/gray-dots.png)

An 8565. Each line of text is followed by seven raster lines with a write.

| text | what is seen |
|---|---|
| `$D021`, the same color | a gray dot in each line |
| `$D021`, another color | a gray dot, and then red |
| `$D021`, light gray | no dot of its own, but the gray starts one pixel earlier than on a 6569 |
| `$D021` under a character | nothing |
| `$D022`, not in use | nothing |
| `$D021` outside the picture | nothing |
| `$D020`, the same color | a gray dot in the right border |

## examples
Each store is placed in an exact cycle. `START` is cycle 58, where each line of the program begins.

The whole program: [../examples/vic/gray-dots.asm](../examples/vic/gray-dots.asm)

The most important lines:

```kickass excerpt
.macro Pad(cycles) {
    .if (mod(cycles, 2) == 1) bit $00
    .fill (cycles - 3 * mod(cycles, 2)) / 2, NOP
}
.macro Write(cycle, register, color) {  // the STA writes in this cycle of the line
    Pad(cycle)
    lda #color
    sta register
    Pad(63 - 6 - cycle)
}
```

## constraints
- Test a raster effect with both chips: `x64sc -VICIImodel 8565` and `-VICIImodel 6569`.
- A bad line leaves no free cycles in the visible part, but cycles 1–11 can be used.
- Raster bars that write two registers in one line MUST fit both writes into the hidden part to be free of dots.

## verification
- Covers: `$D020`, `$D021` and `$D022` on PAL in VICE, with the 8565 and the 6569. The NTSC chips and real hardware have not been run.
- The pictures of both chips were compared pixel by pixel. They differ in 28 pixels: the seven dots in each of the three first lines of text and in the last one, at the calculated places.
- The cycles were also read from the monitor of VICE. Of the cycles in the first table, 46 and 57 were measured. The others follow from 8 pixels per cycle.
- The source code of VICE treats the other color registers in the same way.
- `image:` locks the picture of the 8565.
- `scripts/test-vice.ps1` runs the program with the 8565. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The same program with a 6569 gives another picture and fails the test, as it should.

## links
- bars in every line: [../effects/rasterbars.md](../effects/rasterbars.md)
- which cycles the CPU gets: [timing.md](timing.md)
- a stable raster line: [../irq/stable-timing.md](../irq/stable-timing.md)
- the chips: [variants.md](variants.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- how VICE draws the dot: [vicii-draw-cycle.c](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/viciisc/vicii-draw-cycle.c) and [vicii-mem.c](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/viciisc/vicii-mem.c)
