// Explained in effects/basic-start.md: A demo that starts from the BASIC screen. Nothing changes at first. Then the
// letters fall down, and black closes over the screen and the border from above and below
//! run: cycles=20000000

.const STILL  = 50              // frames before anything moves
.const SPREAD = 2               // frames between the starts of two columns
.const WAITS  = List().add(6, 5, 4, 3, 3, 2, 2, 2)      // frames from row to row: faster and faster, then 1
.const FIRST  = 8               // the picture begins below this line and ends with line 308 - FIRST
.const MEET   = 148             // from here on, only a white line is left
.const WHITE  = 5               // for so many frames
#if !COPY
.label SCREEN = $d021           // this register makes the screen black,
.const SHUT   = 0               // with this number
#endif

BasicUpstart2(start)
* = $0810
#if !COPY                       // basic-copy.asm has its own beginning and takes the rest from here
start:
    sei
    ldx #0                      // empty places get the color of the text. Nobody can see that yet
!:  .for (var i = 0; i < 4; i++) {
        lda $0400 + i*250,x
        cmp #' '
        bne skip
        lda $0286               // the color that BASIC writes with
        sta $d800 + i*250,x
    skip:
    }
    inx
    cpx #250
    beq !+
    jmp !-
!:  lda $d020                   // the colors stay as they are, whatever they are
    sta border
    lda $d021
    sta background
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$35                    // the KERNAL goes, the picture stays
    sta $01
    lda #251
    ldx #<fall
    ldy #>fall
    clc
    jsr next_irq
    lda #1
    sta $d01a
    sta $d019
    cli
    jmp main
#endif
main:                           // here the demo can load its first part
    lda black
    beq main
    jmp demo

// ---- the next interrupt: on line A, carry set = A + 256, program X/Y ----
next_irq:
    pha
    stx $fffe
    sty $ffff
    lda $d011                   // bit 8 of the line comes first. With $D012 first, the old bit 8 and the
    and #$7f                    // new line can fit the beam, and an interrupt comes in the wrong place
    bcc !+
    ora #$80
!:  sta $d011
    pla
    sta $d012
    rts

#if !COPY
// ---- 1: the letters fall, each column at its own time. Once per frame, below the last row ----
fall:
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
still:                          //! picture: images/basic-start-1.png cycles=4000000
    lda wait
    beq !+
    dec wait
    jmp end
!:  ldx #39
column:
    dec timer,x                 // is it time for this column?
    beq !+
    jmp next
!:
    ldy step,x
    lda waits,y
    sta timer,x
    inc step,x
    .for (var row = 24; row > 0; row--) {
        lda $0400 + (row - 1)*40,x
        sta $0400 + row*40,x
    }
    lda #' '
    sta $0400,x
    cpy #24                     // 25 times, and the column is empty
    bne next
    inc empty
next:
    dex
    bmi moved
    jmp column
moved:
    jsr beam
falling:                        //! picture: images/basic-start-2.png cycles=5000000
    lda empty
    cmp #40
    bne !+
    jsr close
!:  jmp end
waits:  .fill 25, i < WAITS.size() ? WAITS.get(i) : 1
timer:  .fill 40, 1 + mod(i*17, 40)*SPREAD
step:   .fill 40, 0
wait:   .byte STILL
empty:  .byte 0
#endif

// ---- 2: black above and below. Both writes MUST end outside the picture, between two lines ----
beam: {                         // on which line after the top of the frame does the work end?
    lda $d011
    bmi early
    lda $d012
    cmp #251
    bcs early
    cmp latest
    bcc early
    sta latest
early:
    rts
}
close:                          // from now on two interrupts in each frame
    lda #<(308 - FIRST)
    ldx #<lower
    ldy #>lower
    sec
    jmp next_irq

upper:                          // the picture begins
    pha
    txa
    pha
    tya
    pha
    ldx background
    ldy border
    .fill 12, NOP
on:
    stx SCREEN
    sty $d020
    lda #1
    sta $d019
    lda bottom
    ldx #<lower
    ldy #>lower
    cmp #60                     // small numbers are lines after 255
    rol
    eor #1
    lsr
    lda bottom
    jsr next_irq
closing:                        //! picture: images/basic-start-3.png cycles=6930000
end:
    pla
    tay
    pla
    tax
    pla
    rti

lower:                          // and ends
    pha
    txa
    pha
    tya
    pha
    ldx #SHUT
    ldy #0
    .fill 14, NOP
off:
    stx SCREEN
    sty $d020
    lda #1
    sta $d019
    lda top
    cmp #MEET
    bcs line
    inc speed                   // a little faster in every frame
    lda speed
    lsr
    lsr
    sec
    adc top
    cmp #MEET
    bcc !+
    lda #1                      // the last frames: a white line
    sta border
#if COPY
    jsr white_cells
#else
    sta background
#endif
    lda #152
    sta top
    lda #156
    sta bottom
    jmp set
!:  jsr good
    sta top
    lda #<308
    sec
    sbc top
    jsr good
    sta bottom
set:
    lda top
    ldx #<upper
    ldy #>upper
    clc
    jsr next_irq
    jmp end
line:
    dec white
    bne set
    inc black
    lda #0
    sta $d01a
    jmp end

good: {                         // not on a bad line: there the CPU stands still
    pha
    and #7
    cmp #3
    beq bad
    pla
    rts
bad:
    pla
    clc
    adc #1                      // the next line
    rts
}

latest: .byte 0
border: .byte 0
background: .byte 0
top:    .byte FIRST
bottom: .byte <(308 - FIRST)
speed:  .byte 0
white:  .byte WHITE
black:  .byte 0

#if !COPY
// ---- 3: black. Here the demo begins ----
demo:
    ldx #0                      // the test: is every place of the screen empty?
    lda #' '
!:  .for (var i = 0; i < 4; i++) {
        cmp $0400 + i*250,x
        bne wrong
    }
    inx
    cpx #250
    bne !-
    lda latest                  // and was the work done before the first row?
    cmp #51
    bcs wrong
#endif
begin:
    ldx #19
!:  lda text,x
    sta $0400 + 12*40 + 10,x
    lda #1
    sta $d800 + 12*40 + 10,x
    dex
    bpl !-
    lda #5
    sta $d020
!:  lda $d012
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
    nop
!:  lda $d012
    cmp #100
    beq !-
    bne !--
wrong:
    lda #2
    sta $d020
    jmp wrong
.encoding "screencode_upper"
text:   .text "HERE THE DEMO BEGINS"
