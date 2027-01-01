// Explained in vic/variants.md: PAL, NTSC, old NTSC and PAL-N: lines, cycles and frame rate, with a tested detection routine.
// Which VIC-II: a CIA timer counts the cycles of one frame.
BasicUpstart2(start)
//! run: cycles=10000000

* = $0810
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
again:
    lda #$0b                    // screen off: no bad lines while counting
    sta $d011
    lda #$ff                    // count down from $FFFF
    sta $dc04
    sta $dc05
    jsr top
    lda #$11                    // load and start timer A
    sta $dc0e
    jsr top
    lda #0                      // stop
    sta $dc0e
    lda #$1b
    sta $d011
    lda $dc05
    eor #$ff                    // high byte of the number of cycles
    ldx #3
!:  cmp high,x
    beq found
    dex
    bne !-
found:                          // X = 0 also when no other matches
    stx model                   // 0 PAL, 1 NTSC, 2 old NTSC, 3 PAL-N
    txa
    asl
    asl
    asl
    tax
    ldy #0
!:  lda names,x
    sta $0400,y
    lda #1
    sta $d800,y
    inx
    iny
    cpy #8
    bne !-
    lda model
    cmp #1
    beq isNtsc
    bcs other
isPal:                          //! pal: line=4 hits>=50
    jmp again
isNtsc:                         //! ntsc: line=4 hits>=50
    jmp again
other:
    jmp again

top:                            // wait for line 0
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    rts

model:  .byte 0
high:   .byte >(312*63), >(263*65), >(262*64), >(312*65)
        .encoding "screencode_upper"
names:  .text "PAL     NTSC    OLD NTSCPAL-N   "
