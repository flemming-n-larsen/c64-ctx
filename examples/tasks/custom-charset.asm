// Explained in tasks/custom-charset.md: Copy the character ROM to RAM, change characters, and show them with `$D018`.
BasicUpstart2(start)
//! run: cycles=9000000

.const CHARSET = $3000          // must be a multiple of $0800, not $1000-$1fff

* = $0810
start:
    lda #147                    // clear the screen
    jsr $ffd2
// Copy the character ROM, 2048 bytes, and make every character bold on the way
    sei                         // the I/O chips are gone while the ROM is seen
    lda #$33
    sta $01
    ldx #0
copy:
    .for (var page = 0; page < 8; page++) {
        lda $d000 + page * $100,x
        lsr
        ora $d000 + page * $100,x
        sta CHARSET + page * $100,x
    }
    inx
    bne copy
    lda #$37
    sta $01
    cli

// Draw an own character: screen code 0, "@"
    ldx #7
!:  lda balloon,x
    sta CHARSET + 0 * 8,x
    dex
    bpl !-

// Use it: bits 1-3 of $d018 are the character set address / $0800
    lda $d018
    and #%11110001
    ora #(CHARSET / $0800) << 1
    sta $d018

// Show the text
    ldx #0
!:  lda text,x
    sta $0400 + 12 * 40 + 4,x
    inx
    cpx #text_end - text
    bne !-
    sei                         // the picture is ready
wait:
    lda #251
!:  cmp $d012
    bne !-
finished:                       //! pal: line=251 hits>=100
                                //! image: pal=0b43d0bd3a07d3a8
                                //! picture: images/custom-charset.png
                                //! zoom: images/custom-charset-zoom.png from=images/custom-charset.png area=60,128,136,16 scale=4
    lda $d012
!:  cmp $d012
    beq !-
    jmp wait

balloon:
    .byte %00111100
    .byte %01111110
    .byte %01111110
    .byte %01111110
    .byte %00111100
    .byte %00100100
    .byte %00011000
    .byte %00011000
.encoding "screencode_upper"
text: .text "@ OWN CHARACTERS, BOLD LETTERS @"
text_end:
