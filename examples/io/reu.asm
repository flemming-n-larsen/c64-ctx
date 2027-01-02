// Explained in io/reu.md: Copy, fill, swap and compare with a REU, and find out how big it is.
BasicUpstart2(start)
//! run: cycles=40000000
//! reu: 512
#import "measure.asm"

.const BANKS = 8                // 512 KB, what the test below expects
.const TO_REU = %10010000       // start at once, C64 to REU
.const FROM_REU = %10010001
.const SWAP = %10010010
.const COMPARE = %10010011
.const AGAIN = %00100000        // add it: addresses and length are as before when the transfer is over

.macro Reu(command, c64, reu, length) {
    lda #<c64
    sta $df02
    lda #>c64
    sta $df03
    lda #<reu
    sta $df04
    lda #>reu
    sta $df05
    lda #reu >> 16
    sta $df06
    lda #<length
    sta $df07
    lda #>length
    sta $df08
    lda #command
    sta $df01                   // the CPU stands still from here until the last byte is copied
}

// Is there a REU, and how big? X and A = number of 64 KB banks, high and low byte; 0 = no REU.
// Changes the first byte of each bank.
reusize: {
    ldx #$55
    stx $df04
    stx $df05
    cpx $df04
    bne none
    cpx $df05
    bne none
    inx
    stx $df04
    cpx $df04
    bne none
    lda #0
    sta $df04
    sta $df05
    sta $df08
    sta $df0a
    lda #<byte
    sta $df02
    lda #>byte
    sta $df03
    ldy #1
    sty $df07
    ldx #$ff                    // write the number of the bank, from the highest bank down:
!:  stx byte                    // in a small REU, the numbers of the real banks come last
    stx $df06
    lda #TO_REU + AGAIN
    sta $df01
    dex
    cpx #$ff
    bne !-
    inx
!:  stx $df06                   // read them, from the lowest bank up
    lda #FROM_REU + AGAIN
    sta $df01
    cpx byte
    bne found
    inx
    bne !-
    txa                         // all 256 are there: 16 MB
    ldx #1
    rts
found:
    txa
    ldx #0
    rts
none:
    lda #0
    tax
    rts
byte: .byte 0
}

copyto:
    Reu(TO_REU, $4000, $012345, 8000)
    rts
copyfrom:
    Reu(FROM_REU, $6000, $012345, 8000)
    rts
swap:
    Reu(SWAP, $6000, $020000, 8000)
    rts
compare:
    Reu(COMPARE, $4000, $012345, 8000)
    rts

// 1000 times the same byte: the address in the REU stands still
fill:
    lda #%01000000
    sta $df0a
    Reu(FROM_REU, $6000, zero, 1000)
    lda #0
    sta $df0a
    rts

// A second transfer with the same addresses and length
repeat:
    lda #FROM_REU + AGAIN
    sta $df01
    rts

// To the RAM below $D000: wait for a write to $FF00, so that the I/O can be switched off first
under:
    Reu(%10000001, $d000, $012345, $1000)
    lda #$34
    sta $01
    lda $ff00
    sta $ff00                   // starts here
    lda #$35
    sta $01
    rts
.label zero = $030000

start:
    TestInit()
    lda #$35
    sta $01

    jsr reusize
    cmp #BANKS
    Equal()
    cpx #0
    Equal()

    ldx #0                      // 8 KB of random bytes at $4000, and another 8 KB at $6000
    .for (var page = 0; page < 32; page++) {
!:      jsr test_random
        sta $4000 + page * 256,x
        eor #$ff
        sta $6000 + page * 256,x
        inx
        bne !-
    }

    Timed(copyto)
    Cycles(8048, 8048)
    lda $df00                   // bit 6: done
    and #%01100000
    cmp #%01000000
    Equal()
    lda $df02                   // the addresses are behind the last byte, the length is 1
    cmp #<($4000 + 8000)
    Equal()
    lda $df03
    cmp #>($4000 + 8000)
    Equal()
    lda $df04
    cmp #<($2345 + 8000)
    Equal()
    lda $df05
    cmp #>($2345 + 8000)
    Equal()
    lda $df07
    cmp #1
    Equal()
    lda $df08
    Equal()

    Timed(copyfrom)
    Cycles(8048, 8048)
    jsr same

    Timed(compare)
    Cycles(8048, 8048)
    lda $df00
    and #%00100000              // bit 5: a difference was found
    Equal()
    lda $4000 + 1000
    eor #1
    sta $4000 + 1000
    Timed(compare)
    Cycles(1050, 1050)
    lda $df00
    and #%00100000
    cmp #%00100000
    Equal()
    lda $df02                   // the address is one behind the difference
    cmp #<($4000 + 1001)
    Equal()
    lda $df03
    cmp #>($4000 + 1001)
    Equal()
    lda $4000 + 1000
    eor #1
    sta $4000 + 1000

    Reu(TO_REU, black, zero, 1)
    jsr copyzero                // bank 2 = 0
    Timed(swap)
    Cycles(16048, 16048)
    lda $6000
    Equal()
    lda $6000 + 7999
    Equal()
    Timed(swap)
    Cycles(16048, 16048)
    jsr same

    Timed(fill)
    Cycles(1060, 1060)
    ldx #0
!:  lda $6000,x
    ora $6000 + 250,x
    ora $6000 + 500,x
    ora $6000 + 750,x
    Equal()
    inx
    cpx #250
    bne !-

    Reu(FROM_REU + AGAIN, $6000, $012345, 8000)
    jsr same
    lda #$ff
    sta $6000
    Timed(repeat)
    Cycles(8006, 8006)
    jsr same
    lda $df07
    cmp #<8000
    Equal()

    Timed(under)
    Cycles(4162, 4162)
    lda #$34
    sta $01
    ldx #0
    .for (var page = 0; page < 16; page++) {
!:      lda $d000 + page * 256,x
        cmp $4000 + page * 256,x
        beq ok
        jmp wrong
ok:     inx
        bne !-
    }
    lda #$35
    sta $01

    lda #$1b                    // the picture on: 14000 bytes from line 40 past its last line
    sta $d011
    jsr test_line
    lda #40
    jsr atline
    Timed(long)
    Cycles(15123, 15123)      // 43 more for each of the 25 bad lines
    lda #$0b                    // the picture off, 8 sprites side by side
    sta $d011
    lda #100
    ldx #14
!:  sta $d001,x
    dex
    dex
    bpl !-
    lda #$ff
    sta $d015
    jsr test_line
    lda #40
    jsr atline
    Timed(long)
    Cycles(14446, 14446)      // 398 more for the 21 lines of the sprites
    lda #0
    sta $d015

    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jsr test_frame
    jmp passed
wrong:
    lda #$35
    sta $01
    Fail()

long:
    Reu(TO_REU, $4000, $012345, 14000)
    rts

atline:
    bit $d011
    bmi atline
    cmp $d012
    bne atline
    rts

same: {                         // 8000 bytes at $6000 as at $4000?
    ldx #0
    .for (var page = 0; page < 31; page++) {
!:      lda $4000 + page * 256,x
        cmp $6000 + page * 256,x
        beq ok
        jmp no
ok:     inx
        bne !-
    }
!:  lda $5f00,x
    cmp $7f00,x
    bne no
    inx
    cpx #<8000
    bne !-
    rts
no: Fail()
}
copyzero: {                     // 8000 bytes of 0 to bank 2
    lda #%10000000
    sta $df0a
    Reu(TO_REU, black, $020000, 8000)
    lda #0
    sta $df0a
    rts
}
black: .byte 0
