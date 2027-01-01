// Explained in drive/fast-transfer.md: Two bits at a time from the 1541 to the C64, with ATN as the clock; tested at any load.
BasicUpstart2(start)
//! run: cycles=12000000
//! disk: empty

.const DRIVE = $0500            // where the program goes in the drive
.const PAGES = 32               // the test sends 8 KB
.const BANK  = 3                // bits 0 and 1 of $DD00: VIC bank 0
.const ON    = BANK | %1000     // ATN pulled down
.const OFF   = BANK

* = $0810
// Fetch one byte from the drive. Out: A. X is changed, Y is kept
getbyte:
    ldx #ON
    stx $dd00                   // first two bits, please
    ldx #OFF
    Wait(24)
    lda $dd00                   // bits 7 and 6: DATA and CLOCK
    stx $dd00                   // next two
    lsr
    lsr
    ldx #ON
    Wait(8)
    eor $dd00
    stx $dd00
    lsr
    lsr
    ldx #OFF
    Wait(8)
    eor $dd00
    stx $dd00
    lsr
    lsr
    Wait(10)
    eor $dd00
    eor #BANK ^ %10             // take away what bits 0 to 3 of $DD00 have put in
    rts

// After the last byte of a block: one more ATN, and the drive may go on
endblock:
    ldx #ON
    stx $dd00
    jsr pause
    ldx #OFF
    stx $dd00
pause:
    ldx #6                      // the drive has answered after 13 cycles at most
!:  dex
    bne !-
    rts

// Wait until the drive has a block ready
waitblock:
    bit $dd00                   // bit 6 = CLOCK
    bvc waitblock
    jmp pause                   // and a moment more: the drive gets the first byte ready

.macro Wait(cycles) {
    .fill cycles / 2, NOP
}

// ---- this part runs in the drive ----
.const BUS  = $1800             // bits out: 1 DATA, 3 CLOCK, 4 ATNA; bit 7 in: ATN is down
.const BUSY = %01000            // CLOCK pulled down
.const high = $14               // free while only this program runs
drive_code:
.pseudopc DRIVE {
    sei                         // the timing of a byte allows no interrupt here
    lda #BUSY
    sta BUS
    jsr sendend                 // until the C64 has seen that we are here
nextpage:
    ldy #0                      // make a page of test data
!:  tya
    eor page
    sta $0300,y
    iny
    bne !-
    sty BUS                     // 0 = ready
!:  lda $0300,y
    jsr sendbyte
    iny
    bne !-
    jsr sendend
    inc page
    lda page
    cmp #PAGES
    bne nextpage
    lda #0
    sta BUS
    lda $1801                   // forget the changes of ATN
    cli
    rts
page: .byte 0

// Send A. X is changed, Y is kept
sendbyte:
    tax
    lsr
    lsr
    lsr
    lsr
    sta high
    txa
    and #$0f
    tax
    lda first,x
!:  bit BUS                     // wait until ATN goes down
    bpl !-
    sta BUS
    lda second,x
!:  bit BUS                     // and up
    bmi !-
    sta BUS
    ldx high
    lda first,x
!:  bit BUS
    bpl !-
    sta BUS
    lda second,x
!:  bit BUS
    bmi !-
    sta BUS
    rts

sendend:
    lda #BUSY | %10000
!:  bit BUS
    bpl !-
    sta BUS
    lda #BUSY
!:  bit BUS
    bmi !-
    sta BUS
    rts

// Two bits each: bit 0 or 2 of the number to CLOCK, bit 1 or 3 to DATA, turned around: 1 in
// the port pulls the line down, and the C64 reads 0. While ATN is down, ATNA must be 1
first:  .fill 16, %11010 ^ (i & 2) ^ ((i & 1) << 3)
second: .fill 16, %01010 ^ ((i >> 2) & 2) ^ ((i & 4) << 1)
}
drive_end:

// ---- test ----
.const SECOND = $ff93
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const CIOUT  = $ffa8
.const UNTLK  = $ffab
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const TALK   = $ffb4
.const LIMIT  = 150             // at most so many cycles for each byte, with bad lines and interrupts

start:
    lda #0                      // the KERNAL first: 256 bytes from the memory of the drive
    sta $d020
    ldx #mr - commands
    jsr command
    jsr UNLSN
    lda #8
    jsr TALK
    lda #$6f
    jsr TKSA
    StartTimer()
    ldy #0
!:  jsr ACPTR
    iny
    bne !-
    StopTimer(kernal)
    jsr UNTLK

piece:                          // the program to the drive, 32 bytes at a time
    ldx #mw - commands
    jsr command
    ldx #0
!:  lda from: drive_code,x
    jsr CIOUT
    inx
    cpx #32
    bne !-
    jsr UNLSN
    lda from
    clc
    adc #32
    sta from
    bcc !+
    inc from+1
!:  lda mw + 4
    clc
    adc #32
    sta mw + 4
    bcc !+
    inc mw + 5
!:  dec pieces
    bne piece

    ldx #me - commands
    jsr command
    jsr UNLSN
    lda #OFF
    sta $dd00
!:  bit $dd00                   // our program has started when CLOCK goes down
    bvs !-
    jsr endblock                // tell it that we have seen it
pages:
    jsr waitblock
    StartTimer()
    ldy #0
!:  jsr getbyte
    sta $4000,y
    iny
    bne !-
    StopTimer(fast)
    jsr endblock
    ldy #0                      // every byte of the page right?
!:  tya
    eor page_now
    cmp $4000,y
    bne wrong
    iny
    bne !-
    inc $d020
    inc page_now
    lda page_now
    cmp #PAGES
    bne pages
    lda fast
    cmp #LIMIT
    bcs wrong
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
pieces:   .byte (drive_end - drive_code + 31) / 32
page_now: .byte 0
kernal:   .word 0
fast:     .word 0

.macro StartTimer() {           // timer A counts cycles, and B how often A ends
    lda #$ff
    sta $dd04
    sta $dd05
    sta $dd06
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
}
.macro StopTimer(to) {          // cycles / 256: that is the cycles for each byte of a page
    lda #0
    sta $dd0e
    lda #$ff
    sec
    sbc $dd05
    sta to
    lda #$ff
    sbc $dd06
    sta to + 1
}
// Send the command at commands + X to drive 8, without the end
command: {
    lda #0
    sta $90
    lda #8
    jsr LISTEN
    lda #$6f
    jsr SECOND
    ldy commands,x
!:  inx
    lda commands,x
    jsr CIOUT
    dey
    bne !-
    rts
}
.encoding "ascii"
commands:
mr: .byte 6
    .text "M-R"
    .byte 0, $c0, 0             // 256 bytes of the ROM
mw: .byte 6
    .text "M-W"
    .byte <DRIVE, >DRIVE, 32
me: .byte 5
    .text "M-E"
    .byte <DRIVE, >DRIVE
