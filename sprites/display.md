---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Show a sprite: data, pointer, position, colors, multicolor and double size; tested."
keywords: [sprite setup, sprite pointer, 64-byte alignment, multicolor sprite, sprite expansion, sprite position, enable sprite]
---

# Show a sprite
How to put a sprite on the screen: its shape, pointer, position and colors. The page also shows multicolor and double size, and has tables for addresses and positions.

## sequence
Sprites have the numbers 0 to 7. In these steps, n is the number of your sprite.

1. Put the shape at an address that can be divided by 64. It is 21 rows of 3 bytes, and one unused byte.
2. Write address / 64 to the sprite's pointer. With the screen at `$0400`, the pointer is at `$07F8` + n.
3. Write X to `$D000` + 2n and bit 8 of X to bit n of `$D010`. Write Y to `$D001` + 2n.
4. Write the color to `$D027` + n.
5. Choose multicolor (`$D01C`), double width (`$D01D`), double height (`$D017`) and priority (`$D01B`).
6. Set bit n of `$D015`. Do this last, so nobody sees a half-finished sprite.

## lookup — shape
The balloon from the Commodore 64 manual, and four of its 21 rows:

![A white hot-air balloon with a C on it](../images/balloon.png)

| row | bytes | dots |
|---:|---|---|
| 1 | 0, 127, 0 | `........ .####### ........` |
| 2 | 1, 255, 192 | `.......# ######## ##......` |
| 5 | 7, 217, 240 | `.....### ##.##..# ####....` |
| 21 | 0, 28, 0 | `........ ...###.. ........` |

A dot is a 1 bit. The highest bit is on the left. All rows are in [../examples/kickassembler-sprite.md](../examples/kickassembler-sprite.md).

## lookup — pointer
| rule | formula |
|---|---|
| where the pointers are | screen address + `$3F8` + n; they move with the screen |
| what to write | (address inside the VIC bank) / 64 |

| VIC bank | screen | pointers | shape | write |
|---:|---|---|---|---:|
| 0 | `$0400` | `$07F8` | `$3000` | `$C0` |
| 0 | `$0C00` | `$0FF8` | `$3000` | `$C0` |
| 1 | `$4400` | `$47F8` | `$5000` | `$40` |
| 2 | `$8400` | `$87F8` | `$A000` | `$80` |
| 3 | `$C400` | `$C7F8` | `$C800` | `$20` |

- In bank 0 `$1000-$1FFF` and in bank 2 `$9000-$9FFF` the VIC-II sees the character ROM. A shape there shows pieces of letters.
- The pointer is read again on every line. A new pointer written in line n is seen from line n+1.

## lookup — position
| what | value |
|---|---|
| top left corner of the screen | X 24, Y 50 |
| last position completely inside | X 320, Y 229 |
| partly under the left or right border | X 1–23 and 321–343 |
| partly under the top or bottom border | Y 30–49 and 230–249 |
| first line seen | Y + 1 in raster lines |

## lookup — size
The same 64 bytes shown in all four sizes. The picture is four times larger than on the screen:

![Four balloons: normal, twice as wide, twice as high, and twice as large in both directions](../images/balloon-sizes.png)

| balloon | `$D01D` | `$D017` | size | cost |
|---|:---:|:---:|---:|---|
| 1 | 0 | 0 | 24 × 21 | 21 lines |
| 2, double width | 1 | 0 | 48 × 21 | 21 lines |
| 3, double height | 0 | 1 | 24 × 42 | 42 lines |
| 4, both | 1 | 1 | 48 × 42 | 42 lines |

- The dots get larger, but there are no more of them.
- The sprite grows to the right and down. Its top left corner stays at X and Y.
- Double width costs no extra cycles. Double height takes cycles on twice as many lines: [cost.md](cost.md).

## pictures
One shape in all modes. Each row is `%00011011`, `%00011011`, `%11110000`. Three sprites lie on the gray characters. The first is in front, and [priority.md](priority.md) explains the other two:

![Five striped sprites on blue in different widths and heights, and three on a gray band](../images/sprite-modes.png)

The stripes make each bit pair easy to see. Here are eight rows of the first, second, third and fifth sprite, eight times larger:

| sprite | picture | pixel | dots | colors |
|---|---|---|---:|---|
| normal | ![Narrow white stripes](../images/sprite-modes-0.png) | 1 × 1 | 24 × 21 | `1`: ![white](../images/color-1.png) white, `$D027` + n |
| multicolor | ![Yellow, cyan and red stripes](../images/sprite-modes-1.png) | 2 × 1 | 12 × 21 | `01`: ![yellow](../images/color-7.png) yellow, `$D025`<br>`10`: ![cyan](../images/color-3.png) cyan, `$D027` + n<br>`11`: ![red](../images/color-2.png) red, `$D026` |
| double width | ![White stripes twice as wide](../images/sprite-modes-2.png) | 2 × 1 | 24 × 21 | as normal |
| multicolor, double width and height | ![Wide yellow, cyan and red stripes](../images/sprite-modes-4.png) | 4 × 2 | 12 × 21 | as multicolor |

`0` and `00` are transparent. All multicolor sprites share `$D025` and `$D026`.

## examples — sizes
The whole program: [../examples/sprites/display-sizes.asm](../examples/sprites/display-sizes.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
// ...
start:
    sei
    ldx #0
!:  lda #$20                    // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    ldx #3
!:  lda #BALLOON/64             // all four show the same 64 bytes
    sta SCREEN + $3f8,x
    lda #1
    sta $d027,x
    dex
    bpl !-
    ldx #7
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #0
    sta $d010
    lda #%00001010              // double width: 1 and 3
    sta $d01d
    lda #%00001100              // double height: 2 and 3
    sta $d017
    lda #%00001111
    sta $d015
```

## examples — all modes
The whole program: [../examples/sprites/display-modes.asm](../examples/sprites/display-modes.asm)

The most important lines:

```kickass excerpt
.const SCREEN = $0400
.const SHAPE  = $3000           // 64 bytes, on a 64 byte boundary in the bank
// ...
!:  lda #$a0                    // two rows of solid characters
    sta SCREEN + 13*40,x
    dex
    bpl !-

    ldx #7
!:  lda #SHAPE/64               // the pointers: last 8 bytes of the 1 KB screen
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    ldx #16                     // X and Y of all sprites, and bit 8 of X
!:  lda positions,x
    sta $d000,x
    dex
    bpl !-
    lda #7                      // shared colors: pixels 01 and 11
    sta $d025
    lda #2
    sta $d026
    lda #%00010010              // multicolor: sprites 1 and 4
    sta $d01c
    lda #%00010100              // double width: 2 and 4
    sta $d01d
    lda #%00011000              // double height: 3 and 4
    sta $d017
    lda #%01000000              // behind the characters: 6
    sta $d01b
    lda #$ff                    // on
    sta $d015
// ...
positions:
    .for (var i = 0; i < 8; i++) .byte <xs.get(i), ys.get(i)
    .byte 0                     // $D010: no X above 255
colors: .byte 1, 3, 1, 1, 3, 13, 10, 5
```

## constraints
- The shape MUST start at an address that can be divided by 64, inside the bank the VIC-II uses.
- When X is above 255, you MUST set the sprite's bit in `$D010`. All eight sprites share that register, so change only that one bit.
- When you do not use a sprite, clear its bit in `$D015`. Moving it off the screen does not give the cycles back: [cost.md](cost.md).

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Two faulty copies fail the test, as they should: one with another color in `$D025`, and one without double width for balloon 2.
- Every pixel of both pictures was compared with a separate model: no difference.
- The program was also run with the other screens and shapes in the pointer table, and with a shape at `$1000`.

## links
- smallest program: [../examples/kickassembler-sprite.md](../examples/kickassembler-sprite.md)
- priority: [priority.md](priority.md)
- borders and coordinates: [../concepts/screen-geometry.md](../concepts/screen-geometry.md)
- banks and `$D018`: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
