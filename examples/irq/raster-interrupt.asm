// Explained in irq/raster-interrupt.md: Install raster interrupts with and without the KERNAL; two tested programs and the usual mistakes.
// Raster interrupts with BASIC and KERNAL switched off: the program owns the machine.
BasicUpstart2(start)

.const TOP    = 100
.const BOTTOM = 200

* = $0810
start:
    sei
    lda #$35                    // RAM instead of BASIC and KERNAL, I/O stays
    sta $01
    lda #$7f                    // all CIA interrupts off
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #<nmi                   // the RESTORE key still makes an NMI
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #TOP
    sta $d012
    lda #$1b                    // text screen, line bit 8 = 0
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:
    inc $c000,x                 // the main program
    jmp main

top:                            //! pal: line=100 hits>=1000
    pha                         // the CPU saves only the flags and the address
    txa
    pha
    tya
    pha
    lda #2
    sta $d020
    sta $d021
    lda #<bottom
    ldx #>bottom
    ldy #BOTTOM
    jmp next

bottom:                         //! pal: line=200 hits>=1000
    pha
    txa
    pha
    tya
    pha
    lda #6
    sta $d020
    sta $d021
    lda #<top
    ldx #>top
    ldy #TOP
next:
    sta $fffe
    stx $ffff
    sty $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
nmi:
    rti
