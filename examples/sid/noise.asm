// Explained in sid/noise.md: The shift register behind the noise of the SID, calculated and compared with the chip.
BasicUpstart2(start)
//! run: cycles=60000000 sid=6581,8580
#import "measure.asm"

.label reg = $02                // the register, 23 bits: reg+2 holds bits 22 to 16

start:
    TestInit()
    jsr restart
    jsr record

    lda #$fe                    // after a long TEST the register is $7ffffe
    sta reg
    lda #$ff
    sta reg+1
    lda #$7f
    sta reg+2
    ldx #0
!:  jsr output
    sta calculated,x
    jsr shift
    inx
    bne !-
    jsr same

    jsr restart                 // and once more: the same 256 values again
    jsr record
    jsr same

    lda #%10001000              // a short TEST: one step, and the noise goes on from where it was
    sta $d412
    jsr test_line
    jsr record
    lda recorded
    cmp calculated
    bne goes_on
    lda recorded + 1
    cmp calculated + 1
    bne goes_on
    Fail()
goes_on:

    jsr restart                 // noise together with the three other waveforms
    lda #0
    sta $d410
    lda #8
    sta $d411
    lda #%11110000
    sta $d412
    jsr test_line
    jsr test_line
    jsr record                  // noise alone again: is anything left?
    ldx #0
    txa
!:  ora recorded,x
    inx
    bne !-
    cmp #0
    Equal()

    jsr restart                 // a long TEST brings it back; the 8580 of VICE needs two
    jsr restart
    jsr record
    jsr same

    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jsr test_frame
    jmp passed

// Begin the noise from the start. TEST must be on long enough for the register to fill up with ones.
restart: {
    lda #%10001000              // noise and TEST
    sta $d412
    ldx #FRAMES
!:  jsr test_line
    dex
    bne !-
    rts
}
.label FRAMES = 500

// 256 values of voice 3, one for each step of the register
record: {
    lda #0
    sta $d40e
    lda #$10                    // 256 cycles for each step
    sta $d40f
    ldx #0
    ldy #%10000000
    sty $d412                   // TEST off: the register makes one step
    ldy #2                      // the next step comes after 128 cycles
!:  dey
    bne !-
next:
    lda $d41b
    sta recorded,x              // 256 cycles from one read to the next
    ldy #47
!:  dey
    bne !-
    nop
    nop
    nop
    inx
    bne next
    rts
}

same: {
    ldx #0
!:  lda recorded,x
    cmp calculated,x
    bne no
    inx
    bne !-
    rts
no: Fail()
}

// The value at OSC3: bits 20, 18, 14, 11, 9, 5, 2 and 0 of the register
output: {
    lda reg+2
    lsr
    lsr
    lsr
    lsr
    lsr                         // bit 20 to carry
    rol value
    lda reg+2
    lsr
    lsr
    lsr                         // 18
    rol value
    lda reg+1
    asl
    asl                         // 14
    rol value
    lda reg+1
    lsr
    lsr
    lsr
    lsr                         // 11
    rol value
    lda reg+1
    lsr
    lsr                         // 9
    rol value
    lda reg
    asl
    asl
    asl                         // 5
    rol value
    lda reg
    lsr
    lsr
    lsr                         // 2
    rol value
    lda reg
    lsr                         // 0
    rol value
    lda value: #0
    rts
}

// One step: everything moves one bit up, and bit 0 becomes bit 22 EOR bit 17
shift: {
    lda reg+2
    asl                         // bit 22 to bit 7
    sta high
    lda reg+2
    lsr
    lsr                         // bit 17 to carry
    lda #0
    ror
    eor high: #0
    asl                         // carry = the new bit
    rol reg
    rol reg+1
    rol reg+2
    lda reg+2
    and #$7f
    sta reg+2
    rts
}
recorded:   .fill 256, 0
calculated: .fill 256, 0
