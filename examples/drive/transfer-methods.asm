// Explained in drive/transfer-methods.md: Two other ways to send a byte from the 1541, tested and timed.
BasicUpstart2(start)
//! run: cycles=20000000
//! disk: empty

.const SECOND = $ff93           // KERNAL calls for the serial bus
.const CIOUT  = $ffa8
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const STATUS = $90
.const from   = $fb
.const DRIVE  = $0500
.const IDLE   = %000011         // $DD00: no line pulled down, and the bank of the VIC-II
.const CLOCK  = %010000
.const DATA   = %100000

* = $0810
// Copy the program at code to the memory of the drive, 32 bytes at a time
upload: {
    lda #<code
    sta from
    lda #>code
    sta from+1
    lda #<DRIVE
    sta mw + 3
    lda #>DRIVE
    sta mw + 4
    lda #(code_end - code + 31) / 32
    sta left
next:
    ldx #<mw
    ldy #>mw
    lda #6
    jsr command                 // "M-W", address, 32
    ldy #0
!:  lda (from),y
    jsr CIOUT                   // X and Y are kept
    iny
    cpy #32
    bne !-
    jsr UNLSN
    lda from
    clc
    adc #32
    sta from
    bcc !+
    inc from+1
!:  lda mw + 3
    clc
    adc #32
    sta mw + 3
    bcc !+
    inc mw + 4
!:  dec left
    bne next
    rts
left: .byte 0
}

// Run the program in the drive. Comes back at once: the drive works alone
execute: {
    ldx #<me
    ldy #>me
    lda #5
    jsr command                 // "M-E", address
    jmp UNLSN
}

// Send A bytes from X/Y to the command channel of drive 8, without the end
command: {
    stx bytes
    sty bytes+1
    sta length
    lda #0
    sta STATUS
    lda #8
    jsr LISTEN
    lda #$6f
    jsr SECOND
    ldx #0
!:  lda bytes: $ffff,x
    jsr CIOUT
    inx
    cpx length: #0
    bne !-
    rts
}

.encoding "ascii"
mw: .text "M-W"
    .word 0
    .byte 32
me: .text "M-E"
    .word DRIVE

.macro Wait(cycles) {
    .fill cycles / 2, NOP
}

// ---- one bit at a time. Each change of CLOCK asks for the next bit, on DATA ----
.align $40
onebit: {
    ldx #4
!:  lda #IDLE | CLOCK
    sta $dd00
    Wait(28)
    lda $dd00
    asl                         // bit 7 = DATA, turned around
    ror byte
    lda #IDLE
    sta $dd00
    Wait(28)
    lda $dd00
    asl
    ror byte
    dex
    bne !-
    lda byte: #0
    eor #$ff
    rts
}

.const FIRST = 10                // 8 and 14 are wrong now and then
// ---- two bits at a time, at a fixed speed. Nothing may take cycles between the signal and the last bits ----
twobits: {
    bit $dd00                   // CLOCK up: the drive has a byte
    bvc twobits
    lda #IDLE | DATA            // the signal
    sta $dd00
    lda #IDLE
    Wait(8)
    sta $dd00
    Wait(FIRST)
    lda $dd00                   // bits 7 and 6
    lsr
    lsr
    Wait(4)
    eor $dd00                   // 12 cycles from one reading to the next
    lsr
    lsr
    Wait(4)
    eor $dd00
    lsr
    lsr
    Wait(4)
    eor $dd00
    eor #%11111100
    rts
}

// ---- this part runs in the drive ----
.const BUS = $1800              // out: bit 1 DATA, bit 3 CLOCK. In: bit 0 DATA, bit 2 CLOCK. 1 = down
// in the zero page of the drive
.const value = $14
.const page = $15
.const place = $16
code:
.pseudopc DRIVE {
    sei
    lda #0
    sta BUS
    sta page
    sta place
nextbyte1:                      // 1024 bytes, bit by bit
    lda place                   // the same bytes as in the test
    eor page
    sta value
    ldx #4
bits:
    lda #%00000100
!:  bit BUS                     // until CLOCK goes down
    beq !-
    lda #0
    lsr value
    rol
    asl
    sta BUS
    lda #%00000100
!:  bit BUS                     // until it goes up
    bne !-
    lda #0
    lsr value
    rol
    asl
    sta BUS
    dex
    bne bits
    inc place
    bne nextbyte1
    inc page
    lda page
    cmp #4
    bne nextbyte1

    lda #%00000100              // the C64 makes one change more: on to the next way
!:  bit BUS
    beq !-
    lda #%00001000              // CLOCK down: not ready
    sta BUS
nextbyte2:                      // 1024 bytes, two bits at a time
    lda place
    eor page
    tax
    and #$0f
    tay
    txa
    lsr
    lsr
    lsr
    lsr
    tax
    lda #0
    sta BUS                     // ready
!:  lda BUS                     // until DATA goes down
    lsr
    bcc !-
    nop
    nop
    nop
    lda first,y                 // a new pair every 12 cycles
    sta BUS
    nop
    nop
    lda second,y
    sta BUS
    nop
    nop
    lda first,x
    sta BUS
    nop
    nop
    lda second,x
    sta BUS
    nop
    nop
    nop
    lda #%00001000
    sta BUS
    inc place
    bne nextbyte2
    inc page
    lda page
    cmp #8
    bne nextbyte2
    lda #0
    sta BUS
    cli
    rts
// CLOCK gets bit 0 or 2 of the number, and DATA bit 1 or 3
first:  .fill 16, (i & 2) | ((i & 1) << 3)
second: .fill 16, ((i >> 2) & 2) | ((i & 4) << 1)
}
code_end:

// ---- test ----
.const LIMIT1 = 420            // cycles for each byte
.const LIMIT2 = 125
start:
    jsr upload
    jsr execute
    sei
    lda #IDLE
    sta $dd00
    lda #$0b                    // no picture, so no bad lines
    sta $d011
    ldx #0                      // time for the drive to start
!:  dey
    bne !-
    dex
    bne !-
    Test(onebit, 0)
    sta cycles1
    lda #IDLE | CLOCK           // done: the drive goes on to the other way
    sta $dd00
    ldx #20
!:  dex
    bne !-
    lda #IDLE
    sta $dd00
    Test(twobits, 4)
    sta cycles2
    lda #$1b
    sta $d011
    lda cycles1                 // as fast as the page says?
    cmp #<LIMIT1
    bcs wrong
    lda cycles2
    cmp #LIMIT2
    bcs wrong
    lda #5
    sta $d020
wait:
    lda #252
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=252 hits>=100
    jmp wait
wrong:
    lda #$1b
    sta $d011
    lda #2
    sta $d020
    jmp *
cycles1: .byte 0                // without 256
cycles2: .byte 0

// Fetch and compare 4 pages. A = cycles for each byte, as an average over the last page
.macro Test(routine, number) {
    lda #number
    sta now
nextpage:
    lda #$ff
    sta $dd04
    sta $dd05
    sta $dd06
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    ldy #0
!:  jsr routine
    sta $4000,y
    iny
    bne !-
    lda #0
    sta $dd0e
    sec
    lda #$ff
    sbc $dd05
    sta high
    ldy #0
!:  tya
    eor now: #0
    cmp $4000,y
    beq good
    jmp wrong
good:
    iny
    bne !-
    inc now
    lda now
    cmp #number + 4
    bne nextpage
    lda high: #0
}
