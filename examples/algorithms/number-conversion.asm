// Explained in algorithms/number-conversion.md: Numbers as decimal or hex digits, BCD, digits back to a number, and bits reversed.
BasicUpstart2(start)
//! run: cycles=196000000

.const num = $fb                // 16-bit number, low byte first
.const tmp = $fd

* = $0810
// A as decimal digits: hundreds in X, tens in Y, ones in A
dec8: {
    ldx #'0'-1
    sec
!:  inx
    sbc #100
    bcs !-
    adc #100
    ldy #'0'-1
    sec
!:  iny
    sbc #10
    bcs !-
    adc #10+'0'
    rts
}
dec8_end:

// num as five decimal digits in text. Changes num.
dec16: {
    ldx #0
digit:
    ldy #'0'
subtract:
    lda num
    sec
    sbc low,x
    sta tmp
    lda num+1
    sbc high,x
    bcc done
    sta num+1
    lda tmp
    sta num
    iny
    bne subtract
done:
    tya
    sta text,x
    inx
    cpx #4
    bne digit
    lda num
    ora #'0'
    sta text+4
    rts
low:  .byte <10000, <1000, <100, <10
high: .byte >10000, >1000, >100, >10
}
dec16_end:

// num as BCD: 5 digits in bcd, lowest byte first. Changes num.
bcd16: {
    lda #0
    sta bcd
    sta bcd+1
    sta bcd+2
    ldx #16
    sed
next:
    asl num
    rol num+1
    lda bcd                     // bcd = 2 * bcd + the next bit
    adc bcd
    sta bcd
    lda bcd+1
    adc bcd+1
    sta bcd+1
    rol bcd+2                   // the highest digit is at most 6
    dex
    bne next
    cld
    rts
}
bcd16_end:

// Decimal digits at text,x as a number in num. Stops at the first character that is not a digit.
number: {
    lda #0
    sta num
    sta num+1
next:
    lda text,x
    sec
    sbc #'0'
    cmp #10
    bcs done
    pha
    lda num                     // num = 10 * num
    ldy num+1
    asl
    rol num+1
    asl
    rol num+1
    adc num
    sta num
    tya
    adc num+1
    asl num
    rol
    sta num+1
    pla
    clc                         // + the digit
    adc num
    sta num
    bcc !+
    inc num+1
!:  inx
    bne next
done:
    rts
}
number_end:

// A as two hexadecimal digits: high in A, low in X
hex8: {
    pha
    and #15
    tax
    lda digits,x
    tax
    pla
    lsr
    lsr
    lsr
    lsr
    tay
    lda digits,y
    rts
.encoding "screencode_mixed"
digits: .text "0123456789abcdef"
}
hex8_end:

// The bits of A in opposite order
reverse: {
    sta tmp
    lda #1                      // the 1 falls out after 8 bits
!:  lsr tmp
    rol
    bcc !-
    rts
}
reverse_end:

// Hexadecimal digits at text,x as a number in num. Stops at the first other character.
// The letters are letter to letter + 5, after AND #mask has removed the SHIFT bits.
.macro HexNumber(letter, mask) {
    lda #0
    sta num
    sta num+1
next:
    lda text,x
    sec
    sbc #'0'
    cmp #10
    bcc digit
    lda text,x
    and #mask
    sbc #letter                 // the carry is set here
    cmp #6
    bcs done
    adc #10
digit:
    asl                         // the digit to the upper half
    asl
    asl
    asl
    ldy #4
!:  asl                         // and from there into num
    rol num
    rol num+1
    dey
    bne !-
    inx
    bne next
done:
    rts
}
.align $40                      // no branch crosses a page
hexnumber: HexNumber($41, $7f)  // PETSCII
hexnumber_end:
.align $40
hexscreen: HexNumber($01, $3f)  // screen codes

text: .fill 6, 0                // the last one ends the number
bcd:  .fill 3, 0

// ---- test ----
.const n = $02
.const count = $04              // five decimal digits, counted by hand
.errorif dec8_end - dec8 != 21, "size"
.errorif dec16_end - dec16 != 53, "size"
.errorif bcd16_end - bcd16 != 44, "size"
.errorif number_end - number != 53, "size"
.errorif hex8_end - hex8 != 34, "size"
.errorif hexnumber_end - hexnumber != 47, "size"
.errorif reverse_end - reverse != 10, "size"

start:
    TestInit()
    jsr zero
all8:
    lda n
    Timed(dec8)
    cmp count+4
    Equal()
    cpx count+2
    Equal()
    cpy count+3
    Equal()
    jsr one_more
    lda n
    bne all8
    Cycles(24, 94)

    jsr zero
all16:
    jsr load
    Timed(dec16)
    ldx #4
!:  lda text,x
    cmp count,x
    Equal()
    dex
    bpl !-
    jsr one_more
    bne all16
    Cycles(162, 1282)

    jsr zero
allbcd:
    jsr load
    Timed(bcd16)
    lda count+4
    ldx count+3
    ldy #0
    jsr pair
    lda count+2
    ldx count+1
    iny
    jsr pair
    lda count
    ldx #'0'
    iny
    jsr pair
    jsr one_more
    bne allbcd
    Cycles(739, 739)

    jsr zero
alltext:
    ldx #4
!:  lda count,x
    sta text,x
    dex
    bpl !-
    ldx #0
    Timed(number)
    cpx #5
    Equal()
    lda num
    cmp n
    Equal()
    lda num+1
    cmp n+1
    Equal()
    jsr one_more
    bne alltext
    Cycles(401, 409)

    ldy #0
allhex:
    sty n
    tya
    Timed(hex8)
    cmp high_digit,y            // Y is the high digit now
    Equal()
    sty n+1
    stx count
    lda n
    and #15
    tax
    lda high_digit,x
    cmp count
    Equal()
    tya
    asl
    asl
    asl
    asl
    sta count
    txa
    ora count
    cmp n
    Equal()
    ldy n
    iny
    bne allhex
    Cycles(31, 31)

    ldx #0
allbits:
    txa
    Timed(reverse)
    cmp reversed,x
    Equal()
    inx
    bne allbits
    Cycles(84, 84)

    HexPairs(hexnumber, $41)    // A to F
    HexPairs(hexnumber, $c1)    // the same with SHIFT
    HexPairs(hexscreen, $01)
    HexPairs(hexscreen, $41)
    Cycles(413, 465)
    HexAll(hexnumber, $41, $7f)
    HexAll(hexscreen, $01, $3f)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

zero:
    lda #0
    sta n
    sta n+1
    lda #'0'
    ldx #4
!:  sta count,x
    dex
    bpl !-
    rts
load:
    lda n
    sta num
    lda n+1
    sta num+1
    rts
one_more: {                     // Z = 1 after 65535
    ldx #4
next:
    inc count,x
    lda count,x
    cmp #'9'+1
    bne done
    lda #'0'
    sta count,x
    dex
    bpl next
done:
    inc n
    bne !+
    inc n+1
!:  lda n
    ora n+1
    rts
}
pair: {                         // digits X and A must be the BCD byte Y
    and #15
    sta low
    txa
    asl
    asl
    asl
    asl
    ora low: #0
    cmp bcd,y
    Equal()
    rts
}
// Four digits: every byte as the upper half of the number, another one as the lower half
.macro HexPairs(routine, letter) {
    lda #0
    sta n
next:
    lda n
    eor #$11
    sta n+1
    ldx #0
    lda n
    jsr two
    lda n+1
    jsr two
    lda #0
    sta text,x
    tax
    Timed(routine)
    cpx #4
    Equal()
    lda num+1
    cmp n
    Equal()
    lda num
    cmp n+1
    Equal()
    inc n
    beq end
    jmp next
two:
    pha
    lsr
    lsr
    lsr
    lsr
    jsr one
    pla
    and #15
one:
    tay
    lda chars,y
    sta text,x
    inx
    rts
chars: .fill 16, i < 10 ? $30 + i : letter + i - 10
end:
}
// Every character alone: a digit gives its value, all others stop the routine at once
.macro HexAll(routine, letter, mask) {
    lda #0
    sta text+1
    sta n
next:
    lda n
    sta text
    ldx #0
    jsr routine
    ldy n
    lda num
    cmp value,y
    Equal()
    txa
    cmp places,y
    Equal()
    inc n
    bne next
    jmp end
value:  .fill 256, max(hexvalue(i, letter, mask), 0)
places: .fill 256, hexvalue(i, letter, mask) < 0 ? 0 : 1
end:
}
.function hexvalue(c, letter, mask) {
    .if (c >= $30 && c <= $39) .return c - $30
    .var l = (c & mask) - letter
    .if (l >= 0 && l < 6) .return l + 10
    .return -1
}
high_digit: .text "0123456789abcdef"
.function mirror(b) {
    .var r = 0
    .for (var i = 0; i < 8; i++) .if ((b & (1 << i)) != 0) .eval r = r | (128 >> i)
    .return r
}
reversed: .fill 256, mirror(i)

#import "measure.asm"
