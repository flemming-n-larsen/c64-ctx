// Explained in drive/irq-loader.md: Load files with your own loader while a raster interrupt runs an effect and music.
BasicUpstart2(start)
//! run: cycles=70000000
//! disk: empty

.const from  = $fd              // for SAVE of the KERNAL: start of the area
.const to    = $fb
.const SIZE  = $1000            // the test loads 4 KB

* = $0810
#import "loader.asm"

.encoding "petscii_upper"
.macro Name(text) {
    .text text
    .fill 16 - text.size(), $a0
}
normal:  Name("ONE")
close:   Name("TWO")
missing: Name("MISSING")
quit:    .fill 16, 0            // ends the program in the drive

// ---- the effect: a moving bar and a tune, in a raster interrupt ----
irq: {
    pha
    txa
    pha
    tya
    pha
    dec $d019
    ldy #7
line:
    lda $d012
!:  cmp $d012
    beq !-
    lda bar,y
    sta $d020
    dey
    bpl line
    lda frames
    and #63
    cmp #32
    bcc !+
    eor #63
!:  adc #100                    // next frame: a little higher or lower
    sta $d012
    lda frames
    and #7
    bne !+
    lda frames
    lsr
    lsr
    lsr
    and #7
    tax
    lda #$10
    sta $d404
    lda notes,x
    sta $d401
    lda #$11
    sta $d404
!:  inc frames
    bne !+
    inc frames+1
!:  pla
    tay
    pla
    tax
    pla
    rti
bar:   .byte 0, 11, 12, 15, 1, 15, 12, 11
notes: .byte 17, 21, 25, 34, 25, 21, 17, 13
}
frames: .word 0

// ---- test ----
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const LOAD   = $ffd5
.const SAVE   = $ffd8
.const AREA   = $4000

start:
    jsr fill
    KernalSave(normal)          // the DOS puts the next sector of a file 10 further on
    ldx #loader.distance - loader.commands
    jsr loader.command                 // now only 6
    jsr loader.UNLSN
    KernalSave(close)
    jsr clear
    StartTimer()
    KernalLoad(normal)
    StopTimer(time_kernal)
    jsr check

    jsr loader.install
    sei
    lda #$35                    // all RAM but the I/O area
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$1b
    sta $d011
    lda #100
    sta $d012
    lda #1
    sta $d01a
    sta $d019
    lda #15
    sta $d418
    lda #$09
    sta $d405
    lda #<19655                 // timer A of CIA 1: one PAL frame. B counts the frames
    sta $dc04
    lda #>19655
    sta $dc05
    lda #255
    sta $dc06
    sta $dc07
    lda #%01010001
    sta $dc0f
    lda #%00010001
    sta $dc0e
    cli
    FastLoad(normal, time_normal)
    bcc !+
    jmp wrong
!:  jsr check
    FastLoad(close, time_close)
    bcc !+
    jmp wrong
!:  jsr check
    FastLoad(missing, time_missing)
    bcc wrong                   // must say "not found"
    lda time_kernal + 1         // in steps of 65536 cycles: the KERNAL needs more than 9.8 seconds,
    cmp #$94
    bcc wrong
    lda time_normal + 1         // and we need less than 2.9
    cmp #$2c
    bcs wrong
    cmp time_close + 1          // sectors close together are slower: each one is just missed
    bcs wrong
    sei
    lda frames                  // every frame had its interrupt?
    clc
    adc $dc06                   // B counts down from 255
    cmp #1
    beq !+
    cmp #0
    beq !+
    cmp #255
    bne wrong
!:  ldx #<quit                  // the program in the drive ends, and the KERNAL can load again
    ldy #>quit
    jsr loader.send
    lda #$37
    sta $01
    lda #0
    sta $d01a
    sta $d418
    lda #$ff
    sta $d019
    jsr $ff84                   // IOINIT: CIAs as after the start
    cli
    jsr clear
    KernalLoad(close)
    jsr check
frame:
    lda #99                     // once per frame
!:  cmp $d012
    bne !-
    lda #100
!:  cmp $d012
    bne !-
passed:                         //! pal: line=100 hits>=100
    jmp frame
wrong:
    inc $d021
    jmp *
time_kernal:  .fill 3, 0        // cycles / 256
time_normal:  .fill 3, 0
time_close:   .fill 3, 0
time_missing: .fill 3, 0

.macro FastLoad(name, time) {
    jsr clear
    StartTimer()
    ldx #<name
    ldy #>name
    jsr loader.load
    php
    StopTimer(time)
    plp
}
.macro SetName(name) {
    lda #3
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #1
    jsr SETLFS
}
.macro KernalSave(name) {
    SetName(name)
    lda #<AREA
    sta from
    lda #>AREA
    sta from+1
    lda #from
    ldx #<AREA + SIZE
    ldy #>AREA + SIZE
    jsr SAVE
}
.macro KernalLoad(name) {
    SetName(name)
    lda #0
    jsr LOAD
}
.macro StartTimer() {           // timer B counts how often A ends
    lda #$ff
    sta $dd04
    sta $dd05
    sta $dd06
    sta $dd07
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
}
.macro StopTimer(time) {
    lda #0
    sta $dd0e
    .for (var i = 0; i < 3; i++) {
        lda $dd05 + i
        eor #$ff
        sta time + i
    }
}
// Fill, clear or check the area: byte = low byte of the address EOR high byte, plus high byte
fill:
    jsr begin
!:  jsr value
    sta (to),y
    jsr next
    bne !-
    rts
clear:
    jsr begin
    tya
!:  sta (to),y
    jsr next
    bne !-
    rts
check:
    jsr begin
!:  jsr value
    cmp (to),y
    bne bad
    jsr next
    bne !-
    rts
bad: pla
    pla
    jmp wrong
begin:
    ldy #0
    sty to
    lda #>AREA
    sta to+1
    rts
value:
    tya
    eor to+1
    clc
    adc to+1
    rts
next:
    iny
    bne !+
    inc to+1
    ldx to+1
    cpx #>AREA + SIZE
!:  rts
