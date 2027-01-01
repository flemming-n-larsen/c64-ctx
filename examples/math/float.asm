// Explained in math/float.md: Use BASIC's floating-point routines from assembly: addresses, format and cycles.
BasicUpstart2(start)
//! run: cycles=7000000

.const MOVFM  = $bba2           // number at A/Y (low/high byte) to FAC
.const MOVMF  = $bbd4           // FAC to X/Y (low/high byte)
.const FADD   = $b867           // number at A/Y + FAC
.const FSUB   = $b850           // number at A/Y - FAC
.const FMULT  = $ba28           // number at A/Y * FAC
.const FDIV   = $bb0f           // number at A/Y / FAC
.const FPWRT  = $bf7b           // ARG ^ FAC
.const MOVAF  = $bc0c           // FAC, rounded, to ARG
.const NEGOP  = $bfb4           // -FAC
.const ABS    = $bc58
.const INT    = $bccc           // rounded down
.const SQR    = $bf71
.const LOG    = $b9ea           // natural logarithm
.const EXP    = $bfed           // e ^ FAC
.const COS    = $e264           // angles in radians
.const SIN    = $e26b
.const TAN    = $e2b4
.const ATN    = $e30e
.const GIVAYF = $b391           // signed 16-bit number, A = high byte, Y = low byte, to FAC
.const SNGFLT = $b3a2           // Y = 0-255 to FAC
.const GETADR = $b7f7           // FAC, 0-65535, to $14/$15 (also Y = low, A = high)
.const FOUT   = $bddd           // FAC to text at $0100, ends with a zero byte

* = $0810
start:
    TestInit()
// 3 * 2.5 with whole numbers in and text out
    ldy #3
    Timed(SNGFLT)
    Cycles(302, 302)
    lda #<two5
    ldy #>two5
    Timed(FMULT)
    Cycles(1116, 1116)
    Text(" 7.5")
    Load(sixty)                 // 60000 as a 16-bit number
    Timed(GETADR)
    Cycles(178, 178)
    lda $14
    cmp #<60000
    Equal()
    lda $15
    cmp #>60000
    Equal()
    lda #>-300
    ldy #<-300
    Timed(GIVAYF)
    Cycles(376, 376)
    Text("-300")

    Load(three)
    With(FADD, two, 196)
    Text(" 5")
    Load(three)
    With(FSUB, two, 262)
    Text("-1")
    Load(three)
    With(FDIV, two, 2464)
    Text(" .666666667")
    Load(two)                   // 2 ^ 10
    jsr MOVAF
    Load(ten)
    lda $61                     // FPWRT needs the exponent of FAC in A
    Timed(FPWRT)
    Cycles(28406, 28406)
    Text(" 1024")
    Function(NEGOP, two5, "-2.5", 13)
    Function(ABS, minus, " 2.5", 5)
    Function(INT, minus, "-3", 1032)
    Function(SQR, two, " 1.41421356", 43752)
    Function(LOG, ten, " 2.30258509", 20290)
    Function(EXP, one, " 2.71828183", 22882)
    Function(COS, one, " .540302306", 24626)
    Function(SIN, one, " .841470985", 24376)
    Function(TAN, one, " 1.55740772", 47667)
    Function(ATN, one, " .785398163", 36806)

    Load(minus)                 // the bytes of FAC, and of a number in memory
    ldx #5
!:  lda $61,x
    cmp facminus,x
    Equal()
    dex
    bpl !-
    ldx #<copy
    ldy #>copy
    Timed(MOVMF)
    Cycles(94, 94)
    ldx #4
!:  lda copy,x
    cmp minus,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

one:   Float(1)
two:   Float(2)
two5:  Float(2.5)
three: Float(3)
ten:   Float(10)
sixty: Float(60000)
minus: Float(-2.5)
facminus: .byte $82, $a0, $00, $00, $00, $a0     // the last byte: only bit 7, the sign, counts
copy:  .fill 5, 0

// The five bytes of a number in memory
.macro Float(number) {
    .var exponent = number == 0 ? 0 : floor(log(abs(number)) / log(2) + 0.0000000001) + 1
    .var mantissa = number == 0 ? 0 : round(abs(number) / pow(2, exponent) * pow(2, 32))
    .byte number == 0 ? 0 : exponent + 128
    .byte floor(mantissa / pow(2, 24)) - (number > 0 ? 128 : 0)
    .byte mod(floor(mantissa / pow(2, 16)), 256)
    .byte mod(floor(mantissa / 256), 256)
    .byte mod(mantissa, 256)
}
.macro Load(address) {
    lda #<address
    ldy #>address
    jsr MOVFM
}

// ---- test ----
.macro With(routine, address, c) {
    lda #<address
    ldy #>address
    Timed(routine)
    Cycles(c, c)
}
.macro Function(routine, address, text, c) {
    Load(address)
    Timed(routine)
    Cycles(c, c)
    Text(text)
}
.macro Text(text) {
    jsr FOUT
    ldx #0
next:
    lda want,x
    cmp $0100,x
    Equal()
    inx
    cpx #text.size() + 1
    bne next
    beq end
want:
    .encoding "petscii_upper"
    .text text
    .byte 0
end:
}

#import "measure.asm"
