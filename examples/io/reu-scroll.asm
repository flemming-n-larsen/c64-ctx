// Explained in io/reu.md: Scroll in all directions, with a color of its own for every character, straight from a REU.
BasicUpstart2(start)
//! run: cycles=45000000
//! reu: 512

.const STEPS = 1000             // then it stands still
.const LAST_X = (256 - 40) * 8  // the world has 256 x 256 characters, 2048 x 2048 pixels
.const LAST_Y = (256 - 25) * 8
.const SCREEN = $0400
.const FROM_REU = %10010001

.label x = $02                  // upper left corner of the window, in pixels
.label y = $04
.label step_x = $06             // pixels per frame, any size
.label step_y = $08
.label column = $0a
.label row = $0b
.label wanted = $0c
.label steps = $0e

// 25 rows of 40 bytes. Characters are in bank 0 and colors in bank 1, and each row of the world
// is a page. After a row, the C64 address is where the next row begins, and the length is 1.
.macro Rows(target, bank) {
    lda #<target
    sta $df02
    lda #>target
    sta $df03
    lda #bank
    sta $df06
    lda #0
    sta $df08
    ldx column
    ldy row
    .for (var i = 0; i < 25; i++) {
        stx $df04
        sty $df05
        lda #40
        sta $df07
        lda #FROM_REU
        sta $df01
        iny
    }
}

start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #0
    sta $d011
    sta $d020
    sta $d021
    sta $df0a
    jsr world
    ldx #7
!:  sta x,x
    dex
    bpl !-
    lda #5
    sta step_x
    lda #3
    sta step_y
    lda #<STEPS
    sta steps
    lda #>STEPS
    sta steps+1
    lda #$18                    // characters at $2000
    sta $d018

frame:
    lda #251                    // below the picture
!:  cmp $d012
    bne !-
show:                           // the picture of the last step is complete
    nop
    //! image: pal=a1da2b0274abdbbb
    //! picture: images/reu-scroll.png
    lda x                       // 24 rows and 38 columns, so that the edges are covered
    and #7
    eor #7
    sta $d016
    lda y
    and #7
    eor #7
    ora #$10
    sta $d011
    lda x+1                     // pixels / 8
    sta column
    lda x
    .for (var i = 0; i < 3; i++) {
        lsr column
        ror
    }
    sta column
    lda y+1
    sta row
    lda y
    .for (var i = 0; i < 3; i++) {
        lsr row
        ror
    }
    sta row
before:
    nop
    //! pal: line=252 cycle=32-38
    Rows(SCREEN, 0)
    Rows($d800, 1)
after:
    nop
    //! pal: line=302 cycle=44-50 hits>=500

    jsr check
    lda steps
    ora steps+1
    beq stay
    lda steps
    bne !+
    dec steps+1
!:  dec steps
    ldx #0
    ldy #<LAST_X
    lda #>LAST_X
    jsr move
    ldx #y - x
    ldy #<LAST_Y
    lda #>LAST_Y
    jsr move
stay:
    bit $d011                   // until the next frame
    bmi stay
    jmp frame

// Add the step to x or y, and turn around at 0 and at the limit in A and Y
move: {
    sty low
    sta high
    clc
    lda x,x
    adc step_x,x
    sta x,x
    lda x+1,x
    adc step_x+1,x
    sta x+1,x
    bmi turn
    lda low: #0
    cmp x,x
    lda high: #0
    sbc x+1,x
    bcs good
turn:
    sec                         // step = -step, and go back
    lda #0
    sbc step_x,x
    sta step_x,x
    lda #0
    sbc step_x+1,x
    sta step_x+1,x
    clc
    lda x,x
    adc step_x,x
    sta x,x
    lda x+1,x
    adc step_x+1,x
    sta x+1,x
good:
    rts
}

// The world: color and character for the column X and the row in Y
color: {
    clc
    lda wave,x
    adc wave,y
    sta sum
    txa
    adc wave2,y
    tax
    lda wave,x
    adc sum: #0
    lsr
    lsr
    lsr
    and #15
    tax
    lda ramp,x
    rts
}

// Calculate the world one row at a time, and copy it to the REU
world: {
    ldy #0
next:
    ldx #0
!:  stx column
    jsr color
    ldx column
    sta line2,x
    tya
    eor column
    and #3
    sta line1,x
    inx
    bne !-
    ldx #0
    lda #<line1
    jsr send
    inx
    jsr send
    iny
    bne next
    lda #0
    rts
send:                           // one page to bank X
    sta $df02
    lda high,x
    sta $df03
    lda #0
    sta $df04
    sta $df07
    sty $df05
    stx $df06
    lda #1
    sta $df08
    lda #%10010000
    sta $df01
    lda #0
    rts
high: .byte >line1, >line2
}

// Test, not needed: is each place of one row on the screen right? Another row in each frame.
check: {
    inc number
    lda number: #0
    cmp #25
    bne !+
    lda #0
    sta number
!:  tax
    lda low,x
    sta chars
    sta colors
    lda high,x
    sta chars+1
    eor #$dc                    // $04 becomes $d8
    sta colors+1
    txa
    clc
    adc row
    tay
    ldx #39
next:
    stx place
    txa
    clc
    adc column
    tax
    stx world_x
    jsr color
    sta wanted
    ldx place: #0
    lda colors: $d800,x
    and #15
    cmp wanted
    bne wrong
    tya
    eor world_x: #0
    and #3
    cmp chars: SCREEN,x
    bne wrong
    dex
    bpl next
    rts
wrong:
    lda #2
    sta $d020
    jmp *
low:  .fill 25, <(i * 40)
high: .fill 25, >(SCREEN + i * 40)
}

.align $100
wave:  .fill 256, 64 + 60 * sin(toRadians(i * 360 / 128)) * cos(toRadians(i * 360 / 256))
wave2: .fill 256, 128 + 90 * sin(toRadians(i * 360 / 256))
ramp:  .byte 6, 4, 14, 3, 13, 1, 7, 15, 10, 8, 2, 9, 11, 12, 5, 11
.align $100
line1: .fill 256, 0
line2: .fill 256, 0
* = $2000 "characters"
    .byte %01111110, %11111111, %11011111, %10111111, %10111111, %11111111, %11111111, %01111110
    .byte %00000000, %00011000, %00111100, %01111110, %01111110, %00111100, %00011000, %00000000
    .byte %11111110, %11111110, %11111110, %00000000, %11101111, %11101111, %11101111, %00000000
    .byte %10101010, %01010101, %10101010, %01010101, %10101010, %01010101, %10101010, %01010101
