// Explained in asm/kickassembler.md: What each Kick Assembler directive makes, byte by byte, and its pitfalls.
BasicUpstart2(start)            // the line 10 SYS

// ---- what each line makes ----
.const COLS = 40
.var   row  = 2
.eval  row  = row + 1
.enum { UP, DOWN, FIRE = 16 }
.struct Point { x, y }
.label SCREEN = $0400

.function half(n) {
    .return floor(n / 2)
}
.macro Poke(address, value) {
    lda #value
    sta address
}
.pseudocommand mov from : to {
    lda from
    sta to
}

//! run: cycles=6000000
* = $1000 "what the directives make"
made:
    .byte 1, $10, %101, 'a', 'A'          // one byte each
    .word $1234                           // low byte first
    .dword $12345678
    .text "aB1"                           // screen codes!
    .encoding "screencode_upper"
    .text "AB1"
    .encoding "petscii_upper"
    .text "AB1"
    .encoding "petscii_mixed"
    .text "aB1"
    .encoding "screencode_mixed"
    .text @"a\$ff"                        // @: a byte as \$ff
    .fill 4, i * 3                        // i counts from 0
    .fill 2, [7, 8]
    .fillword 2, $0100 + i
    .byte COLS, row, DOWN, FIRE, half(7), 7 / 2
    .byte <$12fe + 1, >$12fe + 2          // the calculation comes first
    .byte 2 + 3 * 4, [2 + 3] * 4, 1 << 3, $ff ^ $0f, mod(17, 5)
    .for (var i = 0; i < 3; i++) .byte i * i
    .while (row > 0) { .byte row
        .eval row = row - 1 }            /* 3, 2, 1 */
    .if (COLS == 40) { .byte 1 } else { .byte 2 }
    .byte COLS > 30 ? 5 : 6
    .byte List().add(9, 8, 7).get(1), Hashtable().put("a", 4).get("a")
    .byte Point(3, 4).y
    .byte LDA_IMM, RTS, STA_ABSX, asmCommandSize(STA_ABSX)
made_end:

want:
    .byte $01, $10, $05, $01, $41
    .byte $34, $12
    .byte $78, $56, $34, $12
    .byte $01, $42, $31
    .byte $01, $02, $31
    .byte $41, $42, $31
    .byte $41, $c2, $31
    .byte $01, $ff
    .byte 0, 3, 6, 9
    .byte 7, 8, 7, 8
    .byte $00, $01, $01, $01
    .byte 40, 3, 1, 16, 3, 3
    .byte $ff, $13
    .byte 14, 20, 8, $f0, 2
    .byte 0, 1, 4
    .byte 3, 2, 1
    .byte 1
    .byte 5
    .byte 8, 4
    .byte 4
    .byte $a9, $60, $9d, 3
want_end:
.errorif made_end - made != want_end - want, "size " + (made_end - made) + " " + (want_end - want)

// ---- instructions ----
* = $1100 "code"
.label zp = $fb
code:
    Poke($d020, 6)                        // macro
    mov #1 : SCREEN                       // pseudo command
    mov table,x : SCREEN,y
    lda zp                                // two bytes: zero page
    lda.abs zp                            // three bytes, if you need them
    lda later                             // three bytes: not known yet
    lda.zp later                          // two bytes
    jmp [code]                            // [ ] calculates, ( ) means indirect
    jmp (code)
!:  dex
    bne !-                                // the one before
    beq !+                                // the next one
    nop
!:  lda smc: #0                           // a label on the number
    sta smc
loop: {
    inx
    bne loop                              // the label of the block
  inner:
    rts
}
    jsr loop.inner                        // a label in the block
code_end:
.label later = $fc

codewant:
    .byte $a9, 6, $8d, $20, $d0
    .byte $a9, 1, $8d, $00, $04
    .byte $bd, <table, >table, $99, $00, $04
    .byte $a5, $fb
    .byte $ad, $fb, $00
    .byte $ad, $fc, $00
    .byte $a5, $fc
    .byte $4c, $00, $11
    .byte $6c, $00, $11
    .byte $ca, $d0, $fd, $f0, $01, $ea
    .byte $a9, 0, $8d, <smc, >smc
    .byte $e8, $d0, $fd, $60
    .byte $20, <loop.inner, >loop.inner
codewant_end:
.errorif code_end - code != codewant_end - codewant, "code size " + (code_end - code) + " " + (codewant_end - codewant)

.align $100                               // on to the next page
table: .lohifill 4, 320 * i               // table.lo and table.hi
.errorif (<table) != 0, "not aligned"
.errorif (>table) != (>(table.hi + 3)), "the table crosses a page"

// Stored here, but made to run at $c000
moved: .pseudopc $c000 {
    there: jmp there
}

// ---- test ----
start:
    TestInit()
    ldx #made_end - made - 1
!:  lda made,x
    cmp want,x
    Equal()
    dex
    bpl !-
    ldx #code_end - code - 1
!:  lda code,x
    cmp codewant,x
    Equal()
    dex
    bpl !-
    lda table.lo + 1              // 320 = $0140
    cmp #$40
    Equal()
    lda table.hi + 3              // 960 = $03c0
    cmp #$03
    Equal()
    lda moved + 2                 // jmp $c000
    cmp #$c0
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
