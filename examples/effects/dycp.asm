// Explained in effects/dycp.md: DYCP scroller: every character of the text has its own height, drawn into a charset.
// DYCP scroller: every character has its own height.
//! run: cycles=9000000
BasicUpstart2(start)

.const COLUMNS = 40
.const TOP    = 2               // first screen row of the scroll area
.const ROWS   = 6               // sine range 0-31, 2-row glyph cell, 1 row to clear
.const SCREEN = $0400 + TOP*40
.const FONT   = $3000           // copy of the ROM font
.const GFX    = $3800           // charset shown on screen: 2 chars per column
.const BLANK  = 80              // empty character code
.const LINE   = 51 + (TOP+ROWS)*8 // first line below the scroll area
.const ptr    = $fb

* = $0810
start:
    sei
    lda #$33                    // character ROM visible at $D000
    sta $01
    ldx #0
!:  lda $d000,x
    sta FONT,x
    lda $d100,x
    sta FONT+$100,x
    inx
    bne !-
    lda #$37
    sta $01
    ldx #0                      // clear screen and the display charset
!:  lda #BLANK
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    lda #0
    sta GFX,x
    sta GFX+$100,x
    sta GFX+$200,x
    inx
    bne !-
    lda #0
    sta $d020
    sta $d021
    sta phase
    lda #$1e                    // screen $0400, charset $3800
    sta $d018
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
main:                           // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $4000,x
    jmp main

irq:                            //! pal: line=116 hits>=200
                                //! picture: images/dycp-1.png cycles=8000000
                                //! picture: images/dycp-2.png cycles=8250000
    asl $d019
    dec fine                    // move left one pixel per frame
    bpl !+
    lda #7                      // after 8 pixels: next text character
    sta fine
    inc first
    lda phase                   // each character keeps its own height
    clc
    adc #4
    sta phase
!:  lda fine                    // 38 columns, x-scroll 0-7
    sta $d016
    inc phase

    lda #0                      // clear the glyph cells
    ldx #79
!:  .for (var i = 0; i < 8; i++) sta GFX + i*80,x
    dex
    bpl !-

    ldx #COLUMNS-1
column:
    txa                         // y = sine[phase + 4*column], 0-31
    asl
    asl
    clc
    adc phase
    tay
    lda sine,y
    sta height
    lsr
    lsr
    lsr
    tay
    lda rowlo,y
    sta ptr
    lda rowhi,y
    sta ptr+1
    txa                         // blank above, two glyph cells, blank below
    tay
    lda #BLANK
    sta (ptr),y
    tya
    clc
    adc #120
    tay
    lda #BLANK
    sta (ptr),y
    tya
    sec
    sbc #80
    tay
    txa
    asl
    sta (ptr),y
    ora #1
    sta cell
    tya
    clc
    adc #40
    tay
    lda cell
    sta (ptr),y

    txa                         // source glyph = message[first + column]
    clc
    adc first
    tay
    lda message,y
    asl
    asl
    asl
    sta src+1
    lda #>FONT
    adc #0
    sta src+2
    lda height                  // target = cell start + (y & 7)
    and #7
    ora gfxlo,x
    sta ptr
    lda gfxhi,x
    sta ptr+1
    ldy #7
src:
    lda FONT,y
    sta (ptr),y
    dey
    bpl src
    dex
    bpl column
finished:                       //! pal: line=60 hits>=200
    jmp $ea81

count:  .byte 0
fine:   .byte 7
first:  .byte 0
phase:  .byte 0
height: .byte 0
cell:   .byte 0
rowlo:  .fill ROWS, <(SCREEN - 40 + i*40)
rowhi:  .fill ROWS, >(SCREEN - 40 + i*40)
gfxlo:  .fill COLUMNS, <(GFX + i*16)
gfxhi:  .fill COLUMNS, >(GFX + i*16)
        .align $100
sine:   .fill 256, round(15.5 + 15.5*sin(toRadians(i*360/256)))
        .encoding "screencode_upper"
message:
        .for (var i = 0; i < 4; i++) {
            .text "DIFFERENT Y CHARACTER POSITION, MEASURED IN VICE, NOT GUESSED.  "
        }
