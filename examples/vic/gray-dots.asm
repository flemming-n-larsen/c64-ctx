// Explained in vic/gray-dots.md: The gray dot that the 8565 shows at each write to a color register, and how to hide it.
BasicUpstart2(start)
//! run: cycles=10000000
//! vic: 8565

.const LINE = 100               // stable raster: irq1 here, irq2 on the next line
.const FIRST = 107              // first line of text row 7

.const START = 58               // every line of the cycle-exact part starts in this cycle
.const MIDDLE = 46              // a write in this cycle comes near column 30
.const texts = List().add("$D021, THE SAME COLOR     ", "$D021, ANOTHER COLOR      ", "$D021, LIGHT GRAY         ",
                          "$D021 UNDER A CHARACTER   ", "$D022, NOT IN USE         ", "$D021 OUTSIDE THE PICTURE ", "$D020, THE SAME COLOR     ")

.encoding "screencode_upper"
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    ldx #0
!:  lda #' '
    .for (var i = 0; i < 4; i++) sta $0400 + i * $100,x
    lda #1
    .for (var i = 0; i < 4; i++) sta $d800 + i * $100,x
    inx
    bne !-
    ldx #25
!:  .for (var i = 0; i < texts.size(); i++) {
        lda text + i * 26,x
        sta $0400 + (7 + i * 2) * 40,x
    }
    dex
    bpl !-
    lda #160                    // row 4: a white character where the write comes
    sta $0400 + 13 * 40 + 30
    lda #6
    sta $d020
    sta $d021
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
wait:
    lda #252
!:  cmp $d012
    bne !-
shown:                          //! pal: line=252 hits>=100
                                //! image: pal=1ad2c08409262957
                                //! picture: images/gray-dots.png
    nop
!:  cmp $d012
    beq !-
    jmp wait

text: .for (var i = 0; i < texts.size(); i++) .text texts.get(i)

.align $100
irq1:
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 12, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=102 cycle=3 hits>=100
    Pad((FIRST - 1 - 102) * 63 + START - 3)
    Lines($d021, 6)             // row 7: the color does not change
    Lines($d021, 2)
    Lines($d021, 15)
    Lines($d021, 6)             // row 13: under the white character
    Lines($d022, 6)
    Blank(1)
    .for (var i = 0; i < 7; i++) Write(5, $d021, 6)
    Blank(8)
    Blank(1)
    .for (var i = 0; i < 7; i++) Write(57, $d020, 6)
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    rti

// Each macro here starts in cycle START and ends there, one or more lines later.
.macro Pad(cycles) {
    .if (mod(cycles, 2) == 1) bit $00
    .fill (cycles - 3 * mod(cycles, 2)) / 2, NOP
}
.macro Write(cycle, register, color) {  // the STA writes in this cycle of the line
    Pad(cycle)
    lda #color
    sta register
    Pad(63 - 6 - cycle)
}
.macro Blank(lines) {           // the first line is a bad line: 20 cycles
    Pad(20)
    .for (var i = 1; i < lines; i++) Pad(63)
}
.macro Lines(register, color) { // 8 lines with a write in 7 of them, and 8 lines without
    Blank(1)
    .for (var i = 0; i < 7; i++) {
        Pad(5)
        lda #6                  // the old color, outside the picture
        sta register
        Pad(MIDDLE - 5 - 6)
        lda #color
        sta register
        Pad(63 - 6 - MIDDLE)
    }
    lda #6                      // the bad line: 20 cycles
    sta register
    Pad(20 - 6)
    Blank7()
}
.macro Blank7() {
    .for (var i = 1; i < 8; i++) Pad(63)
}
