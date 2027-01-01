// Explained in tasks/load-save-file.md: Load and save a file with the KERNAL, check errors, and how long it takes.
BasicUpstart2(start)
//! run: cycles=62000000
//! disk: empty

.const SETLFS = $ffba
.const SETNAM = $ffbd
.const LOAD   = $ffd5
.const SAVE   = $ffd8

.const DATA   = $2000           // 10003 bytes, as long as a Koala picture
.const LENGTH = 10003
.const COPY   = $6000

* = $0810
// Save DATA to DATA + LENGTH - 1 as a program file. Carry set = error, number in A.
savefile: {
    lda #name_end - name
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1                      // file number
    ldx #8                      // drive 8
    ldy #0
    jsr SETLFS
    lda #<DATA
    sta $fb
    lda #>DATA
    sta $fc
    lda #$fb                    // zero-page address that holds the start
    ldx #<DATA + LENGTH         // the first address after the data
    ldy #>DATA + LENGTH
    jmp SAVE
}

// Load it to COPY. Carry set = error, number in A. Else X/Y = the address after the last byte.
loadfile: {
    lda #name_end - name
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #0                      // 0 = to the address in X/Y; 1 = to the address in the file
    jsr SETLFS
    lda #0                      // 0 = load, 1 = verify
    ldx #<COPY
    ldy #>COPY
    jmp LOAD
}
.encoding "petscii_upper"
name: .text "PICTURE"
name_end:

// ---- test ----
start:
    lda #0                      // no "SEARCHING FOR" messages
    sta $9d
    jsr loadfile                // not there yet: error 4, "file not found"
    bcs !+
    jmp test_failed
!:  cmp #4
    Equal()
    ldx #0                      // data to save
    ldy #>DATA
    sty $fc
    stx $fb
    ldy #0
!:  jsr test_random
    sta ($fb),y
    iny
    bne !-
    inc $fc
    lda $fc
    cmp #>DATA + $2800
    bne !-
    jsr savefile
    Less()                      // carry clear: no error
    lda $90                     // status 0
    and #%10111111
    Equal()

    lda #$ff                    // CIA 2: timer B counts what timer A finishes
    sta $dd04
    sta $dd05
    sta $dd06
    sta $dd07
    lda #%01011001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    jsr loadfile
    lda #0
    sta $dd0e
    Less()
    cpx #<COPY + LENGTH
    Equal()
    cpy #>COPY + LENGTH
    Equal()
    lda #0                      // the copy is the same
    sta $fb
    sta $fd
    lda #>DATA
    sta $fc
    lda #>COPY
    sta $fe
    ldy #0
!:  lda ($fb),y
    cmp ($fd),y
    Equal()
    iny
    cpy #<LENGTH
    bne !+
    lda $fc
    cmp #>DATA + LENGTH
    beq done
!:  cpy #0
    bne !--
    inc $fc
    inc $fe
    jmp !--
done:
    lda #$ff                    // time in units of 65536 cycles: 24 to 27 seconds
    sec
    sbc $dd06
    sta $fb
    lda #$ff
    sbc $dd07
    cmp #>361
    Equal()
    lda $fb
    sec
    sbc #<361
    cmp #405 - 361 + 1
    Less()
    TestInit()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
