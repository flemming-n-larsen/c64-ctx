// Explained in irq/nested.md: Long work in an interrupt that other interrupts can break into, with a guard.
// Long work in an interrupt that other interrupts can break into. A color split stays in its place.
BasicUpstart2(start)
//! run: cycles=14000000

.const SPLIT = 100
.const BELOW = 251

* = $0810
start:
    sei
    lda #$35                    // no KERNAL
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<split
    sta $fffe
    lda #>split
    sta $ffff
    lda #SPLIT
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // the lowest level: whatever has time
    inc idle
    bne main
    inc idle+1
    jmp main

split:                          //! pal: line=100 hits>=500
    pha                         // on the stack, never in fixed places
    lda #BLUE
    sta $d021
    inc splits
    lda #<below
    sta $fffe
    lda #>below
    sta $ffff
    lda #BELOW
    sta $d012
    asl $d019
    pla
    rti

below:                          //! pal: line=251 hits>=500
    pha
    txa
    pha
    tya
    pha
    lda #BLACK
    sta $d021
    inc frames
    lda #<split                 // first everything for the next interrupt
    sta $fffe
    lda #>split
    sta $ffff
    lda #SPLIT
    sta $d012
    asl $d019
    lda busy                    // is the work of an earlier frame still going on?
    bne leave
    inc busy
    cli                         // from here the split can come
    jsr work
    sei
    dec busy
leave:
    pla
    tay
    pla
    tax
    pla
    rti

work:                           // about 15000 cycles, and each fourth time about 30000
    inc works
    ldy #12
    lda works
    and #3
    bne !+
    ldy #24
!:  ldx #0
wait:
    dex
    bne wait
    dey
    bne wait
    jsr test
    rts

busy:   .byte 0
frames: .byte 0
splits: .byte 0
works:  .byte 0
idle:   .word 0

// ---- test: after 200 times of work, 250 frames have gone, and each had its split ----
test: {
    lda works
    cmp #200
    bne ok
    lda frames
    cmp #250
    bne bad
    lda splits                  // equal, or one more: the next split has come too
    sec
    sbc frames
    cmp #2
    bcs bad
    tsx                         // and the stack is as it was
    cpx stack
    bne bad
    lda #0
    sta works
    sta frames
    sta splits
    lda #200
!:  cmp $d012
    bne !-
passed:                         //! pal: line=200 hits>=2
    rts
ok: tsx
    stx stack
    rts
bad:
    lda #RED
    sta $d020
    jmp bad
stack: .byte 0
}
