// Explained in effects/parallax.md: A landscape in four bands, each with its own speed, and bushes in front as sprites.
BasicUpstart2(start)
//! run: cycles=25000000

.const SCREEN  = $0400
.const CHARSET = $2000
.const SPRITES = $2800
.const camera  = $f8            // where the nearest band is, in pixels: two bytes
.const place   = $fa            // the same for the band that is being drawn
.const SKY     = 14

// A band: first row, number of rows, width of its pattern in characters, how often its speed is
// halved, color. Above its hills it shows the color of the band behind it
.struct Band {row, rows, width, halved, color}
.const bands = List().add(
    Band( 5, 5, 32, 3,  6),     // mountains, 1/4 pixel per frame
    Band(10, 4, 32, 2, 11),     // hills, 1/2
    Band(14, 5, 16, 1,  5),     // trees, 1
    Band(19, 6, 16, 0,  9))     // the ground, 2
.const BANDS = bands.size()

// ---- the landscape: each band is calculated in pixels and cut into characters ----
.function Zigzag(x, period) {   // 0 to 1 and back to 0
    .return abs(mod(x, period) / (period / 2) - 1)
}
.function Height(band, x) {     // pixels from the lower edge of the band
    .if (band == 0) .return 14 + 17 * Zigzag(x, 128) + 6 * Zigzag(x + 20, 64) + 2 * Zigzag(x, 16)
    .if (band == 1) .return 17 + 9 * sin(x * 2 * PI / 128) + 4 * sin(x * 2 * PI / 64 + 1)
    .if (band == 2) {
        .var tree = mod(x, 32)
        .var h = 12 + 2 * mod(floor(x / 32), 2) * 5
        .return max(9, h + 14 - 3.5 * mod(abs(tree - 16), 5) - 1.6 * abs(tree - 16))
    }
    .return 38 + 2 * mod(x * 7 + floor(x / 3), 3)
}
.function Pixel(band, x, y, height) {   // y counts from the lower edge
    .if (y >= height) .return 0
    .if (band == 0) .return y < height - 4 && mod(mod(x, 64) * 37 + y * 91 + mod(x, 64) * y * 13, 97) < 3 ? 0 : 1
    .if (band == 3) .return y < 34 && mod(mod(x, 64) * 29 + y * 53 + mod(x, 64) * y * 7, 89) < 4 ? 0 : 1
    .return 1
}
.var charset = List()
.var known = Hashtable()
.var maps = List()
.var mapbytes = List()
.for (var b = 0; b < BANDS; b++) {
    .var band = bands.get(b)
    .eval maps.add($3000 + mapbytes.size())
    .var heights = List()
    .for (var x = 0; x < band.width * 8; x++) .eval heights.add(Height(b, x))
    .for (var r = 0; r < band.rows; r++) {
        .var line = List()
        .for (var c = 0; c < band.width; c++) {
            .var key = ""
            .var bytes = List()
            .for (var l = 0; l < 8; l++) {
                .var byte = 0
                .for (var i = 0; i < 8; i++) {
                    .var x = c * 8 + i
                    .eval byte = byte * 2 + Pixel(b, x, band.rows * 8 - 1 - r * 8 - l, heights.get(x))
                }
                .eval bytes.add(byte)
                .eval key = key + toHexString(byte, 2)
            }
            .if (!known.containsKey(key)) {
                .eval known.put(key, charset.size() / 8)
                .eval charset.addAll(bytes)
            }
            .eval line.add(known.get(key))
        }
        .for (var c = 0; c < band.width + 40; c++) .eval mapbytes.add(line.get(mod(c, band.width)))
    }
}
.print "characters: " + charset.size() / 8 + ", map: " + mapbytes.size()
.errorif charset.size() / 8 > 255, "too many characters"

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$35                    // no ROM: interrupts go through $fffe
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    jsr prepare
    lda #252
    sta $d012
    lda #1
    sta $d01a
    sta $d019
    cli

// ---- one round per frame, from line 252 ----
loop:
    lda last
!:  cmp frames
    beq !-
below:                          //! pal: line=253-254 hits>=500
                                //! picture: images/parallax-early.png cycles=6000000
    inc last
    jsr drawbands               // the beam is still above each band when it is drawn
drawn:                          //! pal: line=89 hits>=500
    lda last
    cmp frames                  // is a frame lost?
    beq !+
    jmp late
!:  lda camera                  // stand still after 500 frames
    cmp #<1000
    lda camera+1
    sbc #>1000
    bcc !+
still:                          //! image: pal=c367687200e66a13
                                //! picture: images/parallax.png
    jmp loop
!:  jsr movebushes
    lda camera
    clc
    adc #2
    sta camera
    bcc !+
    inc camera+1
!:  jmp loop

// For each band: how far it has moved, its XSCROLL, and its rows
drawbands:
    .for (var b = 0; b < BANDS; b++) {
        .var band = bands.get(b)
        lda camera+1
        sta place+1
        lda camera
        .for (var i = 0; i < band.halved; i++) {
            lsr place+1
            ror
        }
        tax
        and #7
        eor #7                  // 38 columns, XSCROLL = 7 - place & 7
        sta fine + b
        txa                     // column = place / 8, inside the pattern
        .for (var i = 0; i < 3; i++) {
            lsr place+1
            ror
        }
        and #band.width - 1
        tax
        ldy #0
    !:  .for (var r = 0; r < band.rows; r++) {
            lda maps.get(b) + r * (band.width + 40),x
            sta SCREEN + (band.row + r) * 40,y
        }
        inx
        iny
        cpy #40
        bne !-
    }
    rts

// ---- interrupt: in the last line above each band, and below the picture ----
irq:
    pha
    txa
    pha
    tya
    pha
    ldx next
    ldy fine,x
    lda colors,x
    .fill 9, NOP                // wait for the right border
split:                          //! pal: line=90-252 cycle=52-58 hits>=2500
    sta $d021
    sty $d016
    asl $d019
    inx
    cpx #BANDS + 1
    bne !+
    inc frames
    ldx #0
!:  stx next
    lda lines,x
    sta $d012
    pla
    tay
    pla
    tax
    pla
    rti

next:   .byte BANDS             // the first interrupt comes in line 252
fine:   .fill BANDS, 7          // $D016 for each band
        .byte 7                 // the sky stands still
colors: .byte SKY
        .fill BANDS - 1, bands.get(i).color
        .byte SKY
lines:  .fill BANDS, 50 + bands.get(i).row * 8
        .byte 252               // below the bushes: sprites would delay the interrupt
frames: .byte 0
last:   .byte 0

late:                           // a frame was too short
    lda #2
    sta $d020
    jmp late

// ---- bushes: sprites 1 to 4, 4 pixels per frame. Sprite 0 is the sun ----
movebushes:
    ldx #3
!:  lda xlow,x
    sec
    sbc #4
    sta xlow,x
    bcs !+
    dec xhigh,x
    bpl !+
    clc                         // left of 0 comes 503
    adc #<504
    sta xlow,x
    lda #>504
    sta xhigh,x
!:  dex
    bpl !--
showbushes:
    ldx #3
    lda #0
!:  lsr xhigh,x                 // bit 8 of each X to $D010
    rol
    rol xhigh,x
    dex
    bpl !-
    asl                         // bit 0 is the sun
    sta $d010
    .for (var i = 0; i < 4; i++) {
        lda xlow + i
        sta $d002 + i * 2
    }
    rts
xlow:  .fill 4, <(100 + i * 126)
xhigh: .fill 4, >(100 + i * 126)

// ---- once at the start: screen, colors, sprites ----
prepare: {
    lda #$1b
    sta $d011
    lda #$18                    // screen at $0400, characters at $2000
    sta $d018
    lda #0
    sta $d020
    sta last
    ldx #0
!:  lda #$ff                    // an empty character
    .for (var i = 0; i < 4; i++) sta SCREEN + i * 250,x
    inx
    bne !-
    .for (var b = 0; b < BANDS; b++) {
        ldx #0
        lda #bands.get(b).color
    !:  .for (var r = 0; r < bands.get(b).rows; r++) sta $d800 + (bands.get(b).row + r) * 40,x
        inx
        cpx #40
        bne !-
    }
    ldx #4
!:  lda #SPRITES / 64 + 1
    sta SCREEN + $3f8,x
    lda #0                      // black bushes
    sta $d027,x
    dex
    bne !-
    lda #SPRITES / 64
    sta SCREEN + $3f8
    lda #7
    sta $d027
    lda #250
    sta $d000
    lda #58
    sta $d001
    .for (var i = 1; i < 5; i++) {
        lda #209                // 42 lines, all below the last interrupt of the picture
        sta $d001 + i * 2
    }
    lda #%00011110              // the bushes are double size
    sta $d017
    sta $d01d
    lda #0
    sta $d01b
    jsr showbushes
    jsr drawbands
    lda #%00011111
    sta $d015
    rts
}

// ---- data ----
* = CHARSET
    .fill charset.size(), charset.get(i)
* = CHARSET + $7f8
    .fill 8, 0
* = SPRITES
    .for (var y = 0; y < 21; y++) .for (var c = 0; c < 3; c++) .byte Disk(c, y)
    .byte 0
    .for (var y = 0; y < 21; y++) .for (var c = 0; c < 3; c++) .byte Bush(c, y)
    .byte 0
.function Disk(c, y) {
    .var b = 0
    .for (var i = 0; i < 8; i++) .eval b = b * 2 + (pow(c * 8 + i - 11.5, 2) + pow(y - 10, 2) < 105 ? 1 : 0)
    .return b
}
.function Bush(c, y) {
    .var b = 0
    .for (var i = 0; i < 8; i++) {
        .var x = c * 8 + i
        .var leaf = pow(x - 7, 2) + pow(y - 13, 2) < 50 || pow(x - 16, 2) + pow(y - 14, 2) < 45 || pow(x - 12, 2) + pow(y - 8, 2) < 42
        .eval b = b * 2 + ((leaf && mod(x * 3 + y * 5, 11) != 0) || (abs(x - 11.5) < 1.5 && y > 13) ? 1 : 0)
    }
    .return b
}
* = $3000
    .fill mapbytes.size(), mapbytes.get(i)
