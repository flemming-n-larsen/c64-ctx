// Explained in effects/bent-picture.md: A FLI logo that bends in two directions and takes its colors along (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 43                   // measured: 41 to 45 give a correct picture
.const ROW = 9                      // first character row of the logo
.const COLUMN = 13
.const WIDTH = 14                   // characters
.const HEIGHT = 48                  // lines of the logo
.const SPAN = 8                     // lines it can move up and down
.const LINES = HEIGHT + SPAN
.const FIRST = 51 + 8 * ROW         // first FLI line
.const SCREENS = $4000              // eight matrices
.const BITMAP = $6000
.const wave = $fb                   // 0 to 255
.const side = $fc                   // 0 to 127

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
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
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d021
    sta wave
    sta side
    tax
    lda #WHITE                      // bit pair 11
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    lda #$18                        // multicolor
    sta $d016
    lda #$08
    sta $d018
    lda #$3b                        // bitmap on
    sta $d011
    lda #FIRST - 6                  // irq1; stable point two lines later
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $0500,x
    jmp main
count:  .byte 0
nmi:
    rti

    .align $100
irq1:
    pha
    txa
    pha
    tya
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                             //! pal: line=119 cycle=3 hits>=200
    wait(199 + DELAY)
    ldx side
lines:
    .for (var i = 0; i < LINES; i++) {      // 23 cycles: all a bad line leaves over
        lda sway + i,x                      // to the side, 0 to 7 pixels
        sta $d016
        lda #(mod(i, 8) << 4) | $08         // the colors of this line
        sta $d018
        lda #$38 | mod(FIRST + i, 8)        // a bad line
        sta $d011
        bit $00
    }
    lda #$08
    sta $d018
    lda #$3b
    sta $d011
    jsr draw
drawn:                              //! pal: line=78 hits>=200
    inc wave
    inc wave
    lda side
    clc
    adc #3
    and #127
    sta side
    lda wave
    cmp #40                         // a picture for the page
    bne ready
shot:                               //! image: pal=014e415a045111c9
                                    //! picture: images/bent-fli.png
                                    //! zoom: images/bent-fli-zoom.png from=images/bent-fli.png area=128,100,128,64 scale=3
    nop
ready:
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #FIRST - 6
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti

// Every column of the logo to its own height, with its colors: 16 cycles for each byte
draw:
    .for (var c = 0; c < WIDTH; c++) {
        lda wave
        clc
        adc #c * 11
        tay
        ldx height,y
        .for (var i = 0; i < LINES; i++) {
            .var row = ROW + floor(i / 8)
            lda picture + c*64 + i,x
            sta BITMAP + row*320 + (COLUMN + c)*8 + mod(i, 8)
            lda colors + c*64 + i,x
            sta SCREENS + mod(i, 8)*$400 + row*40 + COLUMN + c
        }
    }
    rts

    .align $100
sway:   .fill 256, $10 + round(3.5 + 3.5 * sin(i * 2 * PI / 128))
height: .fill 256, round(SPAN/2 + SPAN/2 * sin(i * 2 * PI / 256))   // 0 to 8: 8 is at the top

.function letter(x, y) {            // F, L and I, each 15 x 48
    .if (x < 0 || y < 0 || y >= 48) .return false
    .var n = floor(x / 19)
    .var px = mod(x, 19)
    .if (n > 2 || px >= 15) .return false
    .if (n == 0) .return px < 6 || y < 11 || (y >= 19 && y < 29 && px < 12)
    .if (n == 1) .return px < 6 || y >= 37
    .return (px >= 4 && px < 11) || y < 11 || y >= 37
}
.function pixel(x, y) {             // 1: many colors, 2: shadow, 3: white
    .if (letter(x, y)) .return letter(x - 1, y) && letter(x, y - 2) ? 1 : 3
    .return letter(x - 2, y - 3) ? 2 : 0
}
.var ramp = List().add(6, 4, 14, 3, 13, 7, 10, 8, 2, 9)
.align $100                         // each column: 8 empty lines, 48 lines, 8 empty lines
picture:
.for (var c = 0; c < WIDTH; c++) .for (var i = 0; i < 64; i++) {
    .var b = 0
    .for (var x = 0; x < 4; x++) .eval b = b*4 + pixel(c*4 + x, i - 8)
    .byte i < 8 || i >= 56 ? 0 : b
}
colors:
.for (var c = 0; c < WIDTH; c++) .for (var i = 0; i < 64; i++) {
    .byte ramp.get(mod(floor(i / 3) + c, ramp.size())) << 4 | (mod(i, 2) == 0 ? BLUE : DARK_GRAY)
}
* = SCREENS "matrices"
    .fill $2000, 0
* = BITMAP "bitmap"
    .fill 8000, 0
