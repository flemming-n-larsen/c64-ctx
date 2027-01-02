// Explained in drive/memory-map.md: Read any address in the 1541 from the C64, and check the table of the page.
BasicUpstart2(start)
//! run: cycles=40000000
//! disk: empty

.const SECOND = $ff93           // KERNAL calls for the serial bus
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const CIOUT  = $ffa8
.const UNTLK  = $ffab
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const TALK   = $ffb4

.const FREE_FROM = $46          // in page 1
.const FREE_TO = $96            // $97 is changed by the command "S"

// address, bits, value
.const EXPECTED = List().add(
    List().add($0012, $ff, $30), List().add($0013, $ff, $31),   // ID of the disk, "01"
    List().add($0022, $ff, 18),                                 // the head is at the directory
    List().add($0069, $ff, 10), List().add($006a, $ff, 5),      // distance between sectors, tries
    List().add($1800, $60, $00),                                // device 8
    List().add($1802, $ff, $1a), List().add($1803, $ff, $ff),
    List().add($180c, $ff, $01), List().add($180e, $ff, $82),
    List().add($1c02, $ff, $6f), List().add($1c03, $ff, $00),
    List().add($1c07, $ff, $3a), List().add($1c0b, $ff, $41),
    List().add($1c0c, $ff, $ec), List().add($1c0e, $ff, $c0),
    List().add($1c00, $10, $10),                                // not protected
    List().add($1812, $ff, $1a), List().add($1ff2, $ff, $6f),   // the chips repeat every 16 bytes
    List().add($1bf2, $ff, $1a))

// A = the byte at address X (low) and Y (high) in the drive. Changes X and Y.
peek: {
    stx mr+3
    sty mr+4
    jsr open
    ldx #0
!:  lda mr,x
    jsr CIOUT
    inx
    cpx #6
    bne !-
    jsr UNLSN                   // "M-R", address, 1
    lda #8
    jsr TALK
    lda #$6f
    jsr TKSA
    jsr ACPTR
    pha
    jsr UNTLK
    pla
    rts
mr: .byte 'M', '-', 'R', 0, 0, 1
}

// Write A to address X (low) and Y (high) in the drive
poke: {
    sta mw+6
    stx mw+3
    sty mw+4
    jsr open
    ldx #0
!:  lda mw,x
    jsr CIOUT
    inx
    cpx #7
    bne !-
    jmp UNLSN
mw: .byte 'M', '-', 'W', 0, 0, 1, 0
}

open: {
    lda #0
    sta $90
    lda #8
    jsr LISTEN
    lda #$6f
    jmp SECOND
}

// Send the command X/Y, which ends with a 0
command: {
    stx text
    sty text+1
    jsr open
    ldx #0
!:  lda text: $ffff,x
    beq !+
    jsr CIOUT
    inx
    bne !-
!:  jmp UNLSN
}

// The lamp of the drive on (A = 8) or off (A = 0)
lamp: {
    sta wanted
    ldx #<$1c00
    ldy #>$1c00
    jsr peek
    and #%11110111
    ora wanted: #0
    ldx #<$1c00
    ldy #>$1c00
    jmp poke
}

start:
    Command(initialize)         // "I": the DOS reads the disk, and sets everything up
    lda #0
    sta index
check:                          // every line of the table
    ldx index
    ldy addresses_high,x
    lda addresses_low,x
    tax
    jsr peek
    ldx index
    and masks,x
    cmp values,x
    beq !+
    jmp wrong
!:  inc index
    lda index
    cmp #EXPECTED.size()
    bne check

    lda #8                      // the lamp goes on, and off
    jsr lamp
    jsr lampstate
    beq wrong
    lda #0
    jsr lamp
    jsr lampstate
    bne wrong

    lda #FREE_FROM              // fill the free part of page 1
    sta index
!:  lda index
    tax
    ldy #1
    jsr poke
    inc index
    lda index
    cmp #FREE_TO + 1
    bne !-
    Command(initialize)         // the DOS works meanwhile
    Command(scratch)
    Command(validate)
    lda #FREE_FROM              // are all bytes still there?
    sta index
!:  ldx index
    ldy #1
    jsr peek
    cmp index
    bne wrong
    inc index
    lda index
    cmp #FREE_TO + 1
    bne !-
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
    lda #2
    sta $d020
    jmp *
lampstate:
    ldx #<$1c00
    ldy #>$1c00
    jsr peek
    and #%00001000
    rts
.macro Command(text) {
    ldx #<text
    ldy #>text
    jsr command
}
.encoding "petscii_upper"
initialize: .text "I"
            .byte 0
scratch:    .text "S:NOTHING"
            .byte 0
validate:   .text "V"
            .byte 0
index: .byte 0

addresses_low:  .fill EXPECTED.size(), <EXPECTED.get(i).get(0)
addresses_high: .fill EXPECTED.size(), >EXPECTED.get(i).get(0)
masks:          .fill EXPECTED.size(), EXPECTED.get(i).get(1)
values:         .fill EXPECTED.size(), EXPECTED.get(i).get(2)
