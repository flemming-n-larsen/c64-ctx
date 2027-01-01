// Explained in drive/irq-loader.md: Load files with your own loader while a raster interrupt runs an effect and music.
BasicUpstart2(start)
//! run: cycles=70000000
//! disk: empty

.const DRIVE = $0500            // where the program goes in the drive
.const BANK  = 3                // bits 0 and 1 of $DD00: VIC bank 0
.const ON    = BANK | %1000     // ATN pulled down
.const OFF   = BANK
.const to    = $fb              // zero page of the loader: two bytes
.const from  = $fd              // and two more, free again after the name is sent
.const SIZE  = $1000            // the test loads 4 KB
.const SECOND = $ff93
.const CIOUT  = $ffa8
.const UNLSN  = $ffae
.const LISTEN = $ffb1

* = $0810
// ---- the loader: this stays in memory ----
// Load the file with the name at X/Y, 16 characters, filled up with $A0. The file goes to the
// address in its first two bytes. Out: carry set = not found or not readable
load:
    jsr send
    jmp receive

// Send 16 bytes from X/Y, each bit when the drive is ready for it
send: {
    stx from
    sty from+1
    ldy #0
nextchar:
    lda (from),y
    sta bits
    ldx #8
nextbit:
    lda atn: #OFF               // each change of ATN says: a bit is on CLOCK
    eor #ON ^ OFF
    sta atn
    lsr bits
    bcc !+
    ora #%10000                 // 1 = CLOCK pulled down
!:  sta $dd00
!:  bit $dd00                   // the chip in the drive pulls DATA down until its program answers
    bpl !-
    dex
    bne nextbit
    iny
    cpy #16
    bne nextchar
    lda #OFF
    sta $dd00
    jmp pause
bits: .byte 0
}

receive: {
    lda #0
    sta first
nextblock:
    bit $dd00                   // bit 6 = CLOCK: low while the drive reads from the disk
    bvc nextblock
    jsr pause                   // and a moment more: the drive gets the first byte ready
    jsr getbyte                 // how many bytes: 0 = the end, 255 = error
    sta count
    cmp #1
    bcc end
    cmp #255
    beq end
    lda first: #0
    bne data
    inc first
    jsr getbyte                 // the first two bytes of the file are its address
    sta to
    jsr pause                   // the next byte is not ready so soon
    jsr getbyte
    sta to+1
    dec count
    dec count
data:
    ldy #0
!:  jsr getbyte
    sta (to),y
    iny
    cpy count
    bne !-
    tya
    clc
    adc to
    sta to
    bcc !+
    inc to+1
!:  jsr endblock
    jmp nextblock
end:
    jsr endblock
    lda count
    cmp #255                    // sets the carry for an error
    rts
count: .byte 0
}

// Fetch one byte from the drive: see fast-transfer.asm
getbyte:
    ldx #ON
    stx $dd00
    ldx #OFF
    Wait(24)
    lda $dd00
    stx $dd00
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
    eor #BANK ^ %10
    rts

endblock:
    ldx #ON
    stx $dd00
    jsr pause
    ldx #OFF
    stx $dd00
pause:
    ldx #10
!:  dex
    bne !-
    rts
loader_end:

.macro Wait(cycles) {
    .fill cycles / 2, NOP
}

// ---- this part runs in the drive ----
.const BUS  = $1800             // out: bit 1 DATA, 3 CLOCK, 4 ATNA; in: bit 2 CLOCK, 7 ATN; 1 = down
.const BUSY = %01000            // CLOCK pulled down
.const high = $14
.const BUFFER = $0300           // buffer 0 of the DOS
drive_code:
.pseudopc DRIVE {
    sei
    lda #BUSY
    sta BUS
    jsr sendend                 // until the C64 has seen that we are here
idle:
    lda #0
    sta BUS
    cli                         // the DOS can switch the motor off while we wait
!:  bit BUS
    bpl !-
    sei
    ldy #0
    sty ack
nextchar:
    ldx #8
!:  lda BUS                     // wait for a change of ATN
    eor ack
    bpl !-
    lda BUS
    lsr
    lsr
    lsr                         // CLOCK: the bit
    ror char
    lda ack
    eor #%10010000              // ATNA follows ATN: this lets DATA go
    sta ack
    sta BUS
    dex
    bne !-
    lda char
    sta name,y
    iny
    cpy #16
    bne nextchar
    lda #BUSY
    sta BUS
    lda name                    // a name that begins with 0: back to the DOS
    bne search
    sta BUS
    lda $1801                   // forget the changes of ATN
    cli
    rts

search:
    lda #18                     // the directory begins on track 18, sector 1
    ldx #1
nextsector:
    jsr read
    bcs error
    ldx #0                      // 8 entries of 32 bytes
entry:
    lda BUFFER + 2,x
    bpl different               // not a closed file
    stx at
    ldy #0
!:  lda BUFFER + 5,x
    cmp name,y
    bne no
    inx
    iny
    cpy #16
    bne !-
    ldx at
    lda BUFFER + 4,x            // found: its first sector and track
    sta at
    lda BUFFER + 3,x
    ldx at
    jmp block
no: ldx at
different:
    txa
    clc
    adc #32
    tax
    bne entry
    ldx BUFFER + 1
    lda BUFFER
    bne nextsector
error:
    lda #255
    .byte $2c                   // skip the next two bytes
done:
    lda #0
    ldx #0
    stx BUS
    jsr sendbyte
    jsr sendend
    jmp idle

block:
    jsr read
    bcs error
    ldx #255                    // the last byte of a full sector
    lda BUFFER
    bne !+
    ldx BUFFER + 1              // in the last sector this is the number of its last byte
!:  stx last
    lda #0
    sta BUS                     // ready
    dex                         // 254 bytes, or fewer
    txa
    jsr sendbyte
    ldy #2
!:  lda BUFFER,y
    jsr sendbyte
    cpy last
    beq !+
    iny
    bne !-
!:  jsr sendend
    ldx BUFFER + 1
    lda BUFFER
    bne block
    beq done

// Read track A, sector X into the buffer. Out: carry set = error
read:
    sta $06
    stx $07
    ldy #5                      // five tries
!:  lda #$80                    // the interrupt of the DOS reads the sector
    sta $00
    cli
wait:
    lda $00
    bmi wait
    sei
    cmp #2                      // 1 = done
    bcc !+
    dey
    bne !-
    sec
!:  rts

ack:  .byte 0
char: .byte 0
at:   .byte 0
last: .byte 0
name: .fill 16, 0

// Send A: see fast-transfer.asm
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
!:  bit BUS
    bpl !-
    sta BUS
    lda second,x
!:  bit BUS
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
first:  .fill 16, %11010 ^ (i & 2) ^ ((i & 1) << 3)
second: .fill 16, %01010 ^ ((i >> 2) & 2) ^ ((i & 4) << 1)
}
drive_end:

// ---- needed only once, before the first load ----
install: {
    ldx #start_disk - commands
    jsr command                 // the drive reads the ID of the disk
    jsr UNLSN
piece:
    ldx #mw - commands
    jsr command
    ldx #0
!:  lda code: drive_code,x
    jsr CIOUT
    inx
    cpx #32
    bne !-
    jsr UNLSN
    lda code
    clc
    adc #32
    sta code
    bcc !+
    inc code+1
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
    jmp endblock                // tell it that we have seen it
pieces: .byte (drive_end - drive_code + 31) / 32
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
start_disk: .byte 1
    .text "I"
mw: .byte 6
    .text "M-W"
    .byte <DRIVE, >DRIVE, 32
me: .byte 5
    .text "M-E"
    .byte <DRIVE, >DRIVE
distance: .byte 7
    .text "M-W"
    .byte $69, 0, 1, 6          // distance between two sectors of a file when saving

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
    ldx #distance - commands
    jsr command                 // now only 6
    jsr UNLSN
    KernalSave(close)
    jsr clear
    StartTimer()
    KernalLoad(normal)
    StopTimer(time_kernal)
    jsr check

    jsr install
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
    jsr send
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
    jsr load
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
