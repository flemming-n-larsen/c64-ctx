// Explained in effects/fire.md: Fire in multicolor text mode: each cell is the mean of four cells below it, tested code.
// Fire: every character becomes the mean of four characters below it.
BasicUpstart2(start)
//! run: cycles=8000000

.const SCREEN = $0400           // the screen itself holds the heat, 0-63
.const CHARS  = $3000
.const FIRST  = 5               // rows 5-22 are calculated, 23 and 24 are the fuel
.const steps  = $c000

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx steps
    stx steps+1
!:  lda #0
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #15                     // multicolor, yellow
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    lda #2                      // red
    sta $d022
    lda #8                      // orange
    sta $d023
    lda #$d8                    // multicolor text
    sta $d016
    lda #$1c                    // screen $0400, characters $3000
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d

frame:
    lda #251
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/fire-1.png cycles=8000000
                                //! picture: images/fire-2.png cycles=9000000
    ldx #79                     // new fuel: hot or cold, at random
!:  jsr rand8
    and #$3f
    cmp #24
    bcs hot
    lda #0
    beq store
hot:
    lda #63
store:
    sta SCREEN + 23*40,x
    dex
    bpl !-
    ldx #0
cell:
    .for (var r = FIRST; r < 23; r++) {
        lda SCREEN + (r+1)*40 - 1,x     // three below and one two rows below
        clc
        adc SCREEN + (r+1)*40,x
        adc SCREEN + (r+1)*40 + 1,x
        adc SCREEN + (r+2)*40,x
        lsr
        lsr
        tay
        lda cooler,y                    // a little colder
        sta SCREEN + r*40,x
    }
    inx
    cpx #40
    beq !+
    jmp cell
!:  inc steps
    bne !+
    inc steps+1
!:  jmp frame

rand8:
    inc x1
    clc
    lda x1: #$00
    eor c1: #$c2
    eor a1: #$11
    sta a1
    adc b1: #$37
    sta b1
    lsr
    eor a1
    adc c1
    sta c1
    rts

cooler: .fill 64, max(0, i - 1)

* = CHARS "Heat characters"
.var bayer = List().add(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
.for (var n = 0; n < 64; n++) .for (var y = 0; y < 8; y++) {
    .var v = 0
    .for (var x = 0; x < 4; x++) {      // black, red, orange, yellow with dithering between
        .var level = n * 48 / 63
        .var c = floor(level / 16)
        .if (c < 3 && bayer.get((y & 3)*4 + x) < level - c*16) .eval c = c + 1
        .eval v = v*4 + c
    }
    .byte v
}
