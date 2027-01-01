// Explained in effects/rng.md: The X ABC random number generator: 38 cycles, 28 bytes, 8 or 16 bits, tested code.
// Fill the screen with the first 1000 numbers from the generator.
BasicUpstart2(start)
//! run: cycles=8000000

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0                      // light blue text everywhere
    lda #14
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    lda #<$0400
    sta $fb
    lda #>$0400
    sta $fc
    ldy #0
fill:
    jsr rand8
    sta ($fb),y
    iny
    bne !+
    inc $fc
!:  lda $fc
    cmp #$07
    bne fill
    cpy #$e8
    bne fill
wait:
    lda #100
!:  cmp $d012
    bne !-
finished:                       //! pal: line=100 hits>=100
                                //! image: pal=309ee52d9e9b0395
                                //! picture: images/rng.png
    lda $d012
!:  cmp $d012
    beq !-
    jmp wait

// A = random byte. b1 = high byte if 16 bits are needed. X and Y are kept.
rand8:
    inc x1
    clc
    lda x1: #$00
    eor c1: #$c2
    eor a1: #$11
    sta a1
    adc b1: #$37
    sta b1
    lsr
    eor a1
    adc c1
    sta c1
    rts
