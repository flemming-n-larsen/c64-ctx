// Explained in effects/blending.md: One character set turns into another, pixel by pixel, and back again.
BasicUpstart2(start)
//! run: cycles=8000000

.const SHOWN  = $3000           // the 64 characters on the screen
.const CHANGE = $3200           // the pixels that are different in the other set

// ---- two pictures of 64 x 64 pixels: a ring and a star. Each is 64 characters. ----
.function Ring(x, y) {
    .var r = sqrt((x - 31.5) * (x - 31.5) + (y - 31.5) * (y - 31.5))
    .return r < 29 && r > 15 ? 1 : 0
}
.function Star(x, y) {
    .var dx = x - 31.5
    .var dy = y - 33
    .var r = sqrt(dx * dx + dy * dy)
    .var a = atan2(dx, -dy)     // 0 = up. Then count from the nearest of the five tips; mod() only takes whole numbers
    .eval a = abs(a - round(a / (2 * PI / 5)) * 2 * PI / 5)
    .var along = r * cos(a)
    .var aside = r * sin(a)
    // inside the line from a tip, 31 from the middle, to the corner next to it, 13 from the middle
    .return (13 * cos(PI / 5) - 31) * aside - 13 * sin(PI / 5) * (along - 31) > 0 ? 1 : 0
}
.function Bits(shape, place) {  // one byte of a picture
    .var character = floor(place / 8)
    .var line = floor(character / 8) * 8 + mod(place, 8)
    .var column = mod(character, 8) * 8
    .var value = 0
    .for (var b = 0; b < 8; b++) .eval value = value * 2 + (shape == 0 ? Ring(column + b, line) : Star(column + b, line))
    .return value
}

* = $0810
start:
    sei
    ldx #0                      // characters 0 to 63 as 8 x 8 blocks, all over the screen
!:  .for (var row = 0; row < 24; row++) {
        txa
        and #7
        ora #(row & 7) * 8
        sta $0400 + row * 40,x
    }
    lda #0                      // the corner is empty in both sets
    sta $0400 + 24 * 40,x
    inx
    cpx #40
    beq !+
    jmp !-
!:  ldx #0
    lda #LIGHT_BLUE
!:  .for (var p = 0; p < 4; p++) sta $d800 + p * 250,x
    inx
    bne !-
    stx $d020
    stx $d021
    lda #$1c                    // characters at $3000
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                            //! pal: line=251 hits>=100
                                //! picture: images/morph-1.png cycles=3520000
                                //! picture: images/morph-2.png cycles=3840000
                                //! picture: images/morph-3.png cycles=4150000
                                //! picture: images/morph-4.png cycles=4700000
    asl $d019
    lda wait
    beq !+
    dec wait                    // a pause when a picture is complete
    jmp $ea81
!:  lda pixel                   // the next of 64 places: 5 * pixel + 17, modulo 64
    asl
    asl
    clc
    adc pixel
    clc
    adc #17
    and #63
    sta pixel
    jsr morph
    dec steps
    bne !+
    lda #64                     // all 64 places are done: wait, and then go back the same way
    sta steps
    sta wait
    jsr compare
    bne !+
complete:                       //! pal: line=136 hits>=1
    nop
!:
done:                           //! pal: line=27-136 hits>=100
    jmp $ea81

// Change one pixel in each of the 64 characters, each at another place. In: pixel
morph: {
    ldx #63
again:
    txa                         // the place in this character
    asl
    asl
    asl                         // 11 * character + pixel, modulo 64
    sta eight
    txa
    asl
    clc
    adc eight: #0
    sta sum
    txa
    clc
    adc sum: #0
    clc
    adc pixel
    and #63
    tay
    lda bit,y
    sta mask
    lda line,y
    ora times8,x                // the byte in the set
    tay
    cpx #32
    bcs !+
    lda CHANGE,y
    and mask
    eor SHOWN,y                 // turn the pixel, if the sets differ here
    sta SHOWN,y
    dex
    bpl again
    rts
!:  lda CHANGE + $100,y
    and mask
    eor SHOWN + $100,y
    sta SHOWN + $100,y
    dex
    bpl again
    rts
mask: .byte 0
}
pixel:  .byte 0
steps:  .byte 64
wait:   .byte 0
bit:    .fill 64, $80 >> (i & 7)
line:   .fill 64, i >> 3
times8: .fill 64, (i * 8) & $ff

* = SHOWN
    .fill 512, Bits(0, i)
* = CHANGE
    .fill 512, Bits(0, i) ^ Bits(1, i)

// ---- test: after 64 steps the set must be the other one, after 64 more the first again ----
* = $3400
star:
    .fill 512, Bits(1, i)
compare: {
    ldx #0
!:  lda SHOWN,x
    eor star,x
    bne !+
    lda SHOWN + $100,x
    eor star + $100,x
    bne !+
    inx
    bne !-
!:  rts
}
