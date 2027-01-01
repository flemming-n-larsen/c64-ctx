// Explained in optimization/advanced.md: Small tricks next to the plain way: same result, fewer cycles; all measured.
// Tricks and the plain way, side by side: same result, fewer cycles.
BasicUpstart2(start)

.const zp = $fb
.const cases = 5
.const as = List().add($1234, $1234, $1234, $00ff, $8000)
.const bs = List().add($1234, $1235, $1134, $0100, $7fff)

* = $0810
start:
    sei
    lda #$0b                    // display off: no bad lines,
    sta $d011                   // but only from the next frame
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    ldx #loopEnd-loopHere
!:  lda loopHere-1,x            // a copy of the loop in zero page
    sta $20-1,x
    dex
    bne !-
again:
    // count down to 0: no compare
    Begin()
    ldx #0
!:  sta $4000,x
    inx
    cpx #40
    bne !-
    End(481)
    Begin()
    ldx #39
!:  sta $4000,x
    dex
    bpl !-
    End(401)

    // a loop in zero page is not faster
    Begin()
    jsr loopHere
    End(573)
    Begin()
    jsr $20
    End(573)

    // the same loop, but its branch goes to another page
    Begin()
    jsr inside
    End(213)
    Begin()
    jsr across
    End(252)

    // last call in a routine: JMP instead of JSR + RTS
    Begin()
    jsr outer1
    End(24)
    Begin()
    jsr outer2
    End(15)

    // same value in A and X
    Begin()
    lda value
    tax
    End(6)
    Begin()
    lax value
    End(4)
    lax value
    cpx #$c5
    jne failed
    cmp #$c5
    jne failed

    // X = X - 5
    ldx #20
    Begin()
    txa
    sec
    sbc #5
    tax
    End(8)
    ldx #20
    txa
    sbx #5
    cpx #15
    jne failed
    Begin()
    txa
    sbx #5
    End(4)

    // count down in memory and compare
    lda #10
    sta zp
    Begin()
    dec zp
    lda #9
    cmp zp
    End(10)
    Begin()
    lda #8
    dcp zp
    End(7)
    lda #7
    dcp zp
    jne failed

    // eight rounds without a register
    lda #$80
    sta zp
    ldx #0
!:  inx
    lsr zp
    bcc !-
    ror zp                      // back to $80 for the next time
    cpx #8
    jne failed
    lda zp
    cmp #$80
    jne failed

    // CMP leaves the carry clear when A is smaller: no CLC
    lda #10
    cmp #20
    bcs failed
    adc #5
    cmp #15
    bne failed

    // compare two 16-bit numbers: CMP the low bytes, SBC the high bytes
    ldy #cases-1
!:  lda aLow,y
    cmp bLow,y
    lda aHigh,y
    sbc bHigh,y
    lda #0
    rol                         // 1 when a >= b
    cmp larger,y
    bne failed
    dey
    bpl !-
passed:                         //! pal: line=0-311 hits>=50
    jmp again
failed:
    inc $d020
    jmp failed

.pseudocommand jne target {
    beq !+
    jmp target
!:
}

.macro Begin2() {               // as Begin, but keeps A
    pha
    Begin()
    pla
}
.macro Begin() {
    lda #$ff
    sta $dd04
    sta $dd05
    lda #$11
    sta $dd0e
}
.macro End(expected) {          // stop the timer and compare
    lda #0
    sta $dd0e
    lda $dd04
    ldx $dd05
    cmp #<($ffff - 5 - expected)
    beq !+
    jmp failed
!:  cpx #>($ffff - 5 - expected)
    beq !+
    jmp failed
!:
}

inner:
    rts
outer1:
    jsr inner
    rts
outer2:
    jmp inner

value:  .byte $c5

.align $100
loopHere:
    ldx #40
!:  lda $4000,x
    sta $4100,x
    dex
    bne !-
    rts
loopEnd:
inside:
    ldx #40
!:  dex
    bne !-
    rts
    .align $100
    .fill $fc, 0
across:
    ldx #40
!:  dex                         // the last byte of the page
    bne !-
    rts

aLow:   .fill cases, <as.get(i)
aHigh:  .fill cases, >as.get(i)
bLow:   .fill cases, <bs.get(i)
bHigh:  .fill cases, >bs.get(i)
larger: .fill cases, as.get(i) >= bs.get(i) ? 1 : 0
