// Explained in game/hiscore-names.md: Names in the high score table with the joystick, and the table on disk.
BasicUpstart2(start)
//! run: cycles=16000000
//! disk: empty

.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPEN   = $ffc0
.const CLOSE  = $ffc3
.const CHKIN  = $ffc6
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const LOAD   = $ffd5
.const SAVE   = $ffd8

.const PLACES = 5
.const LENGTH = 3               // letters in a name
.const UP = 1                   // bits of the joystick, 1 = pressed
.const DOWN = 2
.const FIRE = 16

* = $0810
// ---- the name ----
// Call once per frame with the joystick in A (1 = pressed) and the place of the score in X.
// Up and down change the letter, fire goes to the next one. Carry set = the name is finished.
enter: {
    sta now
    lda offset,x
    clc
    adc letter
    tay
    lda now                     // only what was not pressed in the last frame
    eor before
    and now
    ldx now
    stx before
    lsr                         // up
    bcs forward
    lsr                         // down
    bcs back
    and #FIRE >> 2
    beq more
    inc letter
    lda letter
    cmp #LENGTH
    bcc more
    lda #0                      // ready for the next name
    sta letter
    sec
    rts
forward:
    lda names,y
    clc
    adc #1
    cmp #'Z' + 1
    bne put
    lda #' '
    bne put
back:
    lda names,y
    cmp #' '
    bne !+
    lda #'Z' + 1
!:  sec
    sbc #1
put:
    cmp #' ' + 1                // between space and A there are signs: jump over them
    bne !+
    lda #'A'
!:  cmp #'A' - 1
    bne !+
    lda #' '
!:  sta names,y
more:
    clc
    rts
now:    .byte 0
before: .byte 0
letter: .byte 0
}
enter_end:
offset: .fill PLACES, i*LENGTH

// ---- the disk ----
// Load the table. No file yet, or no drive: the table in the program stays. Carry set = that.
load_table: {
    lda #file_end - file
    ldx #<file
    ldy #>file
    jsr SETNAM
    lda #1
    ldx #8
    ldy #1                      // to the address in the file
    jsr SETLFS
    lda #0
    jmp LOAD
}
// Save the table: the old file goes first. Out: A = number from the drive, 0 = all is well.
save_table: {
    lda #15                     // command channel: S0:SCORES removes the file
    ldx #8
    ldy #15
    jsr SETLFS
    lda #file_end - command
    ldx #<command
    ldy #>command
    jsr SETNAM
    jsr OPEN
    lda #15
    jsr CLOSE
}
save_only: {
    lda #file_end - file
    ldx #<file
    ldy #>file
    jsr SETNAM
    lda #1
    ldx #8
    ldy #0
    jsr SETLFS
    lda #<table
    sta $fb
    lda #>table
    sta $fc
    lda #$fb
    ldx #<table_end
    ldy #>table_end
    jsr SAVE
    bcs !+                      // no drive
}
// Ask the drive how it went. SAVE itself does not tell when the disk is full or write protected.
drive_status: {
    lda #0
    jsr SETNAM
    lda #15
    ldx #8
    ldy #15
    jsr SETLFS
    jsr OPEN
    ldx #15
    jsr CHKIN
    jsr CHRIN                   // two digits
    and #15
    sta tens
    asl
    asl
    adc tens
    asl
    sta tens
    jsr CHRIN
    and #15
    clc
    adc tens
    sta tens
!:  jsr CHRIN                   // and the rest of the line
    cmp #13
    bne !-
    jsr CLRCHN
    lda #15
    jsr CLOSE
    lda tens: #0
    rts
}
!:  rts
.encoding "petscii_upper"
command: .text "S0:"
file:    .text "SCORES"
file_end:

// ---- the table: this is what the file holds ----
table:
low:    .byte $00, $00, $00, $00, $00
middle: .byte $50, $40, $30, $20, $10
high:   .byte $00, $00, $00, $00, $00
names:  .text "ANNBOBCATDANEVA"
table_end:

// ---- test ----
.errorif enter_end - enter != 99, "size"
start:
    lda #0                      // no messages from the KERNAL
    sta $9d
    jsr load_table              // an empty disk: nothing changes
    bcs !+
    jmp test_failed
!:  cmp #4
    Equal()
    Same(names, want_first)
    jsr save_table              // the first time there is nothing to remove
    cmp #0
    Equal()
    ldx #0                      // play the joystick: place 2 is CAT
play:
    lda sticks,x
    beq played
    stx at
    ldx #2
    jsr enter
    php
    pla
    and #1
    ldx at
    cmp ready,x
    Equal()
    inx
    bne play
played:
    Same(names, want_second)
    jsr save_only               // without removing the old file: nothing is saved
    php
    cmp #63                     // "file exists"
    Equal()
    plp
    jsr save_table
    cmp #0
    Equal()
    ldx #table_end - table - 1
    lda #0
!:  sta table,x
    dex
    bpl !-
    jsr load_table
    Less()
    Same(names, want_second)
    ldx #4
!:  lda middle,x
    cmp want_middle,x
    Equal()
    dex
    bpl !-
    TestInit()
    ldx #2
    lda #0
    Timed(enter)
    lda #UP
    Timed(enter)
    lda #0
    Timed(enter)
    lda #DOWN
    Timed(enter)
    lda #0
    Timed(enter)
    lda #FIRE
    Timed(enter)
    Cycles(51, 75)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
at: .byte 0
.macro Same(a, b) {
    ldx #PLACES*LENGTH - 1
!:  lda a,x
    cmp b,x
    bne bad
    dex
    bpl !-
    bmi good
bad:
    Fail()
good:
}
// C up to E, held for two frames; next; A down to space, down to Z; next; T up to U; done
.const I = 128                  // nothing pressed; bit 7 is not used
sticks: .byte UP, UP, I, UP, I, FIRE, FIRE, I, DOWN, I, DOWN, I, FIRE, I, UP, I, FIRE, 0
ready:  .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
want_first:  .text "ANNBOBCATDANEVA"
want_second: .text "ANNBOBEZUDANEVA"
want_middle: .byte $50, $40, $30, $20, $10
#import "measure.asm"
