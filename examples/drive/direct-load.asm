// Explained in drive/direct-load.md: Files from track 1 on, loaded by track and sector from a table made with the disk.
// This source makes direct-load-1.d64 and direct-load-2.d64. The directory has one file and a line for the eye
//! run: cycles=60000000
//! disk: direct-load-1.d64

#import "disk-places.asm"

.const AREA       = $4000       // here the files go
.const TITLE      = $7000       // and here the sector with the title of the disk
.const INTERLEAVE = 12
.const FILES      = 5           // four on disk 1, one on disk 2
.const p = $f7                  // page zero, 2 bytes

.encoding "petscii_upper"
.segmentdef Main  [start=$0801]
.segmentdef File1 [start=AREA]
.segmentdef File2 [start=AREA]
.segmentdef File3 [start=AREA]
.segmentdef File4 [start=AREA]
.segmentdef File5 [start=AREA]
.disk [filename="direct-load-1.d64", name="ATLAS [1/2]", id="D1", interleave=INTERLEAVE] {
    [name="DEMO", type="prg", segments="Main"],
    [name=@"\$c0\$c0 C64 ATLAS \$c0\$c0", type="del"],
    [name="1", type="prg", hide, segments="File1"],
    [name="2", type="prg", hide, segments="File2"],
    [name="3", type="prg", hide, segments="File3"],
    [name="4", type="prg", hide, segments="File4"]
}
.disk [filename="direct-load-2.d64", name="ATLAS [2/2]", id="D2", interleave=INTERLEAVE] {
    [name=@"\$c0\$c0 C64 ATLAS \$c0\$c0", type="del"],
    [name="5", type="prg", hide, segments="File5"]
}

// ---- the files. In a demo these are parts, pictures and music; they stand before the main program ----
.segment File1
file1:  .fill 500, i ^ 90
file1_end:
.segment File2
file2:  .fill 11000, i ^ 127
file2_end:
.segment File3
file3:  .fill 200, i ^ 164
file3_end:
.segment File4
file4:  .fill 1200, i ^ 201
file4_end:
.segment File5
file5:  .fill 3000, i ^ 238
file5_end:

.segment Main
BasicUpstart2(start)
* = $0810
#import "loader.asm"

// ---- which disk is in the drive? ----
// Out: A = the number behind the [ in the title of the disk. Carry set: no title like that, or not readable
which_disk: {
    lda #<TITLE
    sta loader.to
    lda #>TITLE
    sta loader.to+1
    ldx #<title
    ldy #>title
    jsr loader.load_to          // from sector 0 of track 18, and the directory comes after it
    bcs end
    ldx #0
!:  lda TITLE + $90 - 2,x       // the title begins at byte $90, and the first two bytes are not sent
    inx
    cpx #16
    beq end                     // the carry is set here
    cmp #'['
    bne !-
    lda TITLE + $90 - 2,x
    clc
end:
    rts
title: .byte 1, 18, 0
       .fill 13, 0
}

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
    ldx #39
!:  lda head,x
    sta $0400 + 6*40,x
    dex
    bpl !-
    jsr which_disk
    bcs wrong
    cmp #'1'
    bne wrong
next:
    jsr load_file
    bcs wrong
    inc file
    lda file
    cmp #FILES - 1
    bne next
change:                         //! insert: direct-load-2.d64
    nop
!:  jsr which_disk              // until the other disk is there
    bcs !-
    cmp #'2'
    bne !-
    jsr load_file
    bcs wrong
    lda #5
    sta $d020
!:  lda $d012
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
                                //! picture: images/direct-load.png
    nop
!:  lda $d012
    cmp #100
    beq !-
    bne !--
wrong:
    lda #2
    sta $d020
    jmp wrong

// ---- load the file with the number in "file", show the numbers, and check every byte. Carry set: wrong ----
load_file: {
    lda #0
    sta since
    sta since+1
    lda file
    asl
    asl
    asl
    asl
    adc #<places
    tax
    lda #>places
    adc #0
    tay
    jsr loader.load
    bcc !+
    rts
!:  lda since
    sta frames
    lda since+1
    sta frames+1
    ldx file                    // the line of the screen
    lda line_low,x
    sta print.to
    lda line_high,x
    sta print.to+1
    txa
    clc
    adc #1
    Print(6)
    lda blocks,x
    Print(13)
    txa
    asl
    asl
    asl
    asl
    tay
    lda places + 2,y
    pha
    lda places + 1,y
    Print(21)
    pla
    Print(29)
    lda frames+1
    sta print.number+1
    lda frames
    Print(37)
    lda #<AREA
    sta p
    lda #>AREA
    sta p+1
    ldy #0
compare:
    tya
    eor key,x
    cmp (p),y
    bne bad
    iny
    bne !+
    inc p+1
!:  tya
    cmp end_low,x
    bne compare
    lda p+1
    cmp end_high,x
    bne compare
    clc
    rts
bad:
    sec
    rts
frames: .word 0
}
.macro Print(column) {          // the number in A (and in print.number+1), the last digit in this column. X stays
    ldy #column
    jsr print
}
print: {
    sta number
nextdigit:
    lda #0                      // number / 10, the rest is the digit
    stx old_x
    ldx #16
!:  asl number
    rol number+1
    rol
    cmp #10
    bcc !+
    sbc #10
    inc number
!:  dex
    bne !--
    ldx old_x
    ora #'0'
    sta to: $ffff,y
    dey
    lda number
    ora number+1
    bne nextdigit
    rts
number: .word 0
old_x:  .byte 0
}
irq:
    pha
    lda #1
    sta $d019
    inc since
    bne !+
    inc since+1
!:  pla
    rti
since: .word 0
file:  .byte 0
key:      .byte 90, 127, 164, 201, 238
end_low:  .byte <file1_end, <file2_end, <file3_end, <file4_end, <file5_end
end_high: .byte >file1_end, >file2_end, >file3_end, >file4_end, >file5_end
line_low:  .fill FILES, <($0400 + (8 + i)*40)
line_high: .fill FILES, >($0400 + (8 + i)*40)
.encoding "screencode_upper"
head:  .text "   FILE  BLOCKS  TRACK  SECTOR  FRAMES  "

// ---- where the files are: the last thing in the program, so that its own size is known ----
.const SIZES1 = List().add(Blocks(file1, file1_end), Blocks(file2, file2_end), Blocks(file3, file3_end), Blocks(file4, file4_end))
.const SIZES2 = List().add(Blocks(file5, file5_end))
blocks:
    .fill SIZES1.size(), SIZES1.get(i)
    .fill SIZES2.size(), SIZES2.get(i)
places:
    .const MAIN = Blocks($0801, places + 16*FILES)      // the program comes first on disk 1
    .const DISK1 = Places(List().add(MAIN).addAll(SIZES1), INTERLEAVE)
    .const DISK2 = Places(SIZES2, INTERLEAVE)
    .for (var i = 1; i < DISK1.size(); i++) Place(DISK1.get(i))
    .for (var i = 0; i < DISK2.size(); i++) Place(DISK2.get(i))
.macro Place(place) {           // in place of a name
    .byte 1, >place, <place
    .fill 13, 0
}
