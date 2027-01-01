---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "FPP: show any line of a picture on any raster line, to stretch and bend it up and down."
keywords: [FPP, flexible pixel position, stretcher, line doubling, rubber picture, D018, D011]
---

## facts
- On every raster line the program chooses which line of the picture is shown. So the picture can be stretched, squeezed, turned upside down or waved up and down, without moving one byte of it.
- `$D018` chooses the line: one of 6 screens with other characters, and one of 8 character sets. That makes 48 lines in one VIC bank.
- `$D011` makes every line a bad line, early. The VIC-II then starts the same row of characters once more, and shows its top line again. Only the top line of each character is ever used.
- The loop puts itself right. The VIC-II stops the CPU at the same cycle on every line, so an interrupt that comes up to 6 cycles late does no harm.
- 6 of the 20 cycles are free: enough for one `LDA #` and one `STA`.

## lookup
| | FLI | FPP |
|---|---|---|
| bad line starts | after cycle 14 | before cycle 12 |
| CPU cycles left per line | 23 | 20 |
| row counter | goes on, so the 8 lines of a character are shown | starts again, so only line 0 is shown |
| left edge | 3 columns with the FLI bug | all 40 columns are right |
| start | 3 cycles are possible | 7 cycles are possible, so no stable raster is needed |

| memory in the VIC bank | use |
|---|---|
| 6 screens, first 40 bytes of each | 6 × 40 different characters |
| 8 character sets, line 0 of each character | 8 × 6 = 48 lines |
| the other 7 bytes of every character | free |

## pictures
| one moment | 41 frames later |
|---|---|
| ![The word STRETCH, tall, with thin and thick parts](../images/stretch-1.png) | ![The same word with other parts stretched](../images/stretch-2.png) |

## examples
The program is complete.

```kickass
// FPP: every raster line shows any line of a picture, so it can be stretched and bent (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const FIRST = 51                       // first line of the picture
.const DELAY = 34                       // the first STA to $D018 ends in the right border
.const COUNT = 192                      // lines on the screen
.const LINES = 48                       // lines in memory
.const BANK  = $4000                    // VIC bank 1

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #39                             // only the first 40 characters are ever shown
    lda #8 + 6                     // 8 = multicolor
!:  sta $d800,x
    dex
    bpl !-
    lda #$02                            // VIC bank $4000-$7FFF
    sta $dd00
    lda #1
    sta $fd
    lda #0
    sta $d020
    sta $d021
    lda #1
    sta $d022
    lda #14
    sta $d023
    lda #$18                            // multicolor
    sta $d016
    lda #$1c                            // YSCROLL 4 keeps line 51 free
    sta $d011
    lda #FIRST - 1
    sta $d012
    lda #1
    sta $d01a
    jsr calculate
    asl $d019
    cli
main:                                   // test load: instructions of 2 to 7 cycles in an irregular
    lda $fd                             // order, so the interrupt comes at every possible cycle
    asl
    bcc !+
    eor #$1d
!:  sta $fd
    and #3
    tax
!:  dex
    bpl !-
    inc $c000,x
    lda ($fe),y
    pha
    pla
    lsr $3000
    jmp main
nmi:
    rti


irq:                                    //! pal: line=50 cycle=9-15 hits>=200
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    wait(DELAY)
loop:                                   //! pal: line=50 cycle=56-62 hits>=200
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
shown:                                  //! pal: line=243 hits>=200
                                        //! picture: images/stretch-1.png cycles=9000000
                                        //! picture: images/stretch-2.png cycles=9800000
    inc phase
    jsr calculate
ready:                                  //! pal: line=38-42 hits>=200
    pla
    tay
    pla
    tax
    pla
    rti

.const part  = $fb
.const whole = $fc
calculate: {                            // each line of the screen goes 0 to 1 line further in the picture
    lda phase
    sta step
    ldx #0
    stx part
    stx whole
next:
    lda step: stretch,x
    clc
    adc part
    sta part
    bcc !+
    inc whole
!:  ldy whole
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
stretch: .fill 512, 62 + 58*sin(toRadians(i*360/128))   // parts of a line, 1/256
show:   .fill 256, i < LINES ? d018(i) : d018(LINES - 1) // after the picture: its last line, which is empty

.const font = List().add(               // 5 x 7 points for each letter
    List().add(%01111, %10000, %10000, %01110, %00001, %00001, %11110),     // S
    List().add(%11111, %00100, %00100, %00100, %00100, %00100, %00100),     // T
    List().add(%11110, %10001, %10001, %11110, %10100, %10010, %10001),     // R
    List().add(%11111, %10000, %10000, %11110, %10000, %10000, %11111),     // E
    List().add(%11111, %00100, %00100, %00100, %00100, %00100, %00100),     // T
    List().add(%01110, %10001, %10000, %10000, %10000, %10001, %01110),     // C
    List().add(%10001, %10001, %10001, %11111, %10001, %10001, %10001))     // H
.function pixel(x, y) {                 // letters of 3 x 6 pixels per point
    .var px = x - 17
    .var py = y - 3
    .if (px < 0 || px >= 126 || py < 0 || py >= 42) .return 0
    .var column = mod(floor(px / 3), 6)
    .if (column == 5) .return 0
    .if ((font.get(floor(px / 18)).get(floor(py / 6)) >> (4 - column) & 1) == 0) .return 0
    .return mod(py, 14) < 2 ? 1 : (py < 21 ? 2 : 3)
}

// ---- the picture in memory ----
// The VIC only shows the first row of the screen, and only the top line of each character.
// A screen uses 40 characters. 6 screens with other characters, times 8 character sets, make 48 lines.
.const codes = List()                   // characters 0-4 and 128-132 lie under the screens; 255 stays empty
.for (var c = 5; c < 255; c++) .if (c < 128 || c > 132) .eval codes.add(c)
.for (var s = 0; s < 6; s++) {
    * = BANK + s*$400 "screen"
    .fill 40, codes.get(s*40 + i)
}
.for (var m = 0; m < 8; m++) {
    .for (var s = 0; s < 6; s++) .for (var c = 0; c < 40; c++) {
        * = BANK + m*$800 + codes.get(s*40 + c)*8 "line"
        .var b = 0
        .for (var x = 0; x < 4; x++) .eval b = b*4 + pixel(c*4 + x, m*6 + s)
        .byte b
    }
}
.function d018(line) .return (mod(line, 6) << 4) | (floor(line / 6) << 1)
```

## constraints
- The first store to `$D018` MUST end in the right border of line 50, and the interrupt MUST come straight from `$FFFE`. With the KERNAL vector, wait 29 cycles less.
- Every line MUST be a bad line before cycle 12. If `$D011` is written later, the VIC-II does not start the row again, and the line shows another part of the characters.
- The picture ends at line 242. Line 247 is the last possible bad line.
- Only the first 40 places of the screen and of the color memory are used. So each column has one color of its own (bit pair `11`), and it is the same on all lines.
- No sprites on these lines: they take cycles the loop does not have.
- The CPU does nothing else from line 50 to 243.
- The example needs 97 lines after the picture to calculate the next 192 lines. Little time is left: lines 42 to 50.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model: it reads the table and the character shapes from memory and places the pixels of 192 lines. 0 wrong pixels in all 40 columns, in 3 moments. The test does not repeat this, because the picture changes every frame.
- With a stable raster, 7 start cycles after one another were tried the same way, and all were right. One cycle later the picture was wrong. The interrupt in the example comes at all 7, as the test shows.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that waits 8 cycles more.

## links
- a plasma with the same loop: [line-plasma.md](line-plasma.md)
- a bar that turns, with the same loop: [twister.md](twister.md)
- new colors on every line: [../display-modes/fli.md](../display-modes/fli.md)
- movement to the sides, line by line: [swing.md](swing.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
