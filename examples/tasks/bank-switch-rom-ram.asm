// Explained in tasks/bank-switch-rom-ram.md: What each value of `$01` shows, and how to use the RAM under ROM and I/O.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Read the RAM under the BASIC ROM. Interrupts may go on: the KERNAL stays.
readbasicram: {
    lda #$36
    sta $01
    lda $a000,x
    ldy #$37
    sty $01
    rts
}

// Read the RAM under the I/O chips and the KERNAL. No interrupt may come.
readallram: {
    sei
    lda #$34
    sta $01
    lda $d000,x
    ldy $e000,x
    ldx #$37
    stx $01
    cli
    rts
}

// Read the character ROM: line X of character "@" and on
readchar: {
    sei
    lda #$33
    sta $01
    lda $d000,x
    ldy #$37
    sty $01
    cli
    rts
}

// Leave the KERNAL off for good. Interrupts then use the addresses in $fffa-$ffff in RAM.
nokernal: {
    sei
    lda #$7f                    // no timer interrupts
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$35                    // RAM at $a000 and $e000, I/O at $d000
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #100                    // raster interrupt in line 100
    sta $d012
    lda $d011
    and #$7f
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    rts
}
irq:                            //! pal: line=100 hits>=100
    pha                         // the KERNAL does not save A, X and Y here
    txa
    pha
    tya
    pha
    asl $d019
    inc frames
    pla
    tay
    pla
    tax
    pla
nmi:
    rti
frames: .byte 0

// ---- test ----
start:
    sei
    ldx #0                      // writing always reaches the RAM, except under I/O
!:  lda #$5a
    sta $a000,x
    lda #$a5
    sta $e000,x
    inx
    bne !-
    lda #$34
    sta $01
    lda #$33
!:  sta $d000,x
    inx
    bne !-

    ldy #7                      // all eight values: what is seen at $a000, $d000 and $e000?
values:
    ldx #$37
    stx $01
    ldx #$77                    // sprite 0 X position: shows that I/O is there
    stx $d000
    tya
    ora #$30
    sta $01
    lda $a000
    ldx $d000
    stx seen
    ldx $e000
    stx seen+1
    ldx #$37
    stx $01
    cmp a000,y
    Equal()
    lda seen
    cmp d000,y
    Equal()
    lda seen+1
    cmp e000,y
    Equal()
    dey
    bpl values
    cli

    ldx #0
    jsr readbasicram
    cmp #$5a
    Equal()
    ldx #5
    jsr readallram
    cmp #$33
    Equal()
    cpy #$a5
    Equal()
    ldx #0
    jsr readchar
    cmp #$3c
    Equal()
    jsr nokernal
!:  lda frames                  // two interrupts have come
    cmp #2
    bne !-
    lda $e001
    cmp #$a5
    Equal()
passed:                         //! pal: line=0-311 hits>=1000
    jsr load                    // work of uneven length
    jmp passed
load:
    inc $02
    lda $02
    lsr
    bcc !+
    nop
    lsr
    bcc !+
    inc $03,x
!:  rts
seen: .byte 0, 0
//          0    1    2    3    4    5    6    7
a000: .byte $5a, $5a, $5a, $94, $5a, $5a, $5a, $94      // $5a RAM, $94 BASIC
d000: .byte $33, $3c, $3c, $3c, $33, $77, $77, $77      // $33 RAM, $3c character ROM, $77 I/O
e000: .byte $a5, $a5, $85, $85, $a5, $a5, $85, $85      // $a5 RAM, $85 KERNAL

#import "measure.asm"
