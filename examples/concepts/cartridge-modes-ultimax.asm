// Explained in concepts/cartridge-modes.md: Make a cartridge of 8 or 16 KB: start code, and what the CPU sees in each mode.
//! cartridge: ultimax
//! run: cycles=5000000

* = $8000
    .byte $4c                   // the cartridge at $8000
* = $e000
start:
    sei
    ldx #$ff
    txs
    ldy #0
    lda #$2f                    // there is no KERNAL: everything is done here
    sta $00
    lda #$30                    // all RAM? No: this mode does not look at $01
    sta $01
    lda $8000                   // the cartridge is still there
    cmp #$4c
    bne bad
    lda #$77
    sta $d000                   // and so are the chips
    lda $d000
    cmp #$77
    bne bad
    lda #$5a                    // RAM from $0000 to $0fff
    sta $0fff
    lda $0fff
    cmp #$5a
    bne bad
    ldx #0                      // no RAM from $1000 on: no value stays there
hole:
    txa
    sta $1000
    cmp $1000
    bne !+
    iny                         // now and then it is the same by chance
!:  inx
    bne hole
    cpy #20
    bcs bad
    lda #$5a                    // the same at $a000 and $c000
    sta $a000
    cmp $a000
    beq bad
    sta $c000
    cmp $c000
    beq bad
good:
    lda $d011                   // wait for a new frame
    bpl good
!:  lda $d011
    bmi !-
passed:                         //! pal: line=0 hits>=100
    jmp good
bad:
    lda #2
    sta $d020
    jmp bad
nmi:
    rti
* = $fffa                       // the vectors of the CPU are in the cartridge too
    .word nmi, start, nmi
