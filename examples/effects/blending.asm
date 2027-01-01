// Explained in effects/blending.md: Fade text in pixel by pixel through the character set, with tested code.
// Fade: the 64 pixels of every character appear one after another in a scattered order.
BasicUpstart2(start)
//! run: cycles=8000000

.const FONT  = $3000            // copy of the first 64 ROM characters
.const SHOWN = $3800            // the set on the screen
.const step  = $c000

* = $0810
start:
    sei
    lda #$33                    // character ROM visible
    sta $01
    ldx #0
!:  lda $d000,x
    sta FONT,x
    lda $d100,x
    sta FONT+$100,x
    inx
    bne !-
    lda #$37
    sta $01
    lda #$1e                    // screen $0400, characters $3800
    sta $d018
    ldx #0                      // text on the screen
!:  txa
    and #63
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    jsr clear
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:
    asl $d019
finished:                       //! pal: line=251 hits>=100
                                //! picture: images/fade-1.png cycles=7319656
                                //! picture: images/fade-2.png cycles=7791400
                                //! picture: images/fade-3.png cycles=8675920
    lda step
    cmp #64
    bcc more
    inc wait                    // complete: wait 128 frames, then start again
    bpl done
    lda #0
    sta wait
    jsr clear
    jmp done
more:
    lda pixel                   // next pixel = 5 * pixel + 17, modulo 64
    asl
    asl
    clc
    adc pixel
    clc
    adc #17
    and #63
    sta pixel
    and #7                      // column in the character
    tay
    lda bit,y
    sta mask
    lda pixel
    lsr
    lsr
    lsr
    tax                         // line in the character
!:  lda FONT,x                  // copy this pixel in all 64 characters
    and mask
    ora SHOWN,x
    sta SHOWN,x
    lda FONT+$100,x
    and mask
    ora SHOWN+$100,x
    sta SHOWN+$100,x
    txa
    clc
    adc #8
    tax
    bcc !-
    inc step
done:
    jmp $ea81

clear:
    lda #0
    tax
!:  sta SHOWN,x
    sta SHOWN+$100,x
    inx
    bne !-
    sta step
    rts

wait:   .byte 0
pixel:  .byte 0
mask:   .byte 0
bit:    .fill 8, $80 >> i
