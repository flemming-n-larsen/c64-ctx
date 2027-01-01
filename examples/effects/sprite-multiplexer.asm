// Explained in effects/sprite-multiplexer.md: More than eight sprites: use each hardware sprite again further down, with tested code.
// Sprite multiplexer: 24 objects from 8 hardware sprites.
BasicUpstart2(start)
//! run: cycles=8000000

.const COUNT = 24
.const LAST  = 251              // below the picture
.const objy  = $c000            // tables in one page per frame: y, x, order
.const objx  = $c020
.const order = $c040            // object numbers sorted by y

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    sta $d010
    sta $d017
    sta $d01d
    jsr $e544                   // clear the screen
    ldx #62
    lda #$ff
!:  sta $3000,x
    dex
    bpl !-
    ldx #COUNT-1
!:  txa
    sta order,x
    dex
    bpl !-
    jsr move
    jsr sort
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #LAST
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

top:                            // below the picture: new positions, then the first 8 objects
    asl $d019
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/multiplexer-1.png cycles=8000000
                                //! picture: images/multiplexer-2.png cycles=8900000
    jsr move
    jsr sort
    lda #0
    sta next
    ldx #8
!:  stx left
    jsr place
    ldx left
    dex
    bne !-
    lda #$ff
    sta $d015
    lda #<more
    sta $0314
    lda #>more
    sta $0315
    jsr aim
    jmp $ea81

more:                           // one or more hardware sprites are free: use them again
    asl $d019
again:
    jsr place
    lda next
    cmp #COUNT
    beq all
    jsr aim
    bcc again                   // the next line is already here
    jmp $ea81
all:
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #LAST
    sta $d012
    asl $d019
    jmp $ea81

aim:                            // interrupt when the sprite 8 places earlier has ended
    ldy next
    ldx order-8,y
    lda objy,x
    clc
    adc #22                     // y + 21 is its last line
    sta $d012
    asl $d019                   // forget an interrupt from the old line
    sec
    sbc #1                      // carry clear: the line is already here
    cmp $d012
    rts

place:                          // object order[next] goes to hardware sprite next & 7
    ldy next
    ldx order,y
    tya
    and #7
    asl
    tay
    lda objy,x
    sta $d001,y
    lda objx,x
    sta $d000,y
    tya
    lsr
    tay
    txa
    and #7
    clc
    adc #1
    sta $d027,y
    lda #$c0
    sta $07f8,y
    inc next
    rts

sort:                           // insertion sort; the order from the last frame is almost right
    ldx #1
outer:
    stx left
    lda order,x
    sta hold
    tay
    lda objy,y
    sta key
inner:
    ldy order-1,x
    lda key
    cmp objy,y
    bcs insert
    tya
    sta order,x
    dex
    bne inner
insert:
    lda hold
    sta order,x
    ldx left
    inx
    cpx #COUNT
    bne outer
    rts

move:                           // three groups of 8 objects on sine paths
    inc phase
    ldx #COUNT-1
!:  lda base,x
    ldy phaseof,x
    sty hold
    pha
    lda hold
    clc
    adc phase
    tay
    pla
    clc
    adc sine,y
    sta objy,x
    lda startx,x
    sta objx,x
    dex
    bpl !-
    rts

next:   .byte 0
left:   .byte 0
hold:   .byte 0
key:    .byte 0
phase:  .byte 0
.const STEP = 55
base:   .fill COUNT, 50 + floor(i/8)*STEP
phaseof: .fill COUNT, i*29
startx: .fill COUNT, 30 + mod(i,8)*27
    .align $100
sine:   .fill 256, round(15 + 15*sin(toRadians(i*360/256)))
