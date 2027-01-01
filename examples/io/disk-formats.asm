// Explained in io/disk-formats.md: How a 1541 disk is laid out: tracks, free sectors, directory, files; read any sector.
BasicUpstart2(start)
//! run: cycles=14000000
//! disk: empty

.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPEN   = $ffc0
.const CLOSE  = $ffc3
.const CHKIN  = $ffc6
.const CHKOUT = $ffc9
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const CHROUT = $ffd2
.const SAVE   = $ffd8

* = $0810
// Once before: open the command channel, and a buffer in the drive
opendrive: {
    lda #0
    jsr SETNAM
    lda #15
    ldx #8
    ldy #15
    jsr SETLFS
    jsr OPEN
    lda #1                      // the name "#" means: a buffer, not a file
    ldx #<hash
    ldy #>hash
    jsr SETNAM
    lda #2
    ldx #8
    ldy #2
    jsr SETLFS
    jmp OPEN
}

// Read the sector at track X, sector A into sector (256 bytes)
readsector: {
    stx track
    jsr figures
    sta command + 11
    stx command + 10
    lda track: #0
    jsr figures
    sta command + 8
    stx command + 7
    ldx #15
    jsr CHKOUT
    ldx #0
!:  lda command,x
    jsr CHROUT
    inx
    cpx #command_end - command
    bne !-
    jsr CLRCHN                  // the drive reads the sector into its buffer
    ldx #2
    jsr CHKIN
    ldx #0
!:  jsr CHRIN                   // X is kept
    sta sector,x
    inx
    bne !-
    jmp CLRCHN
// A = number from 0 to 99. Out: X and A = two figures in PETSCII
figures:
    ldx #'0'
!:  cmp #10
    bcc !+
    sbc #10
    inx
    bne !-
!:  ora #'0'
    rts
}
.encoding "petscii_upper"
hash:    .text "#"
command: .text "U1 2 0 00 00"   // channel 2, drive 0, track, sector
command_end:

// ---- test ----
start:
    lda #0
    sta $9d
    sta $fb
    lda #$c0
    sta $fc
    lda #2                      // a program of 300 bytes, 302 with its address
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #0
    jsr SETLFS
    lda #$fb
    ldx #<$c000 + 300
    ldy #>$c000 + 300
    jsr SAVE

    jsr opendrive
    ldx #18                     // track 18, sector 0: which sectors are free
    lda #0
    jsr readsector
    lda sector                  // the directory begins at 18, 1
    cmp #18
    Equal()
    lda sector + 1
    cmp #1
    Equal()
    lda sector + 2              // "A": format of the 1541
    cmp #'A'
    Equal()
    lda sector + $90            // name of the disk
    cmp #'T'
    Equal()
    lda sector + $a2            // and its ID
    cmp #'0'
    Equal()
    lda sector + $a3
    cmp #'1'
    Equal()
    lda #4                      // free sectors of every track, and the sum
    sta $fb
    ldy #1
tracks:
    ldx $fb
    lda sector,x
    sta free
    ldx #0
!:  tya
    cmp zone,x
    bcc !+
    inx
    bne !-
!:  lda sectors,x
    sec
    sbc free
    cpy #18                     // 18 has the directory, and 17 has the file
    beq used2
    cpy #17
    beq used2
    cmp #0
    Equal()
    jmp more
used2:
    cmp #2
    Equal()
more:
    clc
    lda $fb
    adc #4
    sta $fb
    iny
    cpy #36
    bne tracks

    ldx #18                     // the first directory entry
    lda #1
    jsr readsector
    lda sector                  // no other directory sector: 0 and $ff
    Equal()
    lda sector + 1
    cmp #$ff
    Equal()
    lda sector + 2              // closed program file
    cmp #$82
    Equal()
    lda sector + 5
    cmp #'H'
    Equal()
    lda sector + 7              // the name is filled up with $a0
    cmp #$a0
    Equal()
    lda sector + $1e            // two sectors long
    cmp #2
    Equal()
    lda sector + $1f
    Equal()

    lda sector + 4              // follow the file
    ldx sector + 3
    cpx #17
    Equal()
    jsr readsector
    lda sector + 2              // first the address in the memory
    Equal()
    lda sector + 3
    cmp #$c0
    Equal()
    ldx sector
    cpx #17                     // the next sector is on the same track, 10 further on
    Equal()
    lda sector + 1
    cmp #10
    Equal()
    jsr readsector
    lda sector                  // the last one: 0 and the place of the last byte
    Equal()
    lda sector + 1
    cmp #1 + 302 - 254
    Equal()
    lda #2
    jsr CLOSE
    lda #15
    jsr CLOSE
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
name:    .text "HI"
free:    .byte 0
zone:    .byte 18, 25, 31, 36           // the first track of the next zone
sectors: .byte 21, 19, 18, 17

#import "measure.asm"
.align $100
sector:  .fill 256, 0
