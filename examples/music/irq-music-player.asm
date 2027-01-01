// Explained in music/irq-music-player.md: Play a finished tune from a raster interrupt, and see how much time it takes.
BasicUpstart2(start)
//! run: cycles=12000000

.const LINE = 251               // below the picture

* = $0810
start:
    sei
    lda #%01111111              // no timer interrupt from CIA 1
    sta $dc0d
    lda $dc0d
    lda $d011
    and #%01111111
    sta $d011
    lda #LINE
    sta $d012
    lda #%00000001              // interrupt from the raster line
    sta $d01a
    sta $d019
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #0                      // the first song in the file
    jsr $1000
    cli
main:
    jsr load                    // the game or the demo
    jmp main

irq:                            //! pal: line=251 hits>=300
    inc $d020                   // the border shows how long it takes
    jsr $1003
    dec $d020
    lda #%00000001
    sta $d019                   // this interrupt is handled
    jmp $ea31                   // KERNAL: keyboard, clock, end of the interrupt

// ---- a tune of 100 bytes in the place of a real one: init at $1000, play at $1003 ----
* = $1000
    jmp init
play:
    dec wait
    bne done
    lda #10
    sta wait
    ldx place
    lda #%00100000              // GATE off and on again
    sta $d404
    lda notes,x
    sta $d401
    lda #%00100001
    sta $d404
    inx
    cpx #4
    bne !+
    ldx #0
!:  stx place
done:
    ldx #180
!:  dex                         // a real player takes 5 to 25 lines
    bne !-
    inc calls
    bne !+
    inc calls+1
!:  rts
init:
    asl                         // start of the song in A
    asl
    sta place
    lda #0
    sta calls
    sta calls+1
    sta $d400
    lda #1
    sta wait
    lda #$0a
    sta $d405
    sta $d406
    lda #15
    sta $d418
    rts
wait:  .byte 0
place: .byte 0
notes: .byte 17, 20, 26, 34
calls: .word 0

// ---- test: the tune was called once in every frame ----
.const frames = $02
load: {                         // different work each time
    ldx frames
!:  dex
    bne !-
    lda #100
    cmp $d012
    bne load
!:  cmp $d012
    beq !-
    inc frames
    bne done
    lda calls                   // 256 frames: 255 to 257 calls
    ldy calls+1
    sec
    sbc last
    tax
    tya
    sbc last+1
    tay
    lda calls
    sta last
    lda calls+1
    sta last+1
    lda first
    beq !+
    cpx #0
    bne wrong
    cpy #1
    bne wrong
!:  inc first
    lda first
    cmp #2
    bcc done
passed:                         //! pal: line=101 hits>=1
                                //! picture: images/raster-time.png
done:
    rts
wrong:
    lda #RED
    sta $d020
    jmp *-3
last:  .word 0
first: .byte 0
}
