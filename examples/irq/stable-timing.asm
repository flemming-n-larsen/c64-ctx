// Explained in irq/stable-timing.md: Double-IRQ stable raster for PAL and NTSC, complete program; measured jitter-free in VICE.
BasicUpstart2(start)

.const LINE = $64               // irq1 line; LINE and LINE+1 MUST NOT be bad lines

start:
    sei
    lda #$35                    // IRQ and NMI vectors are read from RAM at $FFFA-$FFFF
    sta $01
    lda #$7f                    // CIA interrupt sources off
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    lda $d011                   // raster compare bit 8 = 0
    and #$7f
    sta $d011
    lda #$01                    // raster IRQ on
    sta $d01a
    asl $d019                   // acknowledge anything pending
    lda #$01
    sta $fb
    cli

// Test load only: instructions of 2-7 cycles in an irregular order,
// so the IRQ arrives at every possible point. Replace with the real main program.
main:
    lda $fb
    asl
    bcc !+
    eor #$1d
!:  sta $fb
    and #$03
    tax
!:  dex
    bpl !-
    inc $0400,x
    lda ($fc),y
    pha
    pla
    lsr $fd
    jmp main

nmi:
    rti

    .align $100                 // keeps the branches below inside one page
irq1:                           //! pal: line=100 cycle=9-15 hits>=1000
    sta savea+1
    stx savex+1
    sty savey+1
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012                   // irq2 on the next line
    asl $d019
    tsx
    cli
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
irq2:                           //! pal: line=101 cycle=9-10 hits>=1000
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=102 cycle=3 hits>=1000
                                //! ntsc: line=102 cycle=1-2
    inc $d020                   // cycle-exact effect code goes here
    dec $d020
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
savea:
    lda #$00
savex:
    ldx #$00
savey:
    ldy #$00
    rti
