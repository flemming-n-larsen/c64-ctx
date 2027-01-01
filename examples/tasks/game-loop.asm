// Explained in tasks/game-loop.md: A game loop with a frame interrupt that keeps its speed when a frame is lost.
BasicUpstart2(start)
//! run: cycles=20000000

.const LINE = 251               // first line below the screen

* = $0810
start:
    sei
    lda #$7f                    // only the raster interrupt
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda $d011
    and #$7f
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    ldx #62                     // a square sprite, in the middle
    lda #$ff
!:  sta $0340,x
    dex
    bpl !-
    lda #$0340 / 64
    sta $07f8
    lda #1
    sta $d015
    sta $d027
    lda #172
    sta x
    lda #140
    sta y
    lda frames
    sta done
    cli

// The game loop
loop:
    lda frames                  // wait for the next frame
!:  cmp frames
    beq !-
draw:                           //! pal: line=252 hits>=100
    lda x                       // first the picture, while the beam is below the screen
    sta $d000
    lda y
    sta $d001
    inc draws
catchup:                        // then one step of the game for every frame that has gone
    jsr step
    inc done
    lda done
    cmp frames
    bne catchup
    jsr test
    jmp loop

// One step: 1/50 second of the game on PAL
step: {
    lda $dc00                   // joystick in port 2; 0 = pressed
    lsr
    bcs !+
    dec y
!:  lsr
    bcs !+
    inc y
!:  lsr
    bcs !+
    dec x
!:  lsr
    bcs !+
    inc x
!:  inc steps
    rts
}

irq:                            // once per frame
    asl $d019
    inc frames
    jmp $ea81                   // the KERNAL's way back

x: .byte 0
y: .byte 0
frames: .byte 0                 // counted by the interrupt
done:   .byte 0                 // frames the game has calculated
steps:  .byte 0
draws:  .byte 0

// ---- test: 100 frames with time enough, then 100 where every fourth picture takes two frames ----
test: {
    lda heavy
    bne late
    lda steps                   // time enough: one step for each picture
    cmp draws
    bne bad
    cmp #100
    bcc ok
    inc heavy
    lda #0
    sta steps
    sta draws
    rts
late:
    lda draws
    and #3
    bne !+
    lda #2                      // lose one frame
    clc
    adc done
wait:
    cmp frames
    bne wait
!:  lda steps
    cmp #100
    bcc ok
    lda draws                   // fewer pictures, but still a step for each frame
    cmp #90
    bcs bad
    lda #0
    sta steps
    sta draws
passed:                         //! pal: line=252-254 hits>=3
    lda #5                      // green border
    sta $d020
ok: rts
bad:
    lda #2
    sta $d020
    jmp bad
heavy: .byte 0
}
