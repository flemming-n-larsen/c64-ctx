// Explained in basic/routines.md: BASIC ROM addresses: every statement and function, and routines for your own commands.
BasicUpstart2(start)
//! run: cycles=7000000

.const CHKCOM = $aefd           // skips a comma, or SYNTAX ERROR
.const GETBYT = $b79e           // value from 0 to 255 in X
.const FRMNUM = $ad8a           // any number to FAC
.const GETADR = $b7f7           // FAC to $14/$15
.const LINPRT = $bdcd           // prints A * 256 + X
.const PLOT   = $fff0           // carry clear: cursor to row X, column Y

* = $0810
// Called from BASIC with SYS: what stands after the address is read here.
print_at:
    jsr CHKCOM
    jsr GETBYT
    stx row
    jsr CHKCOM
    jsr GETBYT
    stx column
    jsr CHKCOM
    jsr FRMNUM
    jsr GETADR
    ldx row
    ldy column
    clc
    jsr PLOT
    ldx $14
    lda $15
    jmp LINPRT
row:    .byte 0
column: .byte 0

// ---- test ----
#import "measure.asm"
start:
    TestInit()
    lda #<parameters - 1        // as if BASIC stood at ",10,2*3,60000"
    sta $7a
    lda #>parameters - 1
    sta $7b
    jsr $0073                   // CHRGET
    jsr print_at
    ldx #4
!:  lda $0400 + 10 * 40 + 6,x   // the four digits after the first
    cmp digits - 1,x
    bne !+
    dex
    bne !-
    lda $0400 + 10 * 40 + 6
    cmp #'6'
!:  Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
parameters:
    .text ",10,2"
    .byte $ac                   // token for *
    .text "3,60000"
    .byte 0
digits:
    .text "0000"
