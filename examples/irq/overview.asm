// Explained in irq/overview.md: How IRQ, BRK and NMI reach a handler, with the KERNAL on and off; tested vectors.
// The six ways into a handler: IRQ, BRK and NMI, with the KERNAL switched on and off.
BasicUpstart2(start)

* = $0810
start:
    sei
    lda #$7f                    // all CIA interrupts off, waiting ones cleared
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    ldx #5
!:  lda ramTable,x              // $0314 IRQ, $0316 BRK, $0318 NMI: used by the KERNAL
    sta $0314,x
    lda cpuTable,x              // $FFFA NMI, $FFFC reset, $FFFE IRQ and BRK: used by the CPU
    sta $fffa,x                 // the write goes to the RAM under the ROM
    dex
    bpl !-
    lda #$81                    // timer A of both CIAs may interrupt
    sta $dc0d
    sta $dd0d
    ldx #0
    stx $dc05
    stx $dd05
    ldx #20
    stx $dc04
    stx $dd04

round:
    lda #$37                    // KERNAL on
    sta $01
    jsr events
    lda #$35                    // KERNAL off
    sta $01
    jsr events
    jmp round

events:
    sei
    lda #$19                    // start both timers, once
    sta $dd0e                   // CIA 2: NMI, arrives although I is set
    sta $dc0e                   // CIA 1: IRQ, has to wait
    ldx #20
!:  dex
    bne !-
waited:
    cli                         // now the IRQ is taken
    nop
    nop
    brk
    .byte 0                     // BRK returns to the byte after this one
    rts

ramIrq:                         // the KERNAL has already saved A, X and Y//! run: cycles=12000000
                                //! pal: line=0-311 hits>=1000
    lda $dc0d                   // acknowledge CIA 1
    jmp $ea81
ramBrk:                         //! pal: line=0-311 hits>=1000
    jmp $ea81
ramNmi:                         // the KERNAL has saved nothing//! pal: line=0-311 hits>=1000
    pha
    lda $dd0d                   // acknowledge CIA 2
    pla
    rti

cpuIrq:
    pha
    txa
    pha
    tsx
    lda $0103,x                 // the saved flags: B is set after BRK
    and #$10
    beq directIrq
directBrk:                      //! pal: line=0-311 hits>=1000
    jmp leave
directIrq:                      //! pal: line=0-311 hits>=1000
    lda $dc0d
leave:
    pla
    tax
    pla
    rti
cpuNmi:                         //! pal: line=0-311 hits>=1000
    pha
    lda $dd0d
    pla
    rti

ramTable: .word ramIrq, ramBrk, ramNmi
cpuTable: .word cpuNmi, start, cpuIrq
