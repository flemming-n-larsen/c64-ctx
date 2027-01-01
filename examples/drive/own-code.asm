// Explained in drive/own-code.md: Send a program to the 1541, run it there while the C64 goes on, and fetch the result.
BasicUpstart2(start)
//! run: cycles=12000000
//! disk: empty

.const SECOND = $ff93           // KERNAL calls for the serial bus
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const CIOUT  = $ffa8
.const UNTLK  = $ffab
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const TALK   = $ffb4
.const STATUS = $90
.const from   = $fb
.const DRIVE  = $0500           // where the program goes in the drive: buffer 2 of the 1541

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

// Fetch 6 bytes from the program in the drive
fetch: {
    ldx #<mr
    ldy #>mr
    lda #6
    jsr command                 // "M-R", address, 6
    jsr UNLSN
    lda #8
    jsr TALK
    lda #$6f
    jsr TKSA
    ldx #0
!:  jsr ACPTR
    sta answer,x
    inx
    cpx #6
    bne !-
    jmp UNTLK
}
answer: .fill 6, 0
.encoding "ascii"
mw: .text "M-W"
    .word 0
    .byte 32
me: .text "M-E"
    .word DRIVE
mr: .text "M-R"
    .word result
    .byte 6

// ---- this part runs in the drive ----
.const VIA1  = $1800            // port B: the serial bus
.const DATA_OUT = %00000010
code:
.pseudopc DRIVE {
    lda VIA1                    // pull DATA down: "busy"
    ora #DATA_OUT
    sta VIA1
    lda #18                     // read track 18, sector 0 into buffer 0, $0300
    sta $06
    lda #0
    sta $07
    lda #$80                    // job "read": the interrupt of the drive does it
    sta $00
    cli
!:  lda $00
    bmi !-                      // 1 = done without error
    sta result + 2
    lda $0300 + $a2             // ID of the disk
    sta result + 3
    lda $0300 + $a3
    sta result + 4
    ldy #0                      // add up the ROM of the drive, $C000 to $FFFF
    ldx #$40
    lda #0
add:
    clc
    adc rom: $c000,y
    bcc !+
    inc result + 1
!:  iny
    bne add
    inc rom + 1
    dex
    bne add
    sta result
    lda $0300                   // the directory begins on track 18
    sta result + 5
    lda VIA1                    // let DATA go: "ready"
    and #255 - DATA_OUT
    sta VIA1
    rts                         // back to the DOS
result: .fill 6, 0
}
code_end:

// ---- test ----
start:
    ldx #<init                  // the drive reads the ID of the disk. Without it every read
    ldy #>init                  // ends with error 11. A LOAD from the disk does it too
    lda #1
    jsr command
    jsr UNLSN
    jsr upload
sent:
    jsr execute
    lda #0
    sta frames
    sta $d020
!:  bit $dd00                   // wait until the drive is busy
    bmi !-
busy:
    lda #100                    // the C64 goes on: count frames
!:  cmp $d012
    bne !-
    inc $d020
!:  cmp $d012
    beq !-
    inc frames
    bit $dd00                   // bit 7 = DATA: 1 when the drive is ready
    bpl busy
ready:
    jsr fetch
    ldx #5
!:  lda answer,x
    cmp want,x
    bne wrong
    dex
    bpl !-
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
frames: .byte 0
init:   .text "I"
want:   .byte $1f, $64, 1, '0', '1', 18
