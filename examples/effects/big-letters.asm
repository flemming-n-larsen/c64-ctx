// Explained in effects/big-letters.md: A font of 16 x 16 pixels made from the character ROM, and a scroller two rows high.
BasicUpstart2(start)
//! run: cycles=9000000

.const ROUND  = $3000           // the font with round corners, 2048 bytes
.const PLAIN  = $3800           // the font with every pixel doubled
.const ROW    = 12
.const LINE   = 51 + ROW*8 - 2  // two lines above the scroller
.const TEXT   = $0400 + ROW*40
.const SPEED  = 2               // pixels per frame: 1, 2, 4 or 8
.const from   = $f7             // zero page
.const left   = $f9
.const right  = $fb

* = $0810
// ---- the font ----
// A = high byte of the place for the font. X = $ff: round corners, 0: only doubled. Call it with interrupts off.
// Character c becomes four: c, c + 64 to the right, c + 128 below, c + 192 below to the right
make_font: {
    sta left+1
    clc
    adc #2
    sta right+1
    stx round
    lda #0
    sta left
    sta right
    sta from
    lda #$d0
    sta from+1
    lda $01
    pha
    lda #$33                    // the character ROM in place of the I/O chips
    sta $01
letter:
    ldy #7
!:  lda (from),y
    sta rows+1,y                // there is an empty row above and below
    dey
    bpl !-
    ldx #0
    jsr four_rows               // the upper two characters
    jsr four_rows               // the lower two
    lda left+1
    sec
    sbc #8
    sta left+1
    adc #1
    sta right+1
    lda left                    // the next letter
    clc
    adc #8
    sta left
    sta right
    sta from
    bcc letter
    inc left+1
    inc right+1
    inc from+1
    lda from+1
    cmp #$d2                    // 64 letters
    bne letter
    pla
    sta $01
    rts

four_rows:
    ldy #0
row:
    lda rows+1,x                // 8 pixels at once: the row itself
    sta e
    asl
    eor e
    sta differs_right           // where the pixel to the right is another
    lda e
    lsr
    sta l
    eor e
    sta differs_left
    eor differs_right           // left and right differ from each other
    sta m
    lda rows,x
    eor rows+2,x                // and above and below do too: a corner
    and m
    and round: #0
    sta m
    lda l
    eor rows,x                  // 0: left is like above, so the corner is upper left or lower right
    and m
    sta other
    eor m
    sta same
    lda same                    // the upper of the two new rows
    and differs_left
    eor e
    sta a
    lda other
    and differs_right
    eor e
    jsr put
    lda other                   // the lower one
    and differs_left
    eor e
    sta a
    lda same
    and differs_right
    eor e
    jsr put
    inx
    cpy #8
    bne row
    lda left+1                  // the characters below are 1024 bytes further
    clc
    adc #4
    sta left+1
    adc #2
    sta right+1
    rts

put:                            // mixes the pixels of a and A: 16 pixels
    sta b
    stx x
    lsr
    lsr
    lsr
    lsr
    tax
    lda spread,x
    sta t
    lda a
    lsr
    lsr
    lsr
    lsr
    tax
    lda spread,x
    asl
    ora t
    sta (left),y
    lda b
    and #15
    tax
    lda spread,x
    sta t
    lda a
    and #15
    tax
    lda spread,x
    asl
    ora t
    sta (right),y
    iny
    ldx x: #0
    rts
spread: .fill 16, (i & 1) | (i & 2) << 1 | (i & 4) << 2 | (i & 8) << 3
rows:   .fill 10, 0
e: .byte 0
l: .byte 0
m: .byte 0
a: .byte 0
b: .byte 0
t: .byte 0
same:  .byte 0
other: .byte 0
differs_left:  .byte 0
differs_right: .byte 0
}

// ---- the scroller ----
irq:                            //! pal: line=145 hits>=100
    asl $d019
    lda $d012                   // write in the border, not inside the last line above
!:  cmp $d012
    beq !-
    lda fine: #7                // 38 columns and x-scroll
    sta $d016
    lda #LINE + 18              // first line below the two rows
!:  cmp $d012
    bne !-
    lda #$c8
    sta $d016
    lda fine
    sec
    sbc #SPEED
    bcs same_column
    adc #8
    sta fine
    ldx #0                      // 8 pixels done: both rows one column to the left
!:  lda TEXT+1,x
    sta TEXT,x
    lda TEXT+41,x
    sta TEXT+40,x
    inx
    cpx #39
    bne !-
    lda half                    // a letter is two columns wide
    eor #$40
    sta half
    bne second
    inc next
    bne second
    inc next+1
second:
    lda next: message - 1       // letters of 0 to 63
    bpl !+
    lda #<message               // the end: start again
    sta next
    lda #>message
    sta next+1
    lda message
!:  ora half: #$40              // right half: + 64
    sta TEXT+39
    ora #$80                    // lower half: + 128
    sta TEXT+79
moved:                          //! pal: line=181 hits>=10
    jmp other_font              // $ea81 in your own program
same_column:
    sta fine
still:                          //! pal: line=164 hits>=10
    jmp other_font              // $ea81 in your own program

    .encoding "screencode_upper"
message:
    .text "ROUND CORNERS: BIG LETTERS FROM THE CHARACTER ROM... 0123456789 (C64) ?!   "
    .byte $ff

// ---- test ----
other_font: {                   // the text at the bottom has the other font
    lda #LINE + 42
!:  cmp $d012
    bne !-
    lda #$1e                    // font $3800
    sta $d018
    lda #251
!:  cmp $d012
    bne !-
    lda #$1c                    // font $3000
    sta $d018
shot:                           //! picture: images/big-letters.png cycles=5800000
                                //! zoom: images/big-letters-round.png from=images/big-letters.png area=176,66,64,18 scale=5
                                //! zoom: images/big-letters-doubled.png from=images/big-letters.png area=176,194,64,18 scale=5
    jmp $ea81
}
.const ROUND_SUM = $212d6       // the sum of all bytes, from a model on the PC
.const PLAIN_SUM = $216de
.macro Sum(font, wanted) {
    lda #>font
    sta from+1
    ldy #0
    sty from
    sty sum
    sty sum+1
    ldx #8
!:  clc
    lda (from),y
    adc sum
    sta sum
    bcc !+
    inc sum+1
!:  iny
    bne !--
    inc from+1
    dex
    bne !--
    lda sum
    cmp #<wanted
    bne wrong
    lda sum+1
    cmp #>wanted
    beq end
wrong:
    lda #2
    sta $d020
    jmp *
sum: .word 0
end:
}
.macro Big(text, place) {       // text that stands still
    ldx #text.size() - 1
!:  lda letters,x
    pha
    txa
    asl
    tay
    pla
    sta place,y
    ora #$80
    sta place+40,y
    eor #$c0
    sta place+1,y
    ora #$80
    sta place+41,y
    dex
    bpl !-
    jmp end
letters: .text text
end:
}
start:
    sei
    ldx #0
    lda #$20
!:  sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #LIGHT_GREY
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    lda #$20
    inx
    bne !-
    ldx #39                     // a color for each of the two rows
!:  lda #YELLOW
    sta $d800 + ROW*40,x
    lda #ORANGE
    sta $d828 + ROW*40,x
    dex
    bpl !-
begin:
    lda #>ROUND
    ldx #$ff
    jsr make_font
made:
    lda #>PLAIN
    ldx #0
    jsr make_font
    Sum(ROUND, ROUND_SUM)
    Sum(PLAIN, PLAIN_SUM)
    Big("ROUNDED: CORNERS", $0400 + 40*4 + 2)
    Big("DOUBLED: CORNERS", $0400 + 40*20 + 2)
    lda #$1c                    // screen $0400, font $3000
    sta $d018
    lda #0                      // a black border: the switch to 38 columns cannot be seen
    sta $d020
    sta $d021
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fd
    bne main
    inc $4000,x
    jmp main
