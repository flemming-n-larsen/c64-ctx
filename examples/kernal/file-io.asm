// Explained in kernal/file-io.md: Write and read a file byte by byte, and ask the drive whether it went well.
BasicUpstart2(start)
//! run: cycles=13000000
//! disk: empty

.const READST = $ffb7
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPEN   = $ffc0
.const CLOSE  = $ffc3
.const CHKIN  = $ffc6
.const CHKOUT = $ffc9
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const CHROUT = $ffd2

* = $0810
// Write 250 bytes from data to a new sequential file. Carry set = error, number in A.
writefile: {
    lda #writename_end - writename
    ldx #<writename
    ldy #>writename
    jsr SETNAM
    lda #2                      // file number, drive, channel 2 to 14
    ldx #8
    ldy #2
    jsr SETLFS
    jsr OPEN
    bcs error
    ldx #2                      // from now on CHROUT goes to the file
    jsr CHKOUT
    bcs error
    ldx #0
!:  lda data,x
    jsr CHROUT                  // X is kept
    inx
    cpx #250
    bne !-
    jsr READST                  // not 0: something went wrong
    cmp #1                      // carry set when it is not 0
error:
    php
    pha
    jsr CLRCHN                  // CHROUT goes to the screen again
    lda #2
    jsr CLOSE                   // without this the file is not finished
    pla
    plp
    rts
}

// Read the file into copy until it ends. Out: Y = number of bytes. Carry set = error.
readfile: {
    lda #readname_end - readname
    ldx #<readname
    ldy #>readname
    jsr SETNAM
    lda #2
    ldx #8
    ldy #2
    jsr SETLFS
    jsr OPEN
    bcs error
    ldx #2
    jsr CHKIN
    bcs error
    ldy #0
!:  jsr CHRIN                   // X and Y are kept
    sta copy,y
    iny
    jsr READST                  // 0: more to come, $40: that was the last byte
    beq !-
    eor #$40                    // 0 when nothing else is wrong
    cmp #1                      // carry set when it is not 0
error:
    php
    pha
    jsr CLRCHN
    lda #2
    sty length
    jsr CLOSE
    ldy length: #0
    pla
    plp
    rts
}

// Ask the drive how it went. Out: text in answer, A = first figure ("0" or "1" = no error)
drivestatus: {
    lda #0                      // no name
    jsr SETNAM
    lda #15
    ldx #8
    ldy #15                     // channel 15
    jsr SETLFS
    jsr OPEN
    ldx #15
    jsr CHKIN
    ldx #0
!:  jsr CHRIN
    sta answer,x
    inx
    jsr READST
    beq !-
    jsr CLRCHN
    lda #15
    jsr CLOSE
    lda answer
    rts
}

.encoding "petscii_upper"
writename: .text "SCORES,S,W"   // S = sequential file, W = write
writename_end:
readname:  .text "SCORES,S,R"   // R = read
readname_end:
answer: .fill 40, 0
data:   .fill 250, (i * 7 + 3) & 255
copy:   .fill 256, 0

// ---- test ----
start:
    jsr drivestatus             // "73,CBM DOS V2.6 1541,00,00"
    cmp #'7'
    Equal()

    jsr readfile                // the file is not there. OPEN does not tell!
    jsr drivestatus
    cmp #'6'                    // "62,FILE NOT FOUND,00,00"
    Equal()
    lda answer+1
    cmp #'2'
    Equal()

    jsr writefile
    Less()
    jsr drivestatus
    cmp #'0'
    Equal()
    jsr readfile
    Less()
    cpy #250
    Equal()
    ldx #249
!:  lda data,x
    cmp copy,x
    Equal()
    dex
    cpx #$ff
    bne !-

    jsr writefile               // it is there now: no new file
    jsr drivestatus
    cmp #'6'                    // "63,FILE EXISTS,00,00"
    Equal()
    lda answer+1
    cmp #'3'
    Equal()

    lda #3                      // drive 9 is not there: error 5 from OPEN
    ldx #9
    ldy #2
    jsr SETLFS
    lda #1
    ldx #<readname
    ldy #>readname
    jsr SETNAM
    jsr OPEN
    bcs !+
    Fail()
!:  cmp #5
    Equal()
    lda #3
    jsr CLOSE
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
