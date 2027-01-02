// Explained in asm/rosetta.md: Read source written for ACME, 64tass or ca65, and turn it into Kick Assembler.
BasicUpstart2(start)
//! run: cycles=6000000

* = $1000
made:
// ACME: !scr "Test"
    .encoding "screencode_mixed"
    .text "Test"
// ACME: !pet "Test"
    .encoding "petscii_mixed"
    .text "Test"
// ACME: !raw "Test"
    .encoding "ascii"
    .text "Test"
// 64tass: .text "oeU" without .enc
    .encoding "petscii_mixed"
    .text "oeU"
// 64tass: .null "single", 32, "string"
    .text "single"
    .byte 32
    .text "string"
    .byte 0
// 64tass: .ptext "single", 32, "string"
    .byte ptext_end - * - 1
    .text "single"
    .byte 32
    .text "string"
ptext_end:
// 64tass: .enc "screen" and .text "screen codes"
    .encoding "screencode_mixed"
    .text "screen codes"
// ACME: !hex f0f1f2f3
    .byte $f0, $f1, $f2, $f3
// ca65 takes the low byte first: <address + 1 there is (<address) + 1 here
    .byte (<$12fe) + 1, <$12ff + 1
// ca65: .repeat 3, i             ACME: !for i, 0, 2 { }
    .for (var i = 0; i < 3; i++) {
        .byte i
    }
// 64tass: .logical $300 .. .here ACME: !pseudopc $300 { }
    .pseudopc $0300 {
    drive:
        lda #$80
        sta $00
        jmp drive
    }
// 64tass, a macro in the manual: #copy label, $500
    copy(label, 3, $0500)
label: .byte 1, 2, 3
// MADS: dta a($2320, $4444)      PAL: .word $2320,$4444
    .word $2320, $4444
// MADS: .he 0 55 AA FF
    .byte $00, $55, $aa, $ff
// PAL: .byte <$1234,>$1234
    .byte <$1234, >$1234
made_end:

.macro copy(from, size, to) {
    ldx #size
lp: lda from,x
    sta to,x
    dex
    bpl lp
}

// The bytes that the manuals of ACME and 64tass show
want:
    .byte $54, $05, $13, $14
    .byte $d4, $45, $53, $54
    .byte $54, $65, $73, $74
    .byte $4f, $45, $d5
    .byte $53, $49, $4e, $47, $4c, $45, $20, $53, $54, $52, $49, $4e, $47, $00
    .byte $0d, $53, $49, $4e, $47, $4c, $45, $20, $53, $54, $52, $49, $4e, $47
    .byte $13, $03, $12, $05, $05, $0e, $20, $03, $0f, $04, $05, $13
    .byte $f0, $f1, $f2, $f3
    .byte $ff, $00
    .byte 0, 1, 2
    .byte $a9, $80, $85, $00, $4c, $00, $03
    .byte $a2, 3, $bd, <label, >label, $9d, $00, $05, $ca, $10, $f7
    .byte 1, 2, 3
    .byte $20, $23, $44, $44
    .byte $00, $55, $aa, $ff
    .byte $34, $12
want_end:
.errorif made_end - made != want_end - want, "size"

// ---- test ----
start:
    TestInit()
    ldx #made_end - made - 1
!:  lda made,x
    cmp want,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
