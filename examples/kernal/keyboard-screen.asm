// Explained in kernal/keyboard-screen.md: Screen and keyboard calls of the KERNAL with their cost in cycles, and a line from the user.
BasicUpstart2(start)
//! run: cycles=7000000

.const CHRIN  = $ffcf
.const CHROUT = $ffd2
.const GETIN  = $ffe4
.const SCREEN = $ffed
.const PLOT   = $fff0

* = $0810
// Let the user write a line, with cursor and editing. Out: text in line, X = its length
readline: {
    ldx #0
!:  jsr CHRIN                   // waits for RETURN, then gives the line, one character per call
    cmp #13
    beq !+
    sta line,x
    inx
    bne !-
!:  rts
}
line: .fill 80, 0

// ---- test ----
start:
    lda #1                      // no flashing cursor
    sta $cc
    TestInit()
    jsr SCREEN                  // 40 columns, 25 rows
    cpx #40
    Equal()
    cpy #25
    Equal()
    lda #147                    // clear the screen
    Timed(CHROUT)
    Cycles(37683, 37683)
    sec                         // cursor: row 0, column 0
    jsr PLOT
    cpx #0
    Equal()
    cpy #0
    Equal()

    ldy #20                     // letters in the middle of a row
!:  lda #'A'
    Timed(CHROUT)
    dey
    bne !-
    Cycles(266, 266)
    lda $0400                   // PETSCII $41 is screen code 1
    cmp #1
    Equal()
    lda #13                     // RETURN, no scrolling
    Timed(CHROUT)
    Cycles(219, 219)

    clc                         // set the cursor: row 24, column 0
    ldx #24
    ldy #0
    Timed(PLOT)
    Cycles(108, 108)
    lda #13                     // the screen scrolls
    Timed(CHROUT)
    Cycles(31680, 31680)

    lda #0                      // no key in the buffer
    sta $c6
    Timed(GETIN)
    Cycles(18, 18)
    lda #'X'                    // one key
    sta $0277
    inc $c6
    Timed(GETIN)
    cmp #'X'
    Equal()
    Cycles(53, 53)

    ldx #3                      // "HEY" and RETURN, as if the user wrote it
!:  lda keys,x
    sta $0277,x
    dex
    bpl !-
    lda #4
    sta $c6
    cli
    jsr readline
    sei
    cpx #3
    Equal()
!:  lda line - 1,x
    cmp keys - 1,x
    Equal()
    dex
    bne !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
.encoding "petscii_upper"
keys:   .text "HEY"
        .byte 13

#import "measure.asm"
