// Explained in sprites/cost.md: Cycles sprites take, also when hidden, and how to choose numbers and Y; tested.
// What sprites cost in a whole frame. The timer counts the lost cycles.
BasicUpstart2(start)
//! run: cycles=8000000

.const CASES = 12
.const LINE  = 21               // lines in a sprite
.const time = $fb

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc04
    sta $dc05
    lda #$0b                    // display off: no bad lines
    sta $d011
again:
    ldx #0
    stx $d015
    jsr measure                 // a frame without sprites
    lda time
    sta none
    lda time+1
    sta none+1
    ldx #0
next:
    lda enable,x
    sta $d015
    lda xlow,x
    sta $d000
    sta $d002
    sta $d004
    lda xhigh,x
    sta $d010
    lda ypos,x
    sta $d001
    sta $d003
    sta $d005
    lda tall,x
    sta $d017
    jsr measure
    jsr measure
    sec
    lda none
    sbc time
    sta lost
    lda none+1
    sbc time+1
    bne failed
    lda lost: #0
    cmp expect,x
    bne failed
    inx
    cpx #CASES
    bne next
    jsr line0
passed:                         //! pal: line=0 hits>=5
    jmp again
failed:
    inc $d020
    jmp failed

measure:                        // a frame from line 0; the timer runs for 285 lines
    jsr line0
    lda #$11
    sta $dc0e
    .fill 9000, NOP
    lda #0
    sta $dc0e
    lda $dc04
    sta time
    lda $dc05
    sta time+1
    rts
line0:
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    rts
none: .word 0
//            in view  X=0   X=400 X=500 Y=60  Y=4   Y=57  tall  two   0 + 2 three none
enable: .byte 1,       1,    1,    1,    1,    1,    1,    1,    3,    5,    7,    0
xlow:   .byte 100,     0,    <400, <500, 100,  100,  100,  100,  100,  100,  100,  100
xhigh:  .byte 0,       0,    7,    7,    0,    0,    0,    0,    0,    0,    0,    0
ypos:   .byte 100,     100,  100,  100,  60,   4,    57,   100,  100,  100,  100,  100
tall:   .byte 0,       0,    0,    0,    0,    0,    0,    1,    0,    0,    0,    0
expect: .byte 5*LINE,5*LINE,5*LINE,5*LINE,5*LINE,10*LINE,5*LINE,10*LINE,7*LINE,9*LINE,9*LINE,0
