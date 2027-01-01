// Explained in cpu/6502/addressing-modes.md: All addressing modes with cycles, page crossing, and the places where an address wraps around.
BasicUpstart2(start)
//! run: cycles=7000000

.const ptr = $fb

* = $0810
// ---- test ----
start:
    TestInit()
    ldx #0                      // table: table[i] = i, and the next page i EOR $ff
!:  txa
    sta table,x
    eor #$ff
    sta table + $100,x
    inx
    bne !-

    ldx #$20                    // absolute,X reads: 4 cycles, 5 when the page changes
    Timed(read1)
    cmp #$30
    Equal()
    Cycles(4, 4)
    ldx #$20
    Timed(read2)
    cmp #$10 ^ $ff
    Equal()
    Cycles(5, 5)
    ldx #$20
    Timed(write1)               // writes: always 5
    Cycles(5, 5)
    ldx #$20
    Timed(write2)
    Cycles(5, 5)
    ldx #$20
    Timed(incr1)                // read and write: always 7
    Cycles(7, 7)

    lda #$f0                    // (ptr),Y: 5 cycles, 6 when the page changes
    sta ptr
    lda #>table
    sta ptr+1
    ldy #$05
    Timed(indirect)
    cmp #$f5
    Equal()
    Cycles(5, 5)
    ldy #$20
    Timed(indirect)
    cmp #$10 ^ $ff
    Equal()
    Cycles(6, 6)
    Timed(indirectw)            // writes: always 6
    Cycles(6, 6)

    lda #$77                    // zero page,X stays in zero page: $fb + $20 is $1b
    sta $1b
    lda #$88
    sta $011b
    ldx #$20
    lda $fb,x
    cmp #$77
    Equal()
    lda $00fb,x                 // Kick Assembler uses the short form here too
    cmp #$77
    Equal()
    lda.abs $00fb,x             // the long form goes on into the stack page
    cmp #$88
    Equal()

    lda #$34                    // (zp,X) finds the pointer at $fb + $20 = $1b
    sta $1b
    lda #>table
    sta $1c
    lda ($fb,x)
    cmp #$34
    Equal()

    lda #$56                    // a pointer at $ff has its high byte at $00, in the port!
    sta $ff
    ldy #0
    lda ($ff),y                 // address $2f56: $00 holds $2f
    cmp $2f56
    Equal()

    jmp (vector)                // JMP ($xxff) takes the high byte from $xx00
wrong:
    Fail()
right:
    jmp (good)
ok:

    lda #0                      // INC writes twice: first the old value, then the new one.
    sta $d01a
    lda #$ff
    sta $d019                   // no interrupts waiting
!:  lda $d011                   // wait until the raster interrupt bit comes
    lda $d019
    and #1
    beq !-
    inc $d019                   // the old value clears the bit
    lda $d019
    and #1
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

* = $0c00                       // fixed place: page changes are as in the tables
read1:     lda table + $10,x
           rts
read2:     lda table + $f0,x
           rts
write1:    sta junk + $10,x
           rts
write2:    sta junk + $f0,x
           rts
incr1:     inc junk + $10,x
           rts
indirect:  lda (ptr),y
           rts
indirectw: sta (ptr),y
           rts
good:      .word ok

* = $0d00
        .byte >right            // this is the high byte
* = $0dff
vector: .byte <right            // low byte at $0dff
        .byte >wrong            // $0e00: not used

.align $100
table:  .fill 512, 0
junk:   .fill 512, 0

#import "measure.asm"
