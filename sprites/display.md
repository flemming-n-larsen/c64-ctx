---
type: reference
domain: sprites
granularity: atomic
verified: vice
summary: "Show a sprite: data, pointer, position, colors, multicolor and double size; tested."
keywords: [sprite setup, sprite pointer, 64-byte alignment, multicolor sprite, sprite expansion, sprite position, enable sprite]
---

## sequence
1. Put the shape at an address that can be divided by 64: 21 rows of 3 bytes, and one unused byte.
2. Write address / 64 to the sprite's pointer: `$07F8` + n with the screen at `$0400`.
3. Write X to `$D000` + 2n and bit 8 of X to bit n of `$D010`. Write Y to `$D001` + 2n.
4. Write the color to `$D027` + n.
5. Choose multicolor (`$D01C`), double width (`$D01D`), double height (`$D017`) and priority (`$D01B`).
6. Set bit n of `$D015`. Do this last, so a half-finished sprite is never seen.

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
The same 64 bytes in all four sizes, four times larger:

![Four balloons: normal, twice as wide, twice as high, and twice as large in both directions](../images/balloon-sizes.png)

| balloon | `$D01D` | `$D017` | size | cost |
|---|:---:|:---:|---:|---|
| 1 | 0 | 0 | 24 × 21 | 21 lines |
| 2, double width | 1 | 0 | 48 × 21 | 21 lines |
| 3, double height | 0 | 1 | 24 × 42 | 42 lines |
| 4, both | 1 | 1 | 48 × 42 | 42 lines |

- Dots get larger; there are no more of them.
- The sprite grows to the right and down. The top left corner stays at X and Y.
- Double width is free. Double height takes cycles on twice as many lines: [cost.md](cost.md).

## pictures
One shape in all modes. Each row is `%00011011`, `%00011011`, `%11110000`. On the gray characters: in front, then two more that [priority.md](priority.md) explains:

![Five striped sprites on blue in different widths and heights, and three on a gray band](../images/sprite-modes.png)

Stripes make each bit pair easy to see. Eight rows of the first, second, third and fifth, eight times larger:

| sprite | picture | pixel | dots | colors |
|---|---|---|---:|---|
| normal | ![Narrow white stripes](../images/sprite-modes-0.png) | 1 × 1 | 24 × 21 | `1`: ![white](../images/color-1.png) white, `$D027` + n |
| multicolor | ![Yellow, cyan and red stripes](../images/sprite-modes-1.png) | 2 × 1 | 12 × 21 | `01`: ![yellow](../images/color-7.png) yellow, `$D025`<br>`10`: ![cyan](../images/color-3.png) cyan, `$D027` + n<br>`11`: ![red](../images/color-2.png) red, `$D026` |
| double width | ![White stripes twice as wide](../images/sprite-modes-2.png) | 2 × 1 | 24 × 21 | as normal |
| multicolor, double width and height | ![Wide yellow, cyan and red stripes](../images/sprite-modes-4.png) | 4 × 2 | 12 × 21 | as multicolor |

`0` and `00` are transparent. `$D025` and `$D026` are shared by all multicolor sprites.

## examples — sizes
```kickass
// The balloon in all four sizes. The top left corner is where X and Y say.
BasicUpstart2(start)

.const SCREEN = $0400

* = $0810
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

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=8cba32f78c2d92c0
                                //! picture: images/sprite-sizes.png
                                //! zoom: images/balloon-sizes.png from=images/sprite-sizes.png area=48,37,216,58 scale=4
    nop
!:  cmp $d012
    beq !-
    jmp frame

positions:
    .byte 48, 60, 88, 60, 152, 60, 192, 60

* = $3000
BALLOON:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
```

## examples — all modes
```kickass
// One shape in every sprite mode, and the order of sprites and background.
BasicUpstart2(start)

.const SCREEN = $0400
.const SHAPE  = $3000           // 64 bytes, on a 64 byte boundary in the bank

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                    // empty screen
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #15
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #79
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

frame:
    lda #252
!:  cmp $d012
    bne !-
finished:                       //! pal: line=252 hits>=100
                                //! image: pal=25b09d344086cfe9
                                //! picture: images/sprite-modes.png
                                //! zoom: images/sprite-modes-0.png from=images/sprite-modes.png area=48,45,24,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-1.png from=images/sprite-modes.png area=88,45,24,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-2.png from=images/sprite-modes.png area=128,45,48,8 scale=8 grid=8x8
                                //! zoom: images/sprite-modes-4.png from=images/sprite-modes.png area=232,45,48,8 scale=8 grid=8x8
    nop
!:  cmp $d012
    beq !-
    jmp frame

.var xs = List().add(40, 80, 120, 184, 224, 60, 150, 162)
.var ys = List().add(60, 60, 60, 60, 60, 150, 150, 156)
positions:
    .for (var i = 0; i < 8; i++) .byte <xs.get(i), ys.get(i)
    .byte 0                     // $D010: no X above 255
colors: .byte 1, 3, 1, 1, 3, 13, 10, 5

* = SHAPE
    .fill 21, [%00011011, %00011011, %11110000]
    .byte 0
```

## constraints
- The shape MUST start at an address that can be divided by 64, inside the bank the VIC-II uses.
- X above 255 MUST set the bit in `$D010`. All eight sprites share that register, so change only the sprite's own bit.
- Clear the bit in `$D015` when a sprite is not used. Moving it off the screen does not give the cycles back: [cost.md](cost.md).

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on copies with another color in `$D025`, and without double width for balloon 2.
- Every pixel of both pictures was compared with a separate model: no difference.
- The program was also run with the other screens and shapes in the pointer table, and with a shape at `$1000`.

## links
- smallest program: [../examples/kickassembler-sprite.md](../examples/kickassembler-sprite.md)
- priority: [priority.md](priority.md)
- borders and coordinates: [../concepts/screen-geometry.md](../concepts/screen-geometry.md)
- banks and `$D018`: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
- the same numbers: [Programmer's Reference Guide, chapter 3](https://www.commodore.ca/manuals/c64_programmers_reference/c64-programmers_reference_guide-03-programming_graphics.pdf), lines 610–640
