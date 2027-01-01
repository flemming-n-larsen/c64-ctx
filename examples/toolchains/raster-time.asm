// Explained in toolchains/raster-time.md: Shows who uses the time of a frame: one color in the border for each routine.
BasicUpstart2(start)
//! run: cycles=6000000

.macro Stripe(color) {          // 6 cycles
    lda #color
    sta $d020
}

* = $0810
start:
    sei
    lda #$7f                    // no interrupts but our own
    sta $dc0d
    lda $dc0d
    lda #$35
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #120                    // in the middle of the second routine
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    cli
loop:
    lda #60
    jsr wait
    Stripe(RED)
    ldx #200
    jsr work
red_end:                        //! pal: line=94 hits>=100
    Stripe(GREEN)
    ldx #250
    jsr work
green_end:                      //! pal: line=157 hits>=100
    Stripe(BLUE)
    ldx #100
    jsr work
blue_end:                       //! pal: line=174 hits>=100
    Stripe(LIGHT_BLUE)
    lda #251                    // the work of the red stripe once more, below the picture
    jsr wait
    Stripe(RED)
    ldx #200
    jsr work
below:                          //! pal: line=283 hits>=100
    Stripe(LIGHT_BLUE)
                                //! picture: images/raster-time-colors.png
    jmp loop
wait:
    cmp $d012
    bne wait
    rts
work:                           // stands for a real routine: X = how long
    inc $02
    dex
    bne work
    rts

irq: {                          // a routine that interrupts another one
    pha
    txa
    pha
    lda $d020                   // remember whose color it was
    pha
    Stripe(YELLOW)
    ldx #100
!:  inc $03
    dex
    bne !-
    pla
    sta $d020                   // and give it back
    lda #1
    sta $d019
    pla
    tax
    pla
    rti
}
