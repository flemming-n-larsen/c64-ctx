// Explained in concepts/large-cartridges.md: An EasyFlash cartridge with the same pictures, in banks of 16 KB.
//! run: cycles=12000000
//! cartridge: easyflash.crt
#import "large-cartridge-shared.asm"

.segmentdef Cartridge [outBin="easyflash.crt"]
.segment Cartridge

.macro @Low(bank) {             // the next 8 KB for $8000
    * = $40 + bank * $4020 "low"
    Chip(2, bank, $8000)
}
.macro @High(bank) {            // the next 8 KB for $A000, or for $E000 right after reset
    * = $40 + bank * $4020 + $2010 "high"
    Chip(2, bank, $a000)
}

* = 0 "header"
CrtHeader(32, 1, 0, "PICTURES")

Low(0)
.pseudopc $8000 {
start:
    ldx #0
!:  lda image,x                 // the program leaves the bank before it switches
    sta $0800,x
    lda image + $100,x
    sta $0900,x
    inx
    bne !-
    jmp main
}
.label image = $8100
* = $40 + $110
.pseudopc $0800 {
main:
    Program($bf, 3, $de02, $04)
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

High(0)
* = $40 + $4020 - $100          // the last page is at $ff00 after reset: no KERNAL, and RAM only up to $0fff
.pseudopc $ff00 {
reset:
    sei
    cld
    ldx #$ff
    txs
    lda #$37
    sta $01
    lda #$2f
    sta $00
    ldx #7                      // this page goes away with the mode, so the switch is made from RAM
!:  lda switch,x
    sta $0200,x
    dex
    bpl !-
    jmp $0200
switch:
    lda #$87                    // 16 KB from $8000, and the lamp on
    sta $de02
    jmp start
nmi:
    rti
    .fill $fffa - *, $ff
    .word nmi, reset, nmi
}
Low(1)
Part(0)
High(1)
Part(1)
Low(2)
Part(2)
High(2)
Part(3)
Low(3)
.pseudopc $8000 { Sum() }
High(3)
* = $40 + 4 * $4020 - 1
    .byte $ff
