// Explained in drive/gcr.md: Read whole tracks in the 1541, and decode each sector while it passes the head.
BasicUpstart2(start)
//! run: cycles=60000000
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
.const DRIVE  = $0400           // buffers 1 to 4 of the 1541: two for the program, two for the tables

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
    .word main
mr: .text "M-R"
    .word result
    .byte 6

// ---- this part runs in the drive ----
.const TRACKS = List().add(1, 19, 25, 31, 35)       // one or two with each speed of the disk
.const SECTORS = List().add(21, 19, 18, 17, 17)
.const HEAD = $1c01             // the byte from the head. V is set when a new one is ready
.const SYNC = $1c00             // bit 7 is 0 while a sync mark passes
.const LOOP = $80               // in the zero page, where the loop can change itself fast

.const sector = $10             // all of the zero page is ours while we read
.const left = $11
.const turns = $12
.const seen = $15
.const sum = $13
.const seed = $14
.const raw = $16
.const ready = $20

code:
.pseudopc DRIVE {
main:
    lda #%00000010              // DATA down: "busy"
    sta $1800
nexttrack:
    ldx index
    lda sectors,x
    sta at
write:                          // fill every sector of the track, each with other bytes
    dec at
    lda at
    sta $07
    sta last
    ldx #0
!:  jsr another
    sta $0300,x
    inx
    bne !-
    ldx index
    lda tracks,x
    sta $06
    lda #$90                    // the DOS writes it
    sta $00
    cli
!:  lda $00
    bmi !-
    sei
    lda at
    bne write

    tsx                         // from here on we are alone: no interrupts, and no stack
    stx stack
    ldx #$45
!:  lda $0100,x
    sta $0200 - $20,x
    dex
    cpx #$1f
    bne !-
    ldx #0
!:  lda $00,x
    sta $0300,x
    inx
    bne !-
    txa
!:  sta $00,x
    inx
    bpl !-
    ldx #LOOP_SIZE
!:  lda image - 1,x
    sta LOOP - 1,x
    dex
    bne !-
    lda #$ee                    // each byte from the head sets V
    sta $1c0c
    ldx index
    lda sectors,x
    sta left
    cpx #2
    bcc header
    dec.zp again + 1               // tracks 25 to 35: one NOP more in the loop

header:
    bit SYNC
    bmi header
    lda HEAD
    clv
    bvc *
    lda HEAD
    clv
    cmp #$52                    // the first byte of a header
    bne header
    ldx #0
!:  bvc *
    lda HEAD
    clv
    sta raw,x
    inx
    cpx #4
    bne !-
    lda raw + 1                 // the number of the sector is in bytes 3 and 4
    and #%00001111
    sta sum
    lda raw + 2
    and #%10000000
    ora sum
    tax
    lda raw + 2
    and #%01111100
    tay
    lda odd,x
    ora even,y
    sta sector
    tax
    cmp seen                    // a smaller number than the last one: a new turn of the disk
    bcs !+
    inc turns
!:  sta seen
    lda ready,x
    bne header                  // we have this one
data:
    bit SYNC
    bmi data
    lda HEAD
    clv
    bvc *
    lda HEAD
    clv
    cmp #$55                    // the first byte of data
    bne header
    bvc *
    lda HEAD
    clv
    ldx #%00111110
    sax.zp q3 + 1
    lsr                         // one bit waits in the carry
    ldx #0
    txs                         // the first byte goes to $0100, the next to $01FF, and then down
    bvc *
    jmp LOOP + 1

decoded:                        // the loop ends here: one byte is left, the sum
    nop
    nop
    lda HEAD
    and #%11110000
    adc #0
    tay
    ldx.zp q3 + 1
    lda odd,x
    ora even,y
    sta sum
    lda sector
    sta seed
    ldy #0
!:  lda seed                    // is each byte as it was written?
    asl
    asl
    clc
    adc seed
    clc
    adc #17
    sta seed
    cmp $0100,y
    bne bad
    eor sum
    sta sum
    dey
    bne !-
    tya                         // and do all bytes together agree with the sum?
    cmp sum
    bne bad
    ldx sector
    inc ready,x
    dec left
    beq trackdone
    jmp header
bad:
    inc errors
    jmp header

trackdone:
    lda turns
    ldx index
    sta turns_of,x
    ldx #0                      // everything back for the DOS
!:  lda $0300,x
    sta $00,x
    inx
    bne !-
    ldx #$45
!:  lda $0200 - $20,x
    sta $0100,x
    dex
    cpx #$1f
    bne !-
    ldx stack
    txs
    lda #$ec
    sta $1c0c
    inc index
    lda index
    cmp #TRACKS.size()
    beq !+
    jmp nexttrack
!:  lda #0
    sta $1800
    rts

another:                        // test data: the next byte
    asl
    asl
    clc
    adc last: #0
    clc
    adc #17
    sta last
    rts

index:     .byte 0
at:        .byte 0
stack:     .byte 0
tracks:    .fill TRACKS.size(), TRACKS.get(i)
sectors:   .fill SECTORS.size(), SECTORS.get(i)
result:
errors:    .byte 0
turns_of: .fill TRACKS.size(), 0
}
loop_source:
.pseudopc LOOP {
// Five bytes from the head are four bytes of data. B1 to B5 are the bytes, q1 to q8 the groups of five bits
top:
    nop                         // only on tracks 25 to 35: B3 comes later there
    lax HEAD                    // B3, in A and X
    and #%11110000
    adc #0                      // the bit in the carry, and V is clear again
    tay
q3: lda odd
    ora even,y                  // q4
    bvc *                       // B4 is ready
    pha
    lda #%00001111
    sax.zp q5 + 1               // A AND X, and both stay as they are
    lax HEAD                    // B4
    and #%10000000
    tay
    lda #%00000011
    sax.zp q7 + 1
    lda #%01111100
    sbx #0                      // X = A AND X
q5: lda odd,y
    ora even,x                  // q6
    pha
    lax HEAD                    // B5
    clv
    and #%00011111
    tay
    bvc *                       // B1 of the next five is ready
    lda #%11100000
    sbx #0
q7: lda odd,x
    ora even,y                  // q8
    pha
    lda HEAD                    // B1
    ldx #%11111000
    sax.zp q1 + 1
    and #%00000111
    tay
    ldx #%11000000
    lda HEAD                    // B2
    sax.zp q2 + 1
    ldx #%00111110
    sax.zp q3 + 1
    lsr
q1: lda odd
q2: ora even,y
    pha
    tsx                         // 0 after 256 bytes
again:
    bne top + 1
    jmp decoded
}
loop_source_end:
.label LOOP_SIZE = loop_source_end - loop_source
.label image = DRIVE + loop_source - code
.errorif loop_source_end - code > $200, "too long"
* = code + $200 "tables"
// For each group of five bits and each place where it can stand in a byte: the four bits of data
.const GCR = List().add(%01010, %01011, %10010, %10011, %01110, %01111, %10110, %10111,
                        %01001, %11001, %11010, %11011, %01101, %11101, %11110, %10101)
.const oddlist = List()
.const evenlist = List()
.for (var i = 0; i < 256; i++) {
    .eval oddlist.add(0)
    .eval evenlist.add(0)
}
.for (var n = 0; n < 16; n++) {
    .var q = GCR.get(n)
    .eval oddlist.set(q << 3, n << 4)
    .eval oddlist.set(q << 1, n << 4)
    .eval oddlist.set(((q & 1) << 7) | (q >> 1), n << 4)
    .eval oddlist.set(((q & 7) << 5) | (q >> 3), n << 4)
    .eval evenlist.set(((q & 3) << 6) | (q >> 2), n)
    .eval evenlist.set(((q & 15) << 4) | (q >> 4), n)
    .eval evenlist.set(q << 2, n)
    .eval evenlist.set(q, n)
}
.fill 256, oddlist.get(i)
.fill 256, evenlist.get(i)
code_end:
.label odd = DRIVE + $200
.label even = DRIVE + $300

// ---- test ----
start:
    ldx #<init                  // the drive reads the ID of the disk
    ldy #>init
    lda #1
    jsr command
    jsr UNLSN
    jsr upload
    jsr execute
    lda #0
    sta $d020
!:  bit $dd00                   // wait until the drive is busy
    bmi !-
!:  bit $dd00                   // and until it is done
    bpl !-
    jsr fetch
    lda answer                  // no byte was wrong
    bne wrong
    ldx #TRACKS.size()          // and each track took about two turns of the disk
!:  lda answer,x
    beq wrong
    cmp #4
    bcs wrong
    dex
    bne !-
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
    lda #2
    sta $d020
    jmp *
init:   .text "I"
