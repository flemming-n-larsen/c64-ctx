// Explained in effects/plasma.md: Full-screen plasma in text mode, 50 updates per second, with tested code.
// Plasma: the sum of two sine waves in every character, 40 x 25, one update per frame.
BasicUpstart2(start)
//! run: cycles=8000000

.const CHARS = $3000            // character n is a dither pattern with brightness n
.const waveX = $c000            // 40 values
.const waveY = $c030            // 25 values

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    lda #14                     // one color; the pattern makes the shades
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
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

irq:
    asl $d019
    lda screens                 // show the screen that is ready
    eor #1
    sta screens
    tax
    lda pointer,x
    sta $d018
finished:                       //! pal: line=252 hits>=100
                                //! picture: images/plasma-1.png cycles=8000000
                                //! picture: images/plasma-2.png cycles=8900000
    inc phase1                  // move the waves
    dec phase2
    dec phase2
    ldy phase1
    ldx #0
!:  lda sine,y
    sta waveX,x
    tya
    clc
    adc #5
    tay
    inx
    cpx #40
    bne !-
    ldy phase2
    ldx #0
!:  lda sine,y
    sta waveY,x
    tya
    clc
    adc #7
    tay
    inx
    cpx #25
    bne !-
    lda screens                 // draw into the hidden screen
    beq !+
    jmp low
!:
    fill($2400)
low:
    fill($0400)

.macro fill(screen) {
    ldx #39
column:
    lda waveX,x                 // row 0
    clc                         // both waves are below 128: no carry later
    adc waveY
    sta screen,x
    .for (var r = 1; r < 25; r++) {
        lda waveX,x             // 4 cycles
        adc waveY + r           // 4
        sta screen + r*40,x     // 5
    }
    dex
    bmi ready
    jmp column
ready:
    jmp done
}
done:                           //! pal: line=189 hits>=100
    jmp $ea81

screens: .byte 0
pointer: .byte $1c, $9c         // screens $0400 and $2400, characters $3000
phase1: .byte 0
phase2: .byte 0
    .align $100
sine:   .fill 256, round(63.5 + 63.5*sin(toRadians(i*360/256)))

* = CHARS "Dither characters"
.var bayer = List()
.for (var y = 0; y < 8; y++) .for (var x = 0; x < 8; x++) {
    .var v = 0
    .for (var b = 0; b < 3; b++) {
        .var p = (x >> b) & 1
        .var q = (y >> b) & 1
        .eval v = v + ((((p ^ q) << 1) | q) << (4 - 2*b))
    }
    .eval bayer.add(v)
}
.for (var n = 0; n < 256; n++) {
    .var level = n < 128 ? n/2 : (255 - n)/2       // dark, bright, dark again
    .for (var y = 0; y < 8; y++) {
        .var v = 0
        .for (var x = 0; x < 8; x++) .eval v = v*2 + (bayer.get(y*8 + x) < level ? 1 : 0)
        .byte v
    }
}
