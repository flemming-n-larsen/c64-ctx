---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Keep positions as tile and place in the tile: collision lookup in 26 cycles, sprite X in 73."
keywords: [object position, world coordinates, map collision, subpixel, sprite position]
---

## facts
- A level is wider than a sprite register can hold, so an object needs 16 bits for each direction.
- Choose the bits so that the high byte is the number of the tile. Then no shifting is needed to ask the map what is there. The same question with positions in pixels takes 91 to 93 cycles: see [tilemaps.md](tilemaps.md).
- With tiles of 32 pixels, the low byte has 5 bits for the pixel and 3 bits left over. They hold eighths of a pixel, so slow movement and acceleration come for free.
- A tile is 4 × 4 characters here. For tiles of 16 pixels there are 4 bits for the pixel and 4 for parts of it, and `spritex` shifts once more.
- The price is paid when the sprite is placed: the camera is subtracted, and the result is shifted down to pixels.

## lookup
| bits | 15–8 | 7–3 | 2–0 |
|---|---|---|---|
| mean | the tile | the pixel in the tile, 0–31 | eighths of a pixel |

| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `tileat` | the tile at a place | `px`, `py` | A | 17 | 25–26 |
| `move` | move, in eighths of a pixel | `speed`, −128 to 127 | `px` | 18 | 24–25 |
| `spritex` | sprite X from the place and the camera | `px`, `camera` | A = X, carry = bit 8; Y = 0: outside | 49 | 39–73 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

A speed of 8 is one pixel per frame. 127 is nearly 16 pixels.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000

// A position is two bytes. High byte: the tile, 32 pixels wide.
// Low byte: 5 bits for the pixel inside the tile, and 3 bits for eighths of a pixel.
.const px = $f7
.const py = $f9
.const speed = $fb              // with sign, in eighths of a pixel
.const at = $fd
.const camera = $02             // the left edge of the screen, in the same form
.const MAPWIDTH = 40
.const MAPHEIGHT = 24

* = $0810
// A = the tile at px, py
tileat: {
    ldx py+1
    lda rowlow,x
    sta at
    lda rowhigh,x
    sta at+1
    ldy px+1
    lda (at),y
    rts
}
tileat_end:

// px = px + speed
move: {
    ldx #0                      // the high byte of the speed
    lda speed
    bpl !+
    dex
!:  clc
    adc px
    sta px
    txa
    adc px+1
    sta px+1
    rts
}
move_end:

// The X of a sprite for an object at px: A = low byte, carry = bit 8.
// Y = 0 when it is outside the screen and must be switched off.
spritex: {
    lda px
    sec
    sbc camera
    tay
    lda px+1
    sbc camera+1
    tax
    tya
    clc
    adc #<(24 * 8)              // the left edge of the screen is X = 24
    tay
    txa
    adc #>(24 * 8)
    cmp #>(344 * 8)
    bcc visible
    bne outside
    cpy #<(344 * 8)             // the right border begins at 344
    bcs outside
visible:
    sta at+1
    tya
    lsr at+1
    ror
    lsr at+1
    ror
    lsr at+1                    // bit 8 of X is left in at+1 now
    ror
    lsr at+1
    ldy #1
    rts
outside:
    ldy #0
    rts
}
spritex_end:

rowlow:  .fill MAPHEIGHT, <(map + i * MAPWIDTH)
rowhigh: .fill MAPHEIGHT, >(map + i * MAPWIDTH)
map:     .fill MAPWIDTH * MAPHEIGHT, mod(i * 7 + floor(i / MAPWIDTH) * 3, 251)

// ---- test ----
.errorif tileat_end - tileat != 17, "size"
.errorif move_end - move != 18, "size"
.errorif spritex_end - spritex != 49, "size"
.const n = $04
.const want = $05               // two bytes
start:
    TestInit()
    lda #0                      // every tile, against a pointer that walks through the map
    sta py+1
    lda #<map
    sta walk
    lda #>map
    sta walk+1
rows:
    lda #0
    sta px+1
columns:
    Timed(tileat)
    cmp walk: $ffff
    Equal()
    inc walk
    bne !+
    inc walk+1
!:  inc px+1
    lda px+1
    cmp #MAPWIDTH
    bne columns
    inc py+1
    lda py+1
    cmp #MAPHEIGHT
    bne rows
    Cycles(25, 26)

    lda #0                      // every speed from 20 places
    sta n
speeds:
    .for (var k = 0; k < 20; k++) {
        lda #<(k * 311 + 200)
        sta px
        lda #>(k * 311 + 200)
        sta px+1
        ldx n
        stx speed
        Timed(move)
        lda n                   // the same without a sign: (place - 128) + (speed + 128)
        eor #$80
        clc
        adc #<(k * 311 + 200 - 128)
        php
        cmp px
        Equal()
        plp
        lda #>(k * 311 + 200 - 128)
        adc #0
        cmp px+1
        Equal()
    }
    inc n
    beq !+
    jmp speeds
!:  Cycles(24, 25)

    lda #<$0543                 // 4096 places around the screen, every eighth of a pixel
    sta camera
    lda #>$0543
    sta camera+1
    lda #<($0543 - 400)
    sta px
    lda #>($0543 - 400)
    sta px+1
    lda #<(-400 + 24 * 8)       // want = eighths from X = 0
    sta want
    lda #>(-400 + 24 * 8)
    sta want+1
places:
    Timed(spritex)
    sta gotlow
    lda #0
    rol
    sta gothigh
    lda want+1                  // outside: below 0, or 344 * 8 and more
    cmp #>(344 * 8)
    bcc in
    bne out
    lda want
    cmp #<(344 * 8)
    bcc in
out:
    cpy #0
    Equal()
    beq more
in:
    cpy #1
    Equal()
    ldx want                    // the same from tables: want / 8
    ldy want+1
    lda eighth,x
    clc
    adc times32,y
    cmp gotlow: #0
    Equal()
    lda #0
    cpy #8
    rol
    cmp gothigh: #0
    Equal()
more:
    inc px
    bne !+
    inc px+1
!:  inc want
    bne !+
    inc want+1
!:  lda want+1
    cmp #>3888
    bne places
    lda want
    cmp #<3888
    bne places
    Cycles(39, 73)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
.align $100
eighth:  .fill 256, i >> 3
times32: .fill 16, <(i * 32)

#import "measure.asm"
```

## constraints
- `px` MUST be inside the map in `tileat`: the routine does not check it. 40 × 24 tiles are 1280 × 768 pixels.
- `tileat` tells about one point. Ask for the point between the feet to stand on a floor, and for the front edge to stop at a wall.
- An object MUST NOT move more than the thickness of a wall in one step, or it can jump over it: 32 pixels here.
- `spritex` says "outside" when the left edge of the sprite is more than 24 pixels left of the picture, or in the right border. A sprite of double width is then still partly visible at the left.
- `camera` is the left edge of the picture in the same form. Its low 3 bits SHOULD be 0, so all objects are rounded in the same way.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `tileat`: all 960 tiles. `move`: all 256 speeds from 20 places. `spritex`: 4096 places in a row, each an eighth of a pixel from the last, from outside on the left to outside on the right.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with the left edge at 23.

## links
- the map, and the level as characters: [tilemaps.md](tilemaps.md)
- moving the picture: [scrolling.md](scrolling.md)
- speed, jump and gravity: [../math/fixed-point.md](../math/fixed-point.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: Cadaver, [Rant 4: scrolling](https://cadaver.github.io/rants/scroll.html), which has a part on coordinates of game objects. The code is this repository's own.
