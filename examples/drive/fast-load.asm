// Explained in drive/fast-load.md: Make the normal LOAD of BASIC and the KERNAL fast, through the vector at $0330.
BasicUpstart2(start)
//! run: cycles=60000000
//! disk: empty

.const PLACE  = $c000           // where the fast LOAD stays
.const PAGES  = 4
.const DRIVE  = $0500           // where the program goes in the drive
.const BANK   = 3               // bits 0 and 1 of $DD00: VIC bank 0
.const ON     = BANK | %1000    // ATN pulled down
.const OFF    = BANK
.const STATUS = $90             // zero page of the KERNAL
.const to     = $ae
.const length = $b7             // of the name
.const secondary = $b9          // secondary address: 0 = load to the address in target
.const device = $ba
.const name   = $bb
.const target = $c3
.const ILOAD  = $0330
.const SEARCHING = $f5af        // ROM: prints "SEARCHING FOR" and the name, if messages are on
.const LOADING   = $f5d2
.const NOTFOUND  = $f704        // ROM: ends LOAD with error 4
.const LISTEN = $ffb1
.const SECOND = $ff93
.const CIOUT  = $ffa8
.const UNLSN  = $ffae
.const TALK   = $ffb4
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const UNTLK  = $ffab

* = $0810
// Copy the fast LOAD to its place and switch it on
setup: {
    ldx #0
!:  .for (var i = 0; i < PAGES; i++) {
        lda image + i * 256,x
        sta PLACE + i * 256,x
    }
    inx
    bne !-
    jmp install
}

image:
.pseudopc PLACE {
// SYS 49152: switch the fast LOAD on. Again after RUN/STOP with RESTORE
install: {
    lda ILOAD+1
    cmp #>fastload
    beq done                    // on already
    sta normal+1
    lda ILOAD
    sta normal
    lda #<fastload
    sta ILOAD
    lda #>fastload
    sta ILOAD+1
done:
    rts
}
normal: .word 0

// LOAD jumps here. A = 0: load, 1: verify
fastload: {
    sta verify
    cmp #0
    bne slow
    lda device
    cmp #8
    bcc slow                    // tape and others
    lda $dd00
    and #3
    cmp #BANK
    bne slow
    ldy length
    beq slow
    cpy #17
    bcs slow
    dey
!:  lda (name),y                // "$" is the directory, and "0:" a drive number
    cmp #'$'
    beq slow
    cmp #':'
    beq slow
    sta drivename,y
    dey
    bpl !-
    ldy length
    lda #$a0                    // fill up to 16
!:  cpy #16
    beq !+
    sta drivename,y
    iny
    bne !-
!:  jsr alone
    bcs slow
    jsr is1541
    beq fast
slow:
    lda verify
    jmp (normal)
verify: .byte 0

fast:
    jsr SEARCHING
    jsr start_drive
    jsr receive
    php
    lda #$97                    // the lines as the KERNAL leaves them
    sta $dd00
    ldy #20                     // the drive goes back to the DOS
!:  jsr pause
    dey
    bne !-
    plp
    bcs error
    lda #$40                    // "end of file", as after the normal LOAD
    sta STATUS
    ldx to
    ldy to+1
    clc
    rts
error:
    cmp #1
    beq !+
    jmp NOTFOUND
!:  lda #29                     // BASIC says LOAD ERROR
    rts
}

// Carry set = another device on the bus
alone: {
    ldx #30
next:
    cpx device
    beq !+
    lda #0
    sta STATUS
    txa
    jsr LISTEN
    jsr UNLSN
    lda STATUS                  // bit 7: nobody there
    bpl found
!:  dex
    cpx #4
    bcs next
    clc
    rts
found:
    sec
    rts
}

// Zero flag set = a 1541. The DOS has its name at $E5C4: 154 and 1 with bit 7
is1541: {
    ldx #mr - commands
    jsr command
    bmi no
    jsr UNLSN
    lda device
    jsr TALK
    lda #$6f
    jsr TKSA
    ldx #0
    stx differs
!:  jsr ACPTR
    eor dos,x
    ora differs
    sta differs
    inx
    cpx #4
    bne !-
    jsr UNTLK
    lda differs
no: rts
differs: .byte 0
dos:    .byte '1', '5', '4', '1' | $80
}

// Bring our program into the drive and start it
start_drive: {
    ldx #init - commands
    jsr command                 // the drive reads the ID of the disk
    jsr UNLSN
    lda #<resident_drive
    sta code
    lda #>resident_drive
    sta code+1
    lda #<DRIVE
    sta mw + 4
    lda #>DRIVE
    sta mw + 5
piece:
    ldx #mw - commands
    jsr command
    ldx #0
!:  lda code: $ffff,x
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
!:  lda code
    cmp #<resident_end
    lda code+1
    sbc #>resident_end
    bcc piece
    ldx #me - commands
    jsr command
    jsr UNLSN
    lda #OFF
    sta $dd00
!:  bit $dd00                   // our program has started when CLOCK goes down
    bvs !-
    jmp endblock                // tell it that we have seen it
}
// Send the command at commands + X, without the end. Negative = no such device
command: {
    lda #0
    sta STATUS
    lda device
    jsr LISTEN
    lda #$6f
    jsr SECOND
    ldy commands,x
!:  inx
    lda commands,x
    jsr CIOUT
    dey
    bne !-
    lda STATUS
    rts
}
.encoding "ascii"
commands:
init: .byte 1
    .text "I"
mw: .byte 6
    .text "M-W"
    .byte <DRIVE, >DRIVE, 32
me: .byte 5
    .text "M-E"
    .byte <DRIVE, >DRIVE
mr: .byte 6
    .text "M-R"
    .byte $c4, $e5, 4

// Out: carry set = error, A = 0 not found, 1 not readable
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
    beq failed
    lda first: #0
    bne data
    inc first
    jsr LOADING
    jsr getbyte                 // the first two bytes of the file are its address
    sta to
    jsr pause
    jsr getbyte
    sta to+1
    lda secondary
    bne !+
    lda target                  // or the one that the caller wants
    sta to
    lda target+1
    sta to+1
!:  dec count
    dec count
    beq empty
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
    bcc empty
    inc to+1
empty:
    jsr endblock
    jmp nextblock
failed:
    jsr pause
    jsr getbyte
    sta count
    jsr endblock
    lda count
    sec
    rts
end:
    jsr endblock
    clc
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

.macro Wait(cycles) {
    .fill cycles / 2, NOP
}

// ---- this part runs in the drive ----
.const BUS  = $1800             // out: bit 1 DATA, 3 CLOCK, 4 ATNA; in: bit 7 ATN; 1 = down
.const BUSY = %01000            // CLOCK pulled down
.const high = $14
.const BUFFER = $0300           // buffer 0 of the DOS
}
drive_code:
.pseudopc DRIVE {
    sei
    lda #BUSY
    sta BUS
    jsr sendend                 // until the C64 has seen that we are here
    lda #18                     // the directory begins on track 18, sector 1
    ldx #1
nextsector:
    jsr read
    bcs unreadable
    ldx #0                      // 8 entries of 32 bytes
entry:
    stx at
    lda BUFFER + 2,x
    and #%10000111
    cmp #$82                    // a closed PRG file
    bne no
    ldy #0
!:  lda wanted,y
    cmp #'*'
    beq found
    cmp #'?'
    beq same
    cmp BUFFER + 5,x
    bne no
same:
    inx
    iny
    cpy #16
    bne !-
found:
    ldy at
    ldx BUFFER + 4,y            // its first sector and track
    lda BUFFER + 3,y
    jmp block
no: lda at
    clc
    adc #32
    tax
    bne entry
    ldx BUFFER + 1
    lda BUFFER
    bne nextsector
    beq error                   // A = 0: not found
unreadable:
    lda #1
error:
    sta at
    jsr ready
    lda #255
    jsr sendbyte
    lda at
    jsr sendbyte
    jmp back
done:
    jsr ready
    jsr sendbyte
back:
    jsr sendend
    lda #0
    sta BUS
    lda $1801                   // forget the changes of ATN
    cli
    rts                         // to the DOS
ready:
    lda #0
    sta BUS
    rts

block:
    jsr read
    bcs unreadable
    ldx #255                    // the last byte of a full sector
    lda BUFFER
    bne !+
    ldx BUFFER + 1              // in the last sector this is the number of its last byte
!:  stx last
    jsr ready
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

at:   .byte 0
last: .byte 0
wanted: .fill 16, 0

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
// Where it is after setup
.label resident_drive = PLACE + drive_code - image
.label resident_end   = PLACE + drive_end - image
.label drivename      = resident_drive + wanted - DRIVE
.errorif resident_end > PLACE + PAGES * 256, "PAGES is too small"

// ---- test ----
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const LOAD   = $ffd5
.const SAVE   = $ffd8
.const AREA   = $4000
.const OTHER  = $6000
.const SIZE   = $1000
.const from   = $fb
.const LIMIT  = $40             // 4.2 seconds, in steps of 65536 cycles
.encoding "petscii_upper"
one:     .text "ONE"
missing: .text "NOT"
star:    .text "O*"
ask:     .text "?NE"
dir:     .text "$"

.macro Load(name, size, way, address) {
    lda #size
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #way
    jsr SETLFS
    lda #0
    ldx #<address
    ldy #>address
    jsr LOAD
}
.macro Good() {
    bcc !+
    jmp wrong
!:  cpx #<(AREA + SIZE)         // X/Y = the end
    bne no
    cpy area
    beq yes
no: jmp wrong
yes:
}
start:
    lda #>AREA + SIZE
    sta area
    jsr fill
    lda #3
    ldx #<one
    ldy #>one
    jsr SETNAM
    lda #1
    ldx #8
    ldy #1
    jsr SETLFS
    lda #<AREA
    sta from
    lda #>AREA
    sta from+1
    lda #from
    ldx #<AREA + SIZE
    ldy #>AREA + SIZE
    jsr SAVE

    jsr clear
    StartTimer()
    Load(one, 3, 1, 0)
    StopTimer(time_kernal)
    Good()
    jsr check

    jsr setup
    jsr install                 // twice does no harm
    jsr clear
    StartTimer()
    Load(one, 3, 1, 0)
    StopTimer(time_fast)
    Good()
    jsr check
    jsr clear
    Load(star, 2, 1, 0)
    Good()
    jsr check
    lda #>OTHER + SIZE          // secondary address 0: to where we want
    sta area
    jsr clear
    Load(ask, 3, 0, OTHER)
    Good()
    jsr check
    Load(missing, 3, 1, 0)
    bcc wrong
    cmp #4
    bne wrong
    Load(dir, 1, 0, OTHER)      // the directory goes the normal way
    bcs wrong
    lda OTHER + 2               // its first line has the number 0 and the name in reverse
    ora OTHER + 3
    bne wrong
    lda OTHER + 4
    cmp #18
    bne wrong
    lda time_kernal + 1         // in steps of 65536 cycles
    cmp #$94
    bcc wrong
    lda time_fast + 1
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
area: .byte 0
time_kernal: .fill 3, 0         // cycles / 256
time_fast:   .fill 3, 0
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

// Fill, clear or check the 4 KB before the page in area
fill:
    jsr begin
!:  jsr value
    sta (from),y
    jsr next
    bne !-
    rts
clear:
    jsr begin
    tya
!:  sta (from),y
    jsr next
    bne !-
    rts
check:
    jsr begin
!:  jsr value
    cmp (from),y
    bne bad
    jsr next
    bne !-
    rts
bad: pla
    pla
    jmp wrong
begin:
    ldy #0
    sty from
    lda area
    sec
    sbc #>SIZE
    sta from+1
    rts
value:
    lda from+1
    and #SIZE / 256 - 1
    sta page
    tya
    eor page
    clc
    adc page
    rts
page: .byte 0
next:
    iny
    bne !+
    inc from+1
    ldx from+1
    cpx area
!:  rts
