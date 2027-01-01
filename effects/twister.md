---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Twister: a striped bar that turns and bends, one angle per raster line, 48 angles."
keywords: [twister, turning bar, FPP, D018, rotation, column]
---

## facts
- The bar is never drawn while it turns. Memory holds 48 lines, and each of them is the bar seen at another angle.
- On every raster line, `$D018` chooses the angle. All lines at the same angle make a straight bar, angles that grow downwards make it twist, and a sine makes it bend to and fro.
- 48 lines cover a quarter of a turn. After that the bar looks the same again, so the angle can go on for ever.
- The light comes from the left: the left side is light and the right side dark. The side in front goes from one to the other through a pattern of both.
- `$D011` makes every line a bad line before cycle 12, so the VIC-II starts the same row again. How that works: [fpp.md](fpp.md).

## lookup
One angle is calculated in 26 or 27 cycles for each line: `sine + turn`, and a table gives the value for `$D018`.

| memory in the VIC bank | use |
|---|---|
| 6 screens, first 40 bytes of each | 6 × 40 different characters |
| 8 character sets, line 0 of each character | 8 × 6 = 48 lines |
| the other 7 bytes of every character | free |

## pictures
| one moment | 41 frames later |
|---|---|
| ![A gray bar with dark blue edges and stripes, twisted like a cloth](../images/twister-1.png) | ![The bar twisted in another way](../images/twister-2.png) |

## examples
The whole program: [../examples/effects/twister.asm](../examples/effects/twister.asm)

The most important lines:

```kickass excerpt
.const FIRST = 51                       // first line of the picture
.const DELAY = 34                       // the first STA to $D018 ends in the right border
.const COUNT = 192                      // lines on the screen
.const LINES = 48                       // lines in memory
.const BANK  = $4000                    // VIC bank 1
// ...
irq:
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    wait(DELAY)
loop:
    .for (var i = 0; i < COUNT; i++) {  // 20 cycles: all a bad line leaves over
        lda which + i                   // which line of the picture is shown here
        sta $d018
        lda #$18 | mod(FIRST + i, 8)    // a bad line again: the VIC starts the same row once more
        sta $d011
        .fill 3, $ea                    // free: 6 cycles
    }
    lda #$7c                            // a forbidden mode: black until the next picture
    sta $d011
    asl $d019
// ...
calculate: {                            // each line of the screen shows the bar at another angle
    lda phase
    sta from
    asl
    sta turn
    ldx #0
next:
    lda from: bend,x
    clc
    adc turn: #0
    tay
    lda show,y
    sta which,x
    inx
    cpx #COUNT
    bne next
    rts
}
phase:  .byte 0

    .align $100
which:  .fill COUNT, 0
    .align $100
bend:   .fill 512, 128 + 127*sin(toRadians(i*360/256))
show:   .fill 256, d018(floor(i * LINES / 256))         // 256 angles in a quarter of a turn
```

## constraints
- The first store to `$D018` MUST end in the right border of line 50, and the interrupt MUST come straight from `$FFFE`. With the KERNAL vector, wait 29 cycles less.
- Every line MUST be a bad line before cycle 12. If `$D011` is written later, the VIC-II does not start the row again, and the line shows another part of the characters.
- The picture ends at line 242. Line 247 is the last possible bad line.
- Only the first 40 places of the screen and of the color memory are used. So each column has one color of its own (bit pair `11`), and it is the same on all lines.
- No sprites on these lines: they take cycles the loop does not have.
- The CPU does nothing else from line 50 to 243.
- The calculation is finished in line 11 to 14 of the next frame. Lines 14 to 50 are free for other work.
- The example draws the 48 lines when it is assembled. On the C64 it is a loop over 48 angles with a sine table.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model: it reads the table and the character shapes from memory and places the pixels of 192 lines. 0 wrong pixels in all 40 columns, in 3 moments. The test does not repeat this, because the picture changes every frame.
- With a stable raster, 7 start cycles after one another were tried the same way, and all were right. One cycle later the picture was wrong. The interrupt in the example comes at all 7, as the test shows.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that waits 8 cycles more.

## links
- the same loop with a picture: [fpp.md](fpp.md)
- sine tables: [../math/trig.md](../math/trig.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
