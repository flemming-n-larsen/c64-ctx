// Explained in game/half-rate.md: Game logic in every second frame, and movement in every frame: half the work, same smoothness.
BasicUpstart2(start)
//! run: cycles=9000000

.const COUNT = 8                // objects
// The walls. Each way between them must be a whole number of steps
.const X_MIN = 24
.const X_MAX = 24 + 216
.const Y_MIN = 50
.const Y_MAX = 50 + 144

* = $0810
// One step of the game, every second frame: new places, and the old ones are kept.
logic: {
    ldx #COUNT-1
next:
    lda x_new,x
    sta x_old,x
    clc
    adc x_speed,x
    sta x_new,x
    cmp #X_MIN
    beq turn_x
    cmp #X_MAX
    bne !+
turn_x:
    lda #0                      // at a wall: the other way
    sec
    sbc x_speed,x
    sta x_speed,x
!:  lda y_new,x
    sta y_old,x
    clc
    adc y_speed,x
    sta y_new,x
    cmp #Y_MIN
    beq turn_y
    cmp #Y_MAX
    bne !+
turn_y:
    lda #0
    sec
    sbc y_speed,x
    sta y_speed,x
!:  dex
    bpl next
    rts
}
// Put the objects halfway between the old and the new places
show_half: {
    .for (var i = 0; i < COUNT; i++) {
        lda x_old + i
        clc
        adc x_new + i
        ror                     // (old + new) / 2, with the carry as bit 8
        sta $d000 + i*2
        lda y_old + i
        clc
        adc y_new + i
        ror
        sta $d001 + i*2
    }
    rts
}
// Put the objects at the new places
show_new: {
    .for (var i = 0; i < COUNT; i++) {
        lda x_new + i
        sta $d000 + i*2
        lda y_new + i
        sta $d001 + i*2
    }
    rts
}
// Once per frame, below the picture
frame: {
    lda odd
    eor #1
    sta odd
    beq !+
    jmp show_half
!:  jsr show_new
    jmp logic                   // the places for the next two frames
}
odd:     .byte 0
x_new:   .fill COUNT, X_MIN + 12 + i*24
y_new:   .fill COUNT, Y_MIN + 132 - i*12
x_old:   .fill COUNT, 0
y_old:   .fill COUNT, 0
x_speed: .byte 2, 4, 6, 2, 4, 6, 2, 4       // for each step, which is two frames
y_speed: .byte 6, 4, 2, 4, 6, 2, 2, 6

// ---- test: 2000 frames. The places must be those of a game that runs its logic in every frame ----
.const left = $02
start:
    TestInit()
    jsr logic
    lda #0
    sta left
    sta left+1
all:
    jsr frame
    ldx #COUNT*2 - 1            // the plain way: half the speed, in every frame
each:
    lda want,x
    clc
    adc speed,x
    sta want,x
    cmp low_wall,x
    beq turn
    cmp high_wall,x
    bne !+
turn:
    lda #0
    sec
    sbc speed,x
    sta speed,x
!:  lda want,x                  // x and y of each sprite in turn, as in the VIC-II
    cmp $d000,x
    Equal()
    dex
    bpl each
    inc left
    bne !+
    inc left+1
!:  lda left+1
    cmp #>2000
    bne again
    lda left
    cmp #<2000
    beq timing
again:
    jmp all
timing:
    jsr test_reset
    Timed(show_half)
    Cycles(256, 256)
    Timed(show_new)
    Cycles(128, 128)
    ldy #200
!:  Timed(logic)
    dey
    bne !-
    Cycles(505, 529)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
want:      .for (var i = 0; i < COUNT; i++) .byte X_MIN + 12 + i*24, Y_MIN + 132 - i*12
speed:     .byte 1,3, 2,2, 3,1, 1,2, 2,3, 3,1, 1,1, 2,3
low_wall:  .fill COUNT*2, (i & 1) == 0 ? X_MIN : Y_MIN
high_wall: .fill COUNT*2, (i & 1) == 0 ? X_MAX : Y_MAX
#import "measure.asm"
