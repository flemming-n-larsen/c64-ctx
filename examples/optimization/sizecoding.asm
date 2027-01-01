// Explained in optimization/sizecoding.md: ROM routines that clear, add, copy and set pointers in 3 bytes, with their effects checked; tested.
// ROM routines that save bytes. Each is called, and its effect is checked.
BasicUpstart2(start)

* = $0810
start:
    sei
    // clear one register and one or more bytes
    Clears($f345, List().add($99))
    Is(regA, 0)
    Clears($e6fc, List().add($d3))
    Is(regA, 0)
    Clears($abba, List().add($13))
    Is(regX, 0)
    Clears($b785, List().add($0d))
    Is(regX, 0)
    Is(regY, $55)
    Clears($f498, List().add($02a1))
    Is(regY, 0)
    Clears($b8f7, List().add($61, $66))
    Is(regA, 0)
    Clears($a687, List().add($10, $3e))
    Is(regA, 0)

    // store A, X and Y in a row, and 0 below them
    Call($af87)
    Is($62, 0)
    Is($63, $77)
    Is($64, $66)
    Is($65, $55)

    // add A to a 16-bit number: $12f0 + $55 = $1345
    Adds($a8fc, $7a)
    Adds($b699, $35)
    Adds($b5f8, $22)
    Is(regA, $45)
    Is(regX, $13)
    Adds($b6cb, $33)
    Is($22, $66)                // this one also stores X and Y
    Is($23, $77)

    // pointers to row 5 of the screen and of the colors
    ldx #5
    jsr $e9f0
    Is($d1, <($0400 + 5*40))
    Is($d2, >($0400 + 5*40))
    jsr $ea24
    Is($f3, <($d800 + 5*40))
    Is($f4, >($d800 + 5*40))

    // clear row 5
    lda #1
    sta $0400 + 5*40
    sta $0400 + 5*40 + 39
    ldx #5
    jsr $e9ff
    Is($0400 + 5*40, $20)
    Is($0400 + 5*40 + 39, $20)

    // copy X pages, the last page first
    lda #1
    sta $4000
    lda #2
    sta $42ff
    lda #0
    sta $5a
    sta $58
    lda #>$4200                 // the last of three pages
    sta $5b
    lda #>$6200
    sta $59
    ldx #3
    jsr $a3e8
    Is($6000, 1)
    Is($62ff, 2)

    // $2C hides the next two bytes: two entries, one routine
    jsr two
    Is(regA, 2)
    jsr one
    Is(regA, 1)
passed:                         //! pal: line=0-311 hits>=10
    jmp start
failed:
    inc $d020
    jmp failed

one:
    lda #1
    .byte $2c                   // BIT absolute: skips LDA #2
two:
    lda #2
    sta regA
    rts

.macro Call(routine) {
    lda #$55
    ldx #$66
    ldy #$77
    jsr routine
    sta regA
    stx regX
    sty regY
}
.macro Is(address, value) {
    lda address
    cmp #value
    beq !+
    jmp failed
!:
}
.macro Clears(routine, places) {
    lda #$ff
    .for (var i = 0; i < places.size(); i++) sta places.get(i)
    Call(routine)
    .for (var i = 0; i < places.size(); i++) Is(places.get(i), 0)
}
.macro Adds(routine, number) {
    lda #$f0
    sta number
    lda #$12
    sta number+1
    Call(routine)
    Is(number, $45)
    Is(number+1, $13)
}
regA: .byte 0
regX: .byte 0
regY: .byte 0
