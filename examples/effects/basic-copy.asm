// Explained in effects/basic-start.md: The BASIC screen is changed for a bitmap that looks exactly the same. Then each
// letter falls down pixel by pixel. Black comes from basic-start.asm
#define COPY
//! run: cycles=40000000

.label SCREEN = $d011           // black comes from an invalid mode: bitmap and ECM together
.const SHUT   = $7b
#import "basic-start.asm"

.const BITMAP  = $6000          // the copy
.const COLORS  = $5c00
.const COLUMN  = $8000          // a list of all letters: column, row
.const ROW     = $8400
.const FONT    = $8800          // the character set that is on the screen
#if !FIREWORKS
.const SLOTS   = 9              // so many letters fall at the same time: more would meet the beam
.const GRAVITY = $90            // 1/256 pixel per frame, faster in every frame
#endif
.const REST    = 30             // frames before the first letter, and after the last one
.const p = $f7                  // page zero, 2 bytes each
.const q = $f9

start:
    sei
    jsr copy
    jsr count                   // the pixels, for the test
    lda pixels
    sta pixels_before
    lda pixels+1
    sta pixels_before+1
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda $d020
    sta border
    lda #$3b
    sta background              // what "upper" writes to the screen
!:  bit $d011                   // the change MUST come below the last row
    bpl !-
    lda #$3b
    sta $d011
    lda $d018
    sta old_d018
    lda #(COLORS - $4000)/$40 | (BITMAP - $4000)/$400
    sta $d018
    lda $dd00
    sta old_dd00
    and #%11111100
    ora #%10                    // $4000 to $7FFF
    sta $dd00
    lda #251
    ldx #<fall
    ldy #>fall
    clc
    jsr next_irq
    lda #1
    sta $d01a
    sta $d019
    cli
    jmp main

// ---- draw the text screen as a bitmap, and make a list of the letters ----
copy: {
    lda $d018                   // capitals, or small letters?
    and #2
    asl
    asl
    ora #$d0
    sta from+1
    lda #$33                    // the character ROM
    sta $01
    ldy #8
    ldx #0
!:  lda from: $d000,x
    sta to: FONT,x
    inx
    bne !-
    inc from+1
    inc to+1
    dey
    bne !-
    lda #$35
    sta $01
    ldx #0                      // the colors: text and background
!:  .for (var i = 0; i < 4; i++) {
        lda $0400 + i*250,x
        cmp #' '
        beq empty               // the color of an empty place cannot be seen: take that of the text
        lda $d800 + i*250,x
        jmp both
    empty:
        lda $0286
    both:
        asl
        asl
        asl
        asl
        sta $02
        lda $d021
        and #15
        ora $02
        sta COLORS + i*250,x
    }
    inx
    cpx #250
    beq !+
    jmp !-
!:  lda #0                      // the rest of the last page, for the test
    ldx #$40
!:  sta BITMAP + $1f00,x
    inx
    bne !-
    lda #<BITMAP
    sta p
    lda #>BITMAP
    sta p+1
    lda #0
    sta row
nextrow:
    lda #0
    sta column
nextcell:
    ldx row
    ldy column
    jsr letter                  // q = its eight bytes, A = the character
    cmp #' '
    beq draw
    lda row
    sta list_row: ROW
    lda column
    sta list_column: COLUMN
    inc list_row
    inc list_column
    bne !+
    inc list_row+1
    inc list_column+1
!:  inc letters
    bne draw
    inc letters+1
draw:
    ldy #7
!:  lda (q),y
    sta (p),y
    dey
    bpl !-
    lda p
    clc
    adc #8
    sta p
    bcc !+
    inc p+1
!:  inc column
    lda column
    cmp #40
    bne nextcell
    inc row
    lda row
    cmp #25
    bne nextrow
    rts
row:    .byte 0
column: .byte 0
}
// The eight bytes of the letter in row X, column Y: address in q, the character in A
letter: {
    lda screen_low,x
    sta at
    lda screen_high,x
    sta at+1
    lda at: $ffff,y
    pha
    ldx #0
    stx q+1
    .for (var i = 0; i < 3; i++) {
        asl
        rol q+1
    }
    sta q
    lda q+1
    adc #>FONT                  // the carry is clear
    sta q+1
    pla
    rts
}

#if !FIREWORKS                  // fireworks.asm has another effect here
// ---- 1: the letters fall. Once per frame, below the last row ----
fall:
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
same:                           //! picture: images/basic-copy-1.png cycles=4100000
    lda wait
    beq !+
    dec wait
    jmp end
!:  lda #0
    sta busy
    ldx #SLOTS - 1
slot:
    lda active,x
    beq free
    inc busy
    jsr move
    jmp next
free:
    jsr new
next:
    dex
    bpl slot
    jsr beam
falling:                        //! picture: images/basic-copy-2.png cycles=6000000
    lda busy
    bne !+
    lda #REST                   // all letters are down
    sta wait
    lda closed
    inc closed
    cmp #1
    bne !+
    jsr close
!:  jmp end

// One letter goes down: take it away, move it, draw it again. Drawing with EOR does both
move: {
    jsr draw
    lda speed_low,x
    clc
    adc #GRAVITY
    sta speed_low,x
    bcc !+
    inc speed_high,x
!:  clc
    adc y_low,x
    sta y_low,x
    lda y_high,x
    adc speed_high,x
    ldy column,x
    cmp floor,y
    bcc !+
    lda floor,y                 // it lands on the floor, or on the letter that came before it
    sta y_high,x
    sec
    sbc #8
    sta floor,y
    lda #0
    sta active,x
    beq draw
!:  sta y_high,x
draw:
    stx save
    lda font_low,x
    sta glyph
    lda font_high,x
    sta glyph+1
    lda y_high,x
    and #7
    pha
    lda y_high,x
    lsr
    lsr
    lsr
    tay
    lda column,x                // 8 bytes for each column
    asl
    asl
    asl
    php                         // its bit 8
    clc
    adc line_low,y
    sta p
    lda line_high,y
    adc #0
    plp
    adc #0
    sta p+1
    pla
    tay
    ldx #0
!:  lda glyph: $ffff,x
    eor (p),y
    sta (p),y
    inx
    cpx #8
    beq done
    iny
    cpy #8
    bne !-
    lda p                       // the rest is one row further down
    clc
    adc #<320
    sta p
    lda p+1
    adc #>320
    sta p+1
    ldy #0
    beq !-
done:
    ldx save
    rts
save: .byte 0
}
// Slot X gets a letter that is not falling yet
new: {
    lda letters
    ora letters+1
    bne !+
    rts
!:  jsr pick
    lda q
    sta font_low,x
    lda q+1
    sta font_high,x
    lda pick.y
    asl
    asl
    asl
    sta y_high,x
    lda #0
    sta y_low,x
    sta speed_low,x
    sta speed_high,x
    lda #1
    sta active,x
    inc busy
    rts
}
#endif

// Take a letter from any place in the list: column in "column,x", row in pick.y, its eight bytes at q
pick: {
    jsr random                  // a number below "letters"
    sta p
    lda seed+1
    and #3
    sta p+1
!:  lda p
    cmp letters
    lda p+1
    sbc letters+1
    bcc !+
    lsr p+1                     // too large: take half of it
    ror p
    jmp !-
!:  lda letters                 // the last letter of the list goes to its place
    bne !+
    dec letters+1
!:  dec letters
    lda letters
    sta last_row
    sta last_column
    lda letters+1
    clc
    adc #>ROW
    sta last_row+1
    sbc #>(ROW - COLUMN) - 1
    sta last_column+1
    lda p+1
    clc
    adc #>ROW
    sta p+1
    ldy #0
    lda (p),y
    sta y
    lda last_row: $ffff
    sta (p),y
    lda p+1
    sec
    sbc #>(ROW - COLUMN)
    sta p+1
    lda (p),y
    sta column,x
    lda last_column: $ffff
    sta (p),y
    txa
    pha
    ldy column,x
    ldx y
    jsr letter
    pla
    tax
    rts
y:  .byte 0
}
random:
    lda seed
    asl
    rol seed+1
    bcc !+
    eor #$2d
!:  sta seed
    rts

// The last frames: two rows of the bitmap get white on white
white_cells:
    ldx #79
    lda #$11
!:  sta COLORS + 12*40,x
    dex
    bpl !-
    rts

#if FIREWORKS
.label pixels_after = nothing   // no letter is left
#else
.label pixels_after = pixels_before
#endif
// ---- black. The test: the letters have only moved, so there MUST be as many pixels as before ----
demo:
    jsr count
    ldx #0
    lda #' '
!:  .for (var i = 0; i < 4; i++) sta $0400 + i*250,x
    inx
    cpx #250
    bne !-
    lda old_d018
    sta $d018
    lda old_dd00
    sta $dd00
    lda #0
    sta $d021
    lda #$1b
    sta $d011
    lda letters
    ora letters+1
    bne bad
    lda pixels
    cmp pixels_after
    bne bad
    lda pixels+1
    cmp pixels_after+1
    bne bad
    lda latest                  // and the work MUST be done before the first row
    cmp #51
    bcs bad
!:  lda $d012
    cmp #120
    bne !-
all_there:                      //! pal: line=120 hits>=1
#if FIREWORKS
    jmp gone
#else
    jmp begin
#endif
bad:
    jmp wrong
count: {
    lda #0
    sta pixels
    sta pixels+1
    sta p
    lda #>BITMAP
    sta p+1
    ldx #32
    ldy #0
nextbyte:
    lda (p),y
!:  beq empty
    asl
    bcc !-
    inc pixels
    bne !+
    inc pixels+1
!:  cmp #0
    bne !--
empty:
    iny
    bne nextbyte
    inc p+1
    dex
    bne nextbyte
    rts
}
pixels: .word 0
pixels_before: .word 0
nothing: .word 0
old_d018: .byte 0
old_dd00: .byte 0
seed:    .word $a55a
letters: .word 0
busy:    .byte 0
closed:  .byte 0
wait:    .byte REST
column:     .fill SLOTS, 0
#if !FIREWORKS
active:     .fill SLOTS, 0
y_low:      .fill SLOTS, 0
y_high:     .fill SLOTS, 0
speed_low:  .fill SLOTS, 0
speed_high: .fill SLOTS, 0
font_low:   .fill SLOTS, 0
font_high:  .fill SLOTS, 0
floor:      .fill 40, 192       // for each column: where the next letter stops
#endif
line_low:   .fill 25, <(BITMAP + i*320)
line_high:  .fill 25, >(BITMAP + i*320)
screen_low:  .fill 25, <($0400 + i*40)
screen_high: .fill 25, >($0400 + i*40)
