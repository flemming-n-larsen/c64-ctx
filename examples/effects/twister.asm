// Explained in effects/twister.md: Twister: a striped bar that turns and bends, one angle per raster line, 48 angles.
// Twister: a bar that turns by another angle on every raster line (PAL).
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
    lda #15
    sta $d022
    lda #12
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
                                        //! picture: images/twister-1.png cycles=9000000
                                        //! picture: images/twister-2.png cycles=9800000
    inc phase
    jsr calculate
ready:                                  //! pal: line=11-14 hits>=200
    pla
    tay
    pla
    tax
    pla
    rti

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

// The bar seen from above is a square that turns. Line n is the bar after n/48 of a quarter turn.
.function corner(k, line) .return 82 + 34*sin(toRadians(line*90/LINES + k*90 - 45 - 45))
.function pixel(x, line) {
    .for (var k = -1; k < 2; k++) {     // a side is seen when its corners stand in this order
        .var a = corner(k, line)
        .var b = corner(k + 1, line)
        .if (x >= a && x < b && b - a > 0.5) {
            .if (x < a + 1 || x >= b - 1) .return 3                 // dark edges
            .var at = (x - a) / (b - a)
            .if (at > 0.4 && at < 0.6) .return 3                     // a stripe along the middle
            .var dark = k == 0 ? floor(line * 3 / LINES) : k + 1     // light comes from the left
            .return dark == 0 || (dark == 1 && mod(x + line, 2) == 0) ? 1 : 2
        }
    }
    .return 0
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
