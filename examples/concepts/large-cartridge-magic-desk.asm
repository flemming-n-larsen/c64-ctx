// Explained in concepts/large-cartridges.md: A Magic Desk cartridge of 64 KB, with pictures that go across its banks.
//! run: cycles=12000000
//! cartridge: magic-desk.crt
#import "large-cartridge-shared.asm"

.segmentdef Cartridge [outBin="magic-desk.crt"]
.segment Cartridge

.macro @Bank(number) {          // the next 8 KB, as the file wants them
    * = $40 + number * $2010 "bank"
    Chip(0, number, $8000)
}

* = 0 "header"
CrtHeader(19, 0, 1, "PICTURES")

Bank(0)
.pseudopc $8000 {
    .word start                 // the KERNAL jumps here right after reset
    .word nmi
    .byte $c3, $c2, $cd, $38, $30       // "CBM80"
start:
    sei
    ldx #$ff
    txs
    jsr $fda3                   // CIAs, $01
    sei
    ldx #0
!:  lda image,x                 // the program leaves the bank before it switches
    sta $0800,x
    lda image + $100,x
    sta $0900,x
    inx
    bne !-
    jmp main
nmi:
    rti
}
.label image = $8100
* = $40 + $110
.pseudopc $0800 {
main:
    Program($9f, 5, $de00, $80)
wait:
    lda #252
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=252 hits>=100
    nop
    //! image: pal=55d82e4689b93ef5
    jmp wait
}
Bank(1)
Part(0)
Bank(2)
Part(1)
Bank(3)
Part(2)
Bank(4)
Part(3)
Bank(5)
.pseudopc $8000 { Sum() }
Bank(6)
Bank(7)
* = $40 + 8 * $2010 - 1
    .byte $ff
