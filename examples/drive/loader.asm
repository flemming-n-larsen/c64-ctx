// Explained in drive/irq-loader.md: The loader itself, for #import: install once, then load files by name.
// Everything is in the namespace "loader": jsr loader.install, jsr loader.load. The part from the top to
// "loader_end" must stay in memory; "install" and the code for the drive are needed only once.
#importonce
.filenamespace loader

.const DRIVE = $0500            // where the program goes in the drive
.const ON    = %1000            // $DD00: ATN pulled down. Bits 0 and 1 stay 0: $DD02 chooses the VIC bank
.const OFF   = 0
.label to    = $fb              // zero page of the loader: two bytes, loader.to for load_to
.const from  = $fd              // and two more, free again after the name is sent
.const SECOND = $ff93
.const CIOUT  = $ffa8
.label UNLSN  = $ffae
.const LISTEN = $ffb1

// ---- the loader: this stays in memory ----
// Load the file with the name at X/Y, 16 characters, filled up with $A0. The file goes to the
// address in its first two bytes. Out: carry set = not found or not readable
// Or, in place of a name: 1, track, sector and 13 bytes more. Then the directory is not read
load:
    jsr send
    jmp receive
// The same, but all bytes of the file go to the address in "to", also the first two
load_to:
    jsr send
    lda #1
    bne receive.all_bytes
// Only ask for the file. Then fetch it with "next_block", one sector at a time: all its bytes go to "to"
open:
    jsr send
    lda #1
    sta next_block.first
    rts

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
all_bytes:
    sta next_block.first
!:  jsr next_block
    bcc !-
    cmp #255                    // sets the carry for an error
    rts
}
// Fetch the next block: 254 bytes, fewer in the last one. Out: "count" bytes came, and "to" is behind them.
// Carry set: there was none. A = 0 for the end of the file, 255 for an error
next_block: {
    bit $dd00                   // bit 6 = CLOCK: low while the drive reads from the disk
    bvc next_block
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
    clc
    rts
end:
    jsr endblock
    lda count
    sec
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
    Wait(6)
    sta six
    lda $dd00
    and #%11000000              // bits 0 and 1 are different in each VIC bank
    eor six: #0
    eor #%10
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
    cmp #1                      // no name: we get track and sector
    bne by_name
    lda name + 1
    ldx name + 2
    jmp block
by_name:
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
!:  lda #$80                    // read the sector
    jsr job
    bcc !+
    cmp #11                     // the disk has another ID than the last one: somebody changed it
    bne again
    lda #$b0                    // a search takes over the new ID
    jsr job
again:
    dey
    bne !-
    sec
!:  rts
job:                            // the interrupt of the DOS does it
    sta $00
    cli
wait:
    lda $00
    bmi wait
    sei
    cmp #2                      // 1 = done, the others are errors
    rts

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
    lda #%00111100              // VIC bank 0. From now on: $3D = bank 1, $3E = bank 2, $3F = bank 3
    sta $dd02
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
    .byte $69, 0, 1
sectors: .byte 6                // distance between two sectors of a file when saving
