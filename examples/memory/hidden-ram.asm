// Explained in memory/hidden-ram.md: Write and read the two RAM bytes behind the processor port at $00 and $01.
BasicUpstart2(start)
//! run: cycles=9000000

* = $0810
// Write A into the RAM at $0000 (X = 0) or $0001 (X = 1). The port keeps its value.
writehidden: {
    sta $3fff                   // the VIC reads this byte all the time below the picture
    lda #$ff
!:  cmp $d012                   // line 255
    bne !-
    lda $00,x
    ldy #4                      // wait for the middle of the line
!:  dey
    bne !-
    sta $00,x                   // the port gets its own value, the RAM gets the VIC's byte
    rts
}

// Read the RAM at $0000 (X = 0) or $0001 (X = 1) into A.
// Sprite 0 shows address 0. Sprite 1 is a single dot that looks at one pixel after the other.
readhidden: {
    lda #0
    sta $07f8                   // sprite 0: data at $0000
    lda #dot/64
    sta $07f9
    lda #100
    sta $d000
    sta $d001
    sta $d003
    cpx #0
    beq !+
    lda #108
!:  sta $d002
    lda #%00000011
    sta $d015
    ldx #8
next:
    lda #200                    // below the sprites
!:  cmp $d012
    bne !-
    lda $d01e                   // forget old collisions
!:  lda $d012
    bne !-                      // the next frame
    lda #200
!:  cmp $d012
    bne !-
    lda $d01e                   // do the dot and sprite 0 meet?
    lsr
    rol bits
    inc $d002
    dex
    bne next
    stx $d015
    lda bits
    rts
bits: .byte 0
}

* = $0a00
dot: .byte $80
     .fill 62, 0

// ---- test ----
start:
    sei
    lda #0                      // no double size, standard colors
    sta $d01d
    sta $d017
    sta $d01c
    sta $d010
    ldy #5
!:  sty count
    lda first,y
    ldx #0
    jsr writehidden
    ldy count
    lda second,y
    ldx #1
    jsr writehidden
    ldx #0
    jsr readhidden
    ldy count
    cmp first,y
    Equal()
    ldx #1
    jsr readhidden
    ldy count
    cmp second,y
    Equal()
    lda $00                     // the port is as before
    cmp #$2f
    Equal()
    lda $01
    cmp #$37
    Equal()
    ldy count
    dey
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
count:  .byte 0
first:  .byte $00, $ff, $a5, $12, $81, $7e
second: .byte $ff, $00, $3c, $34, $01, $80

#import "measure.asm"
