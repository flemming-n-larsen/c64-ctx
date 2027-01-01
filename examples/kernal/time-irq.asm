// Explained in kernal/time-irq.md: The KERNAL clock, a tested wait, the STOP key, and what the KERNAL interrupt costs.
BasicUpstart2(start)
//! run: cycles=13000000

.const VECTOR = $ff8d
.const RESTOR = $ff8a
.const SETTIM = $ffdb
.const RDTIM  = $ffde
.const STOP   = $ffe1
.const UDTIM  = $ffea

* = $0810
// Wait A sixtieths of a second (1 to 127). Interrupts must be on.
wait: {
    clc
    adc $a2                     // the low byte of the clock
    sta end
!:  lda $a2
    cmp end: #0
    bne !-
    rts
}

// Switch the STOP key off
nostop: {
    sei
    lda #<always
    sta $0328
    lda #>always
    sta $0329
    cli
    rts
always:
    lda #1                      // zero flag clear: not pressed
    rts
}

// ---- test ----
start:
    sei
    lda #$10                    // set the clock: Y high, X middle, A low
    ldx #$20
    ldy #$05
    jsr SETTIM
    jsr UDTIM                   // one step
    jsr RDTIM
    cmp #$11
    Equal()
    cpx #$20
    Equal()
    cpy #$05
    Equal()
    lda #$01                    // after 24 hours it starts again at 0
    ldx #$1a
    ldy #$4f
    jsr SETTIM                  // $4f1a01 = 24 * 60 * 60 * 60 + 1
    jsr UDTIM
    jsr RDTIM
    sta now
    txa
    ora now
    sty now
    ora now
    Equal()

    lda #$7f                    // the STOP key is down
    sta $91
    jsr STOP
    Equal()
    jsr nostop
    sei
    lda #$7f
    sta $91
    jsr STOP
    bne !+
    Fail()
!:  lda $0328
    cmp #<nostop.always
    Equal()
    jsr RESTOR                  // all 16 vectors as after power on
    lda $0328
    cmp #$ed
    Equal()
    sec                         // copy the vectors to X/Y
    ldx #<table
    ldy #>table
    jsr VECTOR
    ldx #31
!:  lda table,x
    cmp $0314,x
    Equal()
    dex
    bpl !-

    cli
!:  bit $d012                   // how many steps in 256 frames?
    bmi !-
!:  bit $d012
    bpl !-
    lda #0
    tax
    tay
    jsr SETTIM
    cli
    ldx #0
frame:                          // lines 128-255 come once per frame; the interrupt is shorter
    bit $d012
    bmi frame
!:  bit $d012
    bpl !-
    dex
    bne frame
    sei
    jsr RDTIM
    stx steps+1
    sta steps
    lda $02a6                   // 1 = PAL, 0 = NTSC
    asl
    tay
    lda steps
    sec
    sbc expect,y
    sta now
    lda steps+1
    sbc expect+1,y
    Equal()
    lda now                     // one step more or less
    cmp #2
    Less()

    cli
    lda #30
    jsr wait
    TestInit()
    lda #0
    tax
    tay
    jsr SETTIM
    lda #1                      // no flashing cursor, no key
    sta $cc
    ldx #0                      // the interrupt of the KERNAL itself, without a key
!:  Timed(interrupt)
    dex
    bne !-
    Cycles(239, 246)
    lda #$ff                    // and with a key: one line of the matrix is held low
    sta $dc03
    lda #$fd
    sta $dc01
    ldx #0
!:  Timed(interrupt)
    dex
    bne !-
    Cycles(1759, 1776)
    lda #0
    sta $dc03
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
                                //! ntsc: line=100 hits>=100
    jmp *-3

interrupt:
    lda #>back                  // 27 cycles to do what an interrupt does in 7
    pha
    lda #<back
    pha
    php
    pla
    and #%11101111              // not BRK
    pha
    jmp ($fffe)
back:
    rts
now:    .byte 0
steps:  .word 0
expect: .word 256, 306          // NTSC, PAL
table:  .fill 32, 0

#import "measure.asm"
