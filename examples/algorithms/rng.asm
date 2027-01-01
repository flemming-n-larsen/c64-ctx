// Explained in algorithms/rng.md: Random numbers from shift registers: 5 to 30 cycles, their periods, and a fair range.
BasicUpstart2(start)
//! run: cycles=58000000

.const seed = $fb               // 16 bits, must not be 0
.const long = $f7               // 32 bits, must not be 0

* = $0810
// A = the next of 255 values; A must not be 0
lfsr8: {
    asl
    bcc !+
    eor #$1d
!:  rts
}
lfsr8_end:

// One step of 65535. A new random bit is in C.
lfsr16: {
    lsr seed+1
    ror seed
    bcc !+
    lda seed+1
    eor #$b4
    sta seed+1
!:  rts
}
lfsr16_end:

// One step of 4294967295. A new random bit is in C.
lfsr32: {
    lsr long+3
    ror long+2
    ror long+1
    ror long
    bcc !+
    lda long+3
    eor #$a3
    sta long+3
!:  rts
}
lfsr32_end:

// A = a random byte. The 16 bits in seed go through 65535 values.
xorshift: {
    lda seed+1
    lsr
    lda seed
    ror
    eor seed+1
    sta seed+1
    ror
    eor seed
    sta seed
    eor seed+1
    sta seed+1
    rts
}
xorshift_end:

// A = 0 to 5, all equally often
.const RANGE = 6
.const MASK = 7                 // the nearest 1, 3, 7, 15 ... that is not below RANGE-1
range: {
    jsr xorshift
    and #MASK
    cmp #RANGE
    bcs range
    rts
}
range_end:

// ---- test ----
.const n = $02
.const last = $04
.const low = $2000              // how often each byte came
.const high = $2100
.errorif lfsr8_end - lfsr8 != 6, "size"
.errorif lfsr16_end - lfsr16 != 13, "size"
.errorif lfsr32_end - lfsr32 != 17, "size"
.errorif xorshift_end - xorshift != 20, "size"
.errorif range_end - range != 10, "size"

start:
    TestInit()
    ldx #0                      // lfsr8 is back at 1 after 255 steps, and not before
    lda #1
!:  Timed(lfsr8)
    inx
    cmp #1
    bne !-
    cpx #255
    Equal()
    Cycles(5, 6)

    jsr begin
!:  Timed(lfsr16)
    jsr counted
    bne !-
    jsr period
    Cycles(13, 20)

    ldx #1                      // lfsr32: 65536 steps from 1
    stx long
    dex
    stx long+1
    stx long+2
    stx long+3
    ldy #0
!:  Timed(lfsr32)
    inx
    bne !-
    iny
    bne !-
    .for (var b = 0; b < 4; b++) {
        lda long + b
        cmp #mod(floor($d603a18a / pow(256, b)), 256)
        Equal()
    }
    Cycles(23, 30)

    jsr begin
!:  Timed(xorshift)
    tax
    jsr mark
    jsr counted
    bne !-
    jsr period
    Cycles(30, 30)
    lda #255                    // 0 came 255 times, all others 256 times
    cmp low
    Equal()
    lda high
    Equal()
    ldx #1
!:  lda low,x
    Equal()
    lda high,x
    cmp #1
    Equal()
    inx
    bne !-

    jsr begin                   // 65535 bytes, a quarter is thrown away
    lda #<49151
    sta last
    lda #>49151
    sta last+1
!:  Timed(range)
    cmp #RANGE
    Less()
    tax
    jsr mark
    lda last
    bne !+
    dec last+1
!:  dec last
    lda last
    ora last+1
    bne !--
    lda high                    // 0: 8191 times, 1 to 5: 8192 times
    cmp #>8191
    Equal()
    lda low
    cmp #<8191
    Equal()
    ldx #1
!:  lda high,x
    cmp #>8192
    Equal()
    lda low,x
    Equal()
    inx
    cpx #RANGE
    bne !-
    Cycles(48, 489)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

begin: {
    lda #0
    sta n
    sta n+1
    tax
!:  sta low,x
    sta high,x
    inx
    bne !-
    stx seed+1
    inx
    stx seed
    rts
}
counted:                        // Z = 1 when seed is 1 again
    inc n
    bne !+
    inc n+1
!:  lda seed
    eor #1
    ora seed+1
    rts
period:
    lda n
    and n+1
    cmp #$ff                    // 65535 steps
    Equal()
    rts
mark:
    inc low,x
    bne !+
    inc high,x
!:  rts

#import "measure.asm"
