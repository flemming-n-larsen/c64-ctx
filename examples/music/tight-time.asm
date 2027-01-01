// Explained in music/tight-time.md: Music for effects that need nearly all the time: notes calculated in advance, or recorded.
#define PLAYER_ONLY
BasicUpstart2(start)
//! run: cycles=60000000

.const SLOTS  = 8               // frames in the queue: 2, 4, 8, 16 or 32
.const ROUND  = 768             // frames until the tune (192) and its pulse width (256) start together again
.const RECORD = $4000           // the recorded tune
.const q = $f8                  // page zero, 2 bytes
.const ORDER = List().add(4, 5, 6, 0, 1, 2, 3)  // GATE first, then the envelope: see hard-restart.md

#import "player.asm"            // at $1000: play puts 24 values into regs, and copies them to the SID

* = $2000
// ---- 1: a queue ----
// Call it when there is time: calculates one frame more. Carry set: the queue is full
ahead: {
    lda filled
    cmp #SLOTS
    bcc !+
    rts
!:
    jsr play                    // without its own copy to the SID, see start
    ldx place
    .for (var i = 0; i < 24; i++) {
        lda regs + i
        sta queue + i*SLOTS,x
    }
    inx
    txa
    and #SLOTS - 1
    sta place
    inc filled
    clc
    rts
place: .byte 0
}
// Call it once per frame, always in the same line
from_queue: {
    lda filled
    bne !+
    rts                         // empty: the last notes go on
!:
    ldx place: #0
    .for (var v = 0; v < 21; v += 7) .for (var i = 0; i < 7; i++) {
        lda queue + (v + ORDER.get(i))*SLOTS,x
        sta $d400 + v + ORDER.get(i)
    }
    inx
    txa
    and #SLOTS - 1
    sta place
    dec filled
    rts
}
filled: .byte 0
queue:  .fill 24*SLOTS, 0

// ---- 2: a record of what changes ----
// Each frame: how many registers, then number and value of each. 255 = from the beginning
from_record: {
    ldy #0
    lda (q),y
    bpl !+
    lda #<RECORD
    sta q
    lda #>RECORD
    sta q+1
    lda (q),y
!:  sta count
    beq done
next:
    iny
    lax (q),y                   // the number of the register
    iny
    lda (q),y
    sta $d400,x
    dec count
    bne next
done:
    tya                         // to the next frame
    sec
    adc q
    sta q
    bcc !+
    inc q+1
!:  rts
count: .byte 0
}
// Plays the tune once without sound and writes the record
make_record: {
    lda #<RECORD
    sta q
    lda #>RECORD
    sta q+1
    lda #<ROUND
    sta left
    lda #>ROUND
    sta left+1
    lda #1                      // the first frame gets all registers
    sta all
frame:
    jsr play
    ldy #0
    sty count
    ldx #0
register:
    stx x
    lda order,x
    tax
    lda regs,x
    cmp old,x
    bne changed
    lda all
    beq same
    lda regs,x
changed:
    sta old,x
    pha
    txa
    iny
    sta (q),y
    pla
    iny
    sta (q),y
    inc count
same:
    ldx x: #0
    inx
    cpx #21
    bne register
    tya
    ldy #0
    sty all
    pha
    lda count
    sta (q),y
    pla
    sec
    adc q
    sta q
    bcc !+
    inc q+1
!:  lda left
    bne !+
    dec left+1
!:  dec left
    lda left
    ora left+1
    bne frame
    lda #255
    sta (q),y
    rts
left:  .word 0
count: .byte 0
all:   .byte 0
old:   .fill 21, 0
order: .for (var v = 0; v < 21; v += 7) .for (var i = 0; i < 7; i++) .byte v + ORDER.get(i)
}

// ---- an effect that needs the time ----
.const TOP  = 50                // first line of the bars
.const BARS = 36
.const COLORS = List().add(6, 11, 4, 14, 3, 13, 1, 1, 1, 13, 3, 14, 4, 11, 6)
.const phase = $02
calculate: {                    // takes nearly all lines that are left
    ldx #199
    lda #0
!:  sta bars,x
    dex
    bne !-
    inc phase
    lda phase
    sta angle
    ldy #BARS
bar:
    lda angle: #0
    clc
    adc #7
    sta angle
    tax
    lda sine,x
    tax
    .for (var i = 0; i < COLORS.size(); i++) {
        lda #COLORS.get(i)
        sta bars + i,x
    }
    dey
    bne bar
    rts
}
show: {                         // one color for each line
    ldx #TOP
    ldy #0
line:
    lda bars,y
!:  cpx $d012
    bne !-
    sta $d020
    inx
    iny
    cpy #200
    bne line
    lda #0
wait:
    cpx $d012
    bne wait
    sta $d020
    rts
}
demo: {
    lda #251
!:  cmp $d012
    bne !-
    jsr from_queue              // in line 251 of every frame
    lda filled
    bne !+
    inc lost
!:  inc turn
    lda turn
    and #3
    beq music
    jsr calculate               // three frames of four: no time for the player
calculated:                     //! pal: line=48 hits>=100
    jmp picture
music:                          // the fourth frame: four frames of music
    .for (var i = 0; i < 4; i++) jsr ahead
    bit $d011                   // for the test: this must end before the new frame
    bmi picture
    inc lost
picture:
    jsr show
shown:                          //! pal: line=250 hits>=100
                                //! picture: images/tight-time.png
    lda lost
    beq demo
    lda #2
    sta $d020
    jmp *
turn: .byte 0
lost: .byte 0
}
.align $100
sine: .fill 256, round(92 + 92*sin(i*2*PI/256))
bars: .fill 200, 0

// ---- test ----
.const n = $03
.macro Start() {                // both methods from the beginning
    lda #<RECORD
    sta q
    lda #>RECORD
    sta q+1
    StartPlayer()
}
.macro StartPlayer() {
    jsr init
    lda #0
    sta filled
    sta ahead.place
    sta from_queue.place
}
.macro Frames(number, routine) {
    lda #<number
    sta n
    lda #>number
    sta n+1
!:  jsr routine
    lda n
    bne !+
    dec n+1
!:  dec n
    lda n
    ora n+1
    bne !--
}
start:
    TestInit()
    lda #$60                    // RTS: play does not write to the SID any more
    sta copy
    jsr init
    jsr make_record
recorded:
    Start()
    Frames(ROUND, compare)      // both give the same
    StartPlayer()
    Frames(ROUND, compare)      // also when the record has started again by itself
    Start()
    Frames(ROUND, time_ahead)
    Cycles(484, 1340)
    Start()
    Frames(ROUND, time_queue)
    Cycles(193, 193)
    Start()
    Frames(ROUND, time_record)
    Cycles(112, 616)
    Start()
    .for (var i = 0; i < 5; i++) jsr ahead
    lda #$0f
    sta $d418
    jmp demo

time_ahead:
    Timed(ahead)
    jmp from_queue
time_queue:
    jsr ahead
    Timed(from_queue)
    rts
time_record:
    Timed(from_record)
    rts
compare: {
    jsr test_random             // the queue gets a few frames, or none
    and #3
    tax
!:  stx x
    jsr ahead
    ldx x: #0
    dex
    bpl !-
    lda #$34                    // RAM in place of the SID: now we can read what was written
    sta $01
    jsr from_record
    ldx #20
!:  lda $d400,x
    sta copied,x
    lda #$ee
    sta $d400,x
    dex
    bpl !-
    jsr from_queue
    ldx #20
!:  lda $d400,x
    cmp copied,x
    bne wrong
    dex
    bpl !-
    ldx #20                     // the record writes only what changes
!:  lda copied,x
    sta $d400,x
    dex
    bpl !-
    lda #$35
    sta $01
    rts
wrong:
    lda #$35
    sta $01
    Fail()
copied: .fill 21, 0
}

#import "measure.asm"
.errorif * > RECORD, "no room for the record"
