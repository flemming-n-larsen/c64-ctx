// Explained in music/tune-integration.md: Keep a tune behind the BASIC or KERNAL ROM, or behind the I/O chips.
BasicUpstart2(start)
//! run: cycles=9000000 sid=6581,8580

.const ROM_TUNE = $e000         // behind the KERNAL
.const IO_TUNE = $d000          // behind the I/O chips
.const regs = $0340             // 25 bytes for a tune that cannot reach the SID

* = $0810
// Jump to X/Y with another memory map. A goes in unchanged: the number of the song.
.macro Call(map) {
    stx address
    sty address+1
    ldy $01
    sty old
    ldy #map
    sty $01
    jsr address: $ffff
    ldy old: #0
    sty $01
}
rom_call:                       // tune behind the ROM: the SID is still there
    Call($35)
    rts
io_call: {                      // tune behind the I/O chips: it writes to "regs"
    Call($34)
    ldx #24
!:  lda regs,x
    sta $d400,x
    dex
    bpl !-
    rts
}
// Copy 256 bytes from Y * 256 to X * 256, also behind the ROM and the I/O chips
copy: {
    sty from+1
    stx to+1
    sei
    lda $01
    pha
    lda #$34
    sta $01
    ldx #0
!:  lda from: $ff00,x
    sta to: $ff00,x
    inx
    bne !-
    pla
    sta $01
    cli
    rts
}

rom_irq:
    ldx #<ROM_TUNE+3
    ldy #>ROM_TUNE+3
    jsr rom_call
    jmp $ea31                   // the KERNAL is back here
io_irq:
    ldx #<IO_TUNE+3
    ldy #>IO_TUNE+3
    jsr io_call
    jmp $ea31

start:
    ldy #>rom_data
    ldx #>ROM_TUNE
    jsr copy
    ldy #>io_data
    ldx #>IO_TUNE
    jsr copy

    sei
    lda #0
    ldx #<ROM_TUNE
    ldy #>ROM_TUNE
    jsr rom_call
    lda #<rom_irq
    sta $0314
    lda #>rom_irq
    sta $0315
    cli
    jsr listen

    sei
    lda #0
    ldx #<IO_TUNE
    ldy #>IO_TUNE
    jsr io_call
    lda #<io_irq
    sta $0314
    lda #>io_irq
    sta $0315
    cli
    jsr listen
    lda #GREEN
    sta $d020
    sei
!:  lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=100 hits>=100
    jmp !---

// ---- test: voice 3 must be silent first, and come up to full level when the tune plays ----
listen: {
    lda #0
    sta $d412
    sta $d413
    sta $d414
    ldx #0
    ldy #0
!:  lda $d41c
    beq silent
    inx
    bne !-
    iny
    bne !-
wrong:
    lda #RED
    sta $d020
    jmp *-3
silent:
    lda $a2
    clc
    adc #20                     // after 20 interrupts
!:  cmp $a2
    bne !-
    lda $d41c
    cmp #255
    bne wrong
    lda #'.'                    // the KERNAL works as before
    jmp $ffd2
}

// ---- two small tunes: play counts to 5 and then starts a note on voice 3 ----
.macro Tune(sid) {
    jmp init
    dec wait                    // play
    bne !+
    lda #$f0
    sta sid+20
    lda #34
    sta sid+15
    lda #%00100001
    sta sid+18
!:  rts
init:
    ldx #24
    lda #0
!:  sta sid,x
    dex
    bpl !-
    lda #15
    sta sid+24
    lda #5
    sta wait
    rts
wait: .byte 0
}
.align $100
rom_data: .pseudopc ROM_TUNE { Tune($d400) }
.align $100
io_data:  .pseudopc IO_TUNE { Tune(regs) }
