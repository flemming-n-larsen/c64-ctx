// Explained in math/divide.md: Divide 8- and 16-bit numbers with remainder, by any number or by 3, 5, 7 and 10.
BasicUpstart2(start)
//! run: cycles=66000000

.const num = $fb                // number to divide, becomes the quotient; low byte first
.const den = $fd                // divisor
.const rem = $f9                // remainder (16 bits)
.const tmp = $f8

* = $0810
// num / den, both 8 bits: quotient in num, remainder in A
div8: {
    lda #0
    ldx #8
    asl num
next:
    rol
    bcs take                    // only needed when den is over 128
    cmp den
    bcc skip
take:
    sbc den
    sec
skip:
    rol num
    dex
    bne next
    rts
}
div8_end:

// num / den, both 16 bits: quotient in num, remainder in rem
div16: {
    lda #0
    sta rem
    sta rem+1
    ldx #16
next:
    asl num
    rol num+1
    rol rem
    rol rem+1
    bcs take                    // only needed when den is over 32768
    lda rem
    cmp den
    lda rem+1
    sbc den+1
    bcc skip
take:
    lda rem
    sbc den
    sta rem
    lda rem+1
    sbc den+1
    sta rem+1
    inc num
skip:
    dex
    bne next
    rts
}
div16_end:

// A / 3
div3: {
    sta tmp
    lsr
    adc #21
    lsr
    adc tmp
    ror
    lsr
    adc tmp
    ror
    lsr
    adc tmp
    ror
    lsr
    rts
}
div3_end:

// A / 5
div5: {
    sta tmp
    lsr
    adc #13
    adc tmp
    ror
    lsr
    lsr
    adc tmp
    ror
    adc tmp
    ror
    lsr
    lsr
    rts
}
div5_end:

// A / 7
div7: {
    sta tmp
    lsr
    lsr
    lsr
    adc tmp
    ror
    lsr
    lsr
    adc tmp
    ror
    lsr
    lsr
    rts
}
div7_end:

// A / 10
div10: {
    lsr
    sta tmp
    lsr
    adc tmp
    ror
    lsr
    lsr
    adc tmp
    ror
    adc tmp
    ror
    lsr
    lsr
    rts
}
div10_end:

// signed A / 2, rounded down: -3 becomes -2, and -1 stays -1
half: {
    cmp #$80
    ror
    rts
}
half_end:

// ---- test ----
.const n = $02
.const m = $03
.const q = $04
.const r = $05
.const product = $06
.const x16 = $0a
.const y16 = $0c
.errorif div8_end - div8 != 22, "size"
.errorif div16_end - div16 != 46, "size"
.errorif div10_end - div10 != 18, "size"
.errorif div3_end - div3 != 19, "size"
.errorif div5_end - div5 != 19, "size"
.errorif div7_end - div7 != 16, "size"
.errorif half_end - half != 4, "size"

start:
    TestInit()
    ldx #0
    stx n
    stx q
    stx r
    inx
    stx m
all:                            // all numbers with all divisors 1-255
    lda n
    sta num
    lda m
    sta den
    Timed(div8)
    cmp r
    Equal()
    lda num
    cmp q
    Equal()
    inc r                       // the next right answer by counting
    lda r
    cmp m
    bne !+
    lda #0
    sta r
    inc q
!:  inc n
    bne all
    lda #0
    sta q
    sta r
    inc m
    bne all
    Cycles(168, 200)

    ldy #0
!:  tya
    Timed(div3)
    cmp div3_want,y
    Equal()
    iny
    bne !-
    Cycles(30, 30)
!:  tya
    Timed(div5)
    cmp div5_want,y
    Equal()
    iny
    bne !-
    Cycles(30, 30)
!:  tya
    Timed(div7)
    cmp div7_want,y
    Equal()
    iny
    bne !-
    Cycles(27, 27)
!:  tya
    Timed(div10)
    cmp div10_want,y
    Equal()
    iny
    bne !-
    Cycles(30, 30)
!:  tya
    Timed(half)
    cmp halves,y
    Equal()
    iny
    bne !-
    Cycles(4, 4)
    ldy #0
    sty n
    jmp big

big:                            // 16384 random pairs: quotient * den + rem = number, rem < den
    jsr test_random
    sta x16
    sta num
    jsr test_random
    sta x16+1
    sta num+1
    jsr test_random
    sta y16
    jsr test_random
    ldx n                       // divisors of all sizes
shorter:
    cpx #16
    bcc !+
    lsr
    ror y16
    pha
    txa
    sec
    sbc #16
    tax
    pla
    jmp shorter
!:  sta y16+1
    ora y16
    beq big
    lda y16
    sta den
    lda y16+1
    sta den+1
    Timed(div16)
    lda rem
    cmp den
    lda rem+1
    sbc den+1
    Less()
    lda rem
    sta product
    lda rem+1
    sta product+1
    lda #0
    sta product+2
    ldy #16                     // product = rem + quotient * den, 24 bits kept
    sta y16+2
mul:
    lsr num+1
    ror num
    bcc !+
    clc
    lda product
    adc y16
    sta product
    lda product+1
    adc y16+1
    sta product+1
    lda product+2
    adc y16+2
    sta product+2
!:  asl y16
    rol y16+1
    rol y16+2
    dey
    bne mul
    lda product
    cmp x16
    Equal()
    lda product+1
    cmp x16+1
    Equal()
    lda product+2
    Equal()
    inc n
    beq !+
    jmp big
!:  inc m
    lda m
    cmp #64
    beq !+
    jmp big
!:  lda #<$ffff                 // most cycles: 65535 / 1
    sta num
    sta num+1
    ldx #1
    stx den
    dex
    stx den+1
    Timed(div16)
    lda num
    and num+1
    cmp #$ff
    Equal()
    stx num                     // fewest: 0 / 1
    stx num+1
    Timed(div16)
    lda num
    ora num+1
    Equal()
    Cycles(681, 1033)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

div3_want: .fill 256, floor(i/3)
div5_want: .fill 256, floor(i/5)
div7_want: .fill 256, floor(i/7)
div10_want: .fill 256, floor(i/10)
halves: .fill 256, floor((i < 128 ? i : i-256)/2)

#import "measure.asm"
