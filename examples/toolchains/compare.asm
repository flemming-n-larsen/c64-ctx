// Explained in toolchains/self-testing.md: Compare two routines: the same result for every input, and which one is faster.
BasicUpstart2(start)
//! run: cycles=75000000

// ---- the two routines. In: A and X. Out: A and X. The labels at their ends give the size. ----
.const m = $fb
.const n = $fc                  // and $fd
.const r = $fe                  // and $ff

// A times X: always eight rounds. Out: A = high byte, X = low byte
first: {
    sta m
    stx n
    lda #0
    ldy #8
    lsr m
loop:
    bcc !+
    clc
    adc n
!:  ror
    ror m
    dey
    bne loop
    ldx m
    rts
}
first_end:

// The same, but it stops when no bits are left in A
second: {
    sta m
    stx n
    lda #0
    sta n+1
    sta r
    sta r+1
    beq test
loop:
    lsr m
    bcc !+
    clc
    lda r
    adc n
    sta r
    lda r+1
    adc n+1
    sta r+1
!:  asl n
    rol n+1
test:
    lda m
    bne loop
    lda r+1
    ldx r
    rts
}
second_end:

// ---- compare them: every A with every X ----
start:
    TestInit()
all:
    lda a_in
    ldx x_in
    Measure(first, one)
    sta a_out
    stx x_out
    lda a_in
    ldx x_in
    Measure(second, two)
    cmp a_out
    bne different
    cpx x_out
    beq same
different:                      // a_in and x_in have the input that gives different results
    Fail()
same:
    inc x_in
    beq !+
    jmp all
!:  inc a_in
    beq !+
    jmp all

!:  lda #$1b                    // show the numbers, with routines of the ROM
    sta $d011
    lda #$93
    jsr $ffd2
    Show(one, first_end - first)
    Show(two, second_end - second)
    Check(one, 137, 153, 169)
    Check(two, 31, 275, 375)
    .errorif first_end - first != 24 || second_end - second != 44, "sizes"
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

a_in:  .byte 0
x_in:  .byte 0
a_out: .byte 0
x_out: .byte 0
one:   Numbers()
two:   Numbers()

.macro Numbers() {
    .word $ffff, 0              // lowest, highest
    .dword 0                    // all together
}
.macro Measure(routine, numbers) {
    ldy #<routine
    sty target
    ldy #>routine
    sty target+1
    ldy #%00011001              // CIA 2 timer A: load $ffff and start
    sty $dd0e
    jsr target: $ffff
    ldy #0
    sty $dd0e
    pha
    sec
    lda #<$ffff - 17            // 17 = the same with a routine that is only RTS
    sbc $dd04
    sta cycles
    lda #>$ffff - 17
    sbc $dd05
    sta cycles+1
    lda cycles                  // lower than the lowest?
    cmp numbers
    lda cycles+1
    sbc numbers+1
    bcs !+
    lda cycles
    sta numbers
    lda cycles+1
    sta numbers+1
!:  lda numbers+2               // higher than the highest?
    cmp cycles
    lda numbers+3
    sbc cycles+1
    bcs !+
    lda cycles
    sta numbers+2
    lda cycles+1
    sta numbers+3
!:  clc
    lda numbers+4
    adc cycles
    sta numbers+4
    lda numbers+5
    adc cycles+1
    sta numbers+5
    bcc !+
    inc numbers+6
    bne !+
    inc numbers+7
!:  pla
}
cycles: .word 0

// bytes, lowest, average, highest. 65,536 inputs: the two high bytes of the sum are the average.
.macro Show(numbers, size) {
    ldx #<size
    lda #>size
    jsr show
    ldx numbers
    lda numbers+1
    jsr show
    ldx numbers+6
    lda numbers+7
    jsr show
    ldx numbers+2
    lda numbers+3
    jsr show
    lda #13
    jsr $ffd2
}
show:
    jsr $bdcd                   // a number in X and A
    lda #' '
    jmp $ffd2
.macro Check(numbers, lowest, average, highest) {
    lda numbers
    cmp #lowest
    Equal()
    lda numbers+6
    cmp #<average
    Equal()
    lda numbers+2
    cmp #<highest
    Equal()
}

#import "measure.asm"
