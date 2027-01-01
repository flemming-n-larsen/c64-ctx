// Explained in drive/direct-load.md: Find the places of the files in the directory, once, and load by track and sector.
// This source makes the disk read-directory.d64
//! run: cycles=60000000
//! disk: read-directory.d64

.const FILES  = 4
.const BLOCKS = List().add(2, 9, 1, 5)  // blocks of 254 bytes, with the two bytes of the address
.const AREA   = $4000           // here the files go
.const DIRECTORY = $6000        // and here the directory
.const ROUNDS = 4
.const p = $f7                  // page zero, 2 bytes

.segmentdef Main [start=$0801]
.segmentdef File0 [start=AREA]
.segmentdef File1 [start=AREA]
.segmentdef File2 [start=AREA]
.segmentdef File3 [start=AREA]
.segmentdef More  [start=AREA]
.disk [filename="read-directory.d64", name="DIRECT", id="DL", interleave=12] {
    [name="DEMO", type="prg", segments="Main"],
    [name="FILE A", type="prg", segments="File0"],
    [name="FILE B", type="prg", segments="File1"],
    [name="MORE 1", type="prg", segments="More"],     // so that the next two stand in the
    [name="MORE 2", type="prg", segments="More"],     // second sector of the directory
    [name="MORE 3", type="prg", segments="More"],
    [name="MORE 4", type="prg", segments="More"],
    [name="MORE 5", type="prg", segments="More"],
    [name="FILE C", type="prg", segments="File2"],
    [name="FILE D", type="prg", segments="File3"]
}
.macro Data(number) { .fill BLOCKS.get(number)*254 - 2, (i & 255) ^ (number*37 + 90) }
.segment File0
    Data(0)
.segment File1
    Data(1)
.segment File2
    Data(2)
.segment File3
    Data(3)
.segment More
    .byte 0

.segment Main
BasicUpstart2(start)
* = $0810
#import "loader.asm"

// ---- find out where the files are: once for each disk ----
read_directory: {               // the directory itself is loaded as a file that begins on track 18, sector 1
    lda #<DIRECTORY
    sta loader.to
    lda #>DIRECTORY
    sta loader.to+1
    ldx #<directory
    ldy #>directory
    jmp loader.load_to
directory: .byte 1, 18, 1
           .fill 13, 0
}
// The place of the file with the name at X/Y: track in A, sector in X. Carry set: not there
find: {
    stx name
    sty name+1
    lda #<DIRECTORY
    sta p
    lda #>DIRECTORY
    sta p+1
sector:
    lda #8                      // 8 files in each sector
    sta left
file:
    ldy #0
    lda (p),y
    bpl next                    // not a closed file
    ldx #0
    ldy #3
!:  lda name: $ffff,x
    cmp (p),y
    bne next
    iny
    inx
    cpx #16
    bne !-
    ldy #2
    lda (p),y
    tax
    dey
    lda (p),y
    clc
    rts
next:
    lda p
    clc
    adc #32
    sta p
    bcc !+
    inc p+1
!:  dec left
    bne file
    lda p                       // 254 bytes came from each sector
    sec
    sbc #2
    sta p
    bcs !+
    dec p+1
!:  lda p
    cmp loader.to               // the end of what was loaded
    lda p+1
    sbc loader.to+1
    bcc sector
    rts
left: .byte 0
}

// ---- test: load all files by name and by place, and count the frames ----
.encoding "petscii_upper"
.macro Name(text) {
    .text text
    .fill 16 - text.size(), $a0
}
.align $100
names:  Name("FILE A")
        Name("FILE B")
        Name("FILE C")
        Name("FILE D")
missing: Name("FILE E")
places: .fill 16*FILES, 0       // 1, track, sector
.encoding "screencode_upper"
start:
    jsr loader.install
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    cli
    ldx #0
    lda #' '
!:  .for (var i = 0; i < 4; i++) sta $0400 + i*250,x
    inx
    cpx #250
    bne !-
    ldx #159
!:  lda title,x
    sta $0400 + 6*40,x
    lda title + 160,x
    sta $0400 + 10*40,x
    dex
    cpx #255
    bne !-

    Time()
    jsr read_directory
    bcc !+
    jmp wrong
!:  lda since
    sta directory_time
    ldx #0
look:
    stx file
    txa
    asl
    asl
    asl
    asl
    sta at
    adc #<names
    tax
    ldy #>names
    jsr find
    bcc !+
    jmp wrong
!:  ldy at
    sta places + 1,y
    txa
    sta places + 2,y
    lda #1
    sta places,y
    ldx file
    inx
    cpx #FILES
    bne look
    ldx #<missing
    ldy #>missing
    jsr find
    bcs !+
    jmp wrong
!:
round:
    ldx #0
by_name:
    stx file
    lda #0
    jsr measure
    ldx file
    inx
    cpx #FILES
    bne by_name
    ldx #0
by_place:
    stx file
    lda #16*(FILES + 1)
    jsr measure
    ldx file
    inx
    cpx #FILES
    bne by_place
    dec rounds
    bne round

    jsr print
    ldx #FILES - 1              // by place MUST be faster for every file
!:  lda place_low,x
    cmp name_low,x
    lda place_high,x
    sbc name_high,x
    bcs wrong
    dex
    bpl !-
    lda #5
    sta $d020
!:  lda $d012
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
                                //! picture: images/read-directory.png
    nop
!:  lda $d012
    cmp #100
    beq !-
    bne !--
wrong:
    lda #2
    sta $d020
    jmp wrong

.macro Time() {
    lda frame
!:  cmp frame                   // begin with a new frame
    beq !-
    lda #0
    sta since
    sta since+1
}
measure: {                      // A = 0: by name, 80: by place. File number in "file"
    sta how
    jsr clear
    Time()
    lda file
    asl
    asl
    asl
    asl
    adc how: #0
    adc #<names
    tax
    lda #>names
    adc #0
    tay
    jsr loader.load
    bcc !+
    jmp wrong
!:  ldx file
    lda how
    beq !+
    inx
    inx
    inx
    inx
!:  lda since
    clc
    adc name_low,x
    sta name_low,x
    lda since+1
    adc name_high,x
    sta name_high,x
    ldx file                    // is every byte right?
    lda key,x
    sta xor
    lda #<AREA
    sta p
    lda #>AREA
    sta p+1
    ldy #0
compare:
    tya
    eor xor: #0
    cmp (p),y
    beq !+
    jmp wrong
!:  iny
    bne !+
    inc p+1
!:  tya
    cmp end_low,x
    bne compare
    lda p+1
    cmp end_high,x
    bne compare
    rts
}
clear: {
    ldx #0
    lda #$ee
!:  .for (var i = 0; i < 9; i++) sta AREA + i*256,x
    inx
    bne !-
    rts
}
.function Place(i) .return i == 2*FILES ? $0400 + 13*40 + 20 : $0400 + (8 + mod(i, FILES))*40 + (i < FILES ? 20 : 30)
print: {                        // the average of all rounds, and the time for the directory
    ldx #2*FILES
next:
    lda directory_time
    cpx #2*FILES
    beq one
    lda name_low,x
    sta low
    lda name_high,x
    .for (var i = 1; i < ROUNDS; i = i*2) {
        lsr
        ror low
    }
    lda low
one:
    ldy to_low,x
    sty to
    ldy to_high,x
    sty to+1
    ldy #'0' - 1                // hundreds, tens and ones
    sec
!:  iny
    sbc #100
    bcs !-
    adc #100
    sty digits
    ldy #'0' - 1
    sec
!:  iny
    sbc #10
    bcs !-
    adc #10 + '0'
    sty digits + 1
    sta digits + 2
    ldy #2
!:  lda digits,y
    sta to: $ffff,y
    dey
    bpl !-
    dex
    bpl next
    rts
low:    .byte 0
digits: .fill 3, 0
to_low:  .fill 2*FILES + 1, <Place(i)
to_high: .fill 2*FILES + 1, >Place(i)
}
irq:
    pha
    lda #1
    sta $d019
    inc frame
    inc since
    bne !+
    inc since+1
!:  pla
    rti
frame:  .byte 0
since:  .word 0
file:   .byte 0
at:     .byte 0
rounds: .byte ROUNDS
directory_time: .byte 0
name_low:   .fill FILES, 0
place_low:  .fill FILES, 0
name_high:  .fill FILES, 0
place_high: .fill FILES, 0
key:      .fill FILES, i*37 + 90
end_low:  .fill FILES, <(AREA + BLOCKS.get(i)*254 - 2)
end_high: .fill FILES, >(AREA + BLOCKS.get(i)*254 - 2)
title:  .text "   FILE  BLOCKS  BY NAME  BY PLACE      "
        .text "                                        "
        .text "   A        2                           "
        .text "   B        9                           "
        .text "   C        1                           "
        .text "   D        5                           "
        .text "                                        "
        .text "   DIRECTORY                            "
