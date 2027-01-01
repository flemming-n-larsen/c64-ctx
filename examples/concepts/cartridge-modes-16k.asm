// Explained in concepts/cartridge-modes.md: Make a cartridge of 8 or 16 KB: start code, and what the CPU sees in each mode.
//! cartridge: 16
//! run: cycles=5000000

* = $8000
    .word start                 // the KERNAL jumps here right after reset
    .word nmi                   // and here when RESTORE is pressed
    .byte $c3, $c2, $cd, $38, $30       // "CBM80": the sign of a cartridge

* = $8100 "the cartridge at $8000"
    .byte $4c

* = $8110
start:
    sei
    ldx #$ff
    txs
    jsr $fda3                   // CIAs, interrupt timer, $01
    jsr $fd50                   // clear the memory of BASIC and the KERNAL
    jsr $fd15                   // vectors
    jsr $ff5b                   // VIC-II, screen
    cli                         // from here the KERNAL works as usual
    ldx #0
!:  lda text,x
    beq !+
    jsr $ffd2
    inx
    bne !-
!:

// ---- test ----
    sei
    ldx #0                      // the test runs in RAM, since $01 takes the cartridge away
!:  lda image,x
    sta $0900,x
    lda image + $100,x
    sta $0a00,x
    lda image + $200,x
    sta $0b00,x
    inx
    bne !-
    jmp test
nmi:
    rti
.encoding "petscii_upper"
text:   .text "READY FROM THE CARTRIDGE"
        .byte 0

image:
.pseudopc $0900 {
test:
    lda $0400                   // the text is on the screen: "r" is code 18
    cmp #18
    Equal()
    lda #$11                    // writes go to the RAM, also below a cartridge
    sta $8100
    lda #$22
    sta $a100
    lda #$33
    sta $e100
    lda #$34
    sta $01
    lda #$44
    sta $d100
    lda #$37
    sta $01
    lda #$77                    // X position of sprite 0: shows the I/O chips
    sta $d000
    ldx #7                      // all values of $01
values:
    txa
    ora #$30
    sta $01
    lda $8100
    ldy $a100
    sta seen
    sty seen+1
    lda $e100
    ldy $d100
    sta seen+2
    sty seen+3
    lda #$37
    sta $01
    lda seen
    cmp at8000,x
    Equal()
    lda seen+1
    cmp ata000,x
    Equal()
    lda seen+2
    cmp ate000,x
    Equal()
    lda seen+3
    cmp atd000,x
    Equal()
    dex
    bpl values
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
seen:   .fill 4, 0
// $11 $22 $33 $44: RAM   $4c: cartridge at $8000   $48: cartridge at $a000
// $49: BASIC   $37: KERNAL   $77: I/O   $00: character ROM
//               0    1    2    3    4    5    6    7
at8000: .byte $11, $11, $11, $4c, $11, $11, $11, $4c
ata000: .byte $22, $22, $48, $48, $22, $22, $48, $48
ate000: .byte $33, $33, $37, $37, $33, $33, $37, $37
atd000: .byte $44, $44, $00, $00, $44, $77, $77, $77

#import "measure.asm"
}
* = $a100 "the cartridge at $a000"
    .byte $48
