// Explained in effects/swing.md: Tech-tech: each raster line of a picture has its own x position, 0-63 pixels, tested code.
// Tech-tech: every line of a picture has its own x position, 0-63 pixels.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 80               // stable raster: irq1 here, irq2 on the next line
.const ROW   = 4                // rows 4-6 hold the picture
.const FIRST = 51 + ROW*8       // its first raster line, a bad line
.const COUNT = 24
.const DELAY = 10
.const PAD   = 1
.const BANK  = $4000            // eight character sets, one per 8 pixels
.const SCREEN = $4400           // in the unused half of the first set
.const from  = $f7
.const to    = $f9
.const offset = $c000

* = $0810
start:
    sei
    lda #$33                    // character ROM visible
    sta $01
    jsr build
    lda #$35
    sta $01
    lda #$96                    // VIC bank 1
    sta $dd00
    ldx #0
!:  lda #127                    // empty character
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    inx
    bne !-
!:  txa                         // the picture is characters 0-119 in order
    sta SCREEN+ROW*40,x
    inx
    cpx #120
    bne !-
    jsr waves
    lda #$7f                    // CIA interrupts off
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
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $0600,x                 // unused memory, not the character sets
    jmp main

    .align $100
irq1:
    pha
    txa
    pha
    tya
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=82 cycle=3 hits>=100
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    .for (var i = 0; i < COUNT; i++) {
        lda set,x               // 4 cycles
        sta $d018               // 4
        lda scroll,x            // 4
        sta $d016               // 4
        inx                     // 2
        .if ((i & 7) == 0) {
            nop                 // bad line: the VIC takes the rest
        } else {
            .fill 21, NOP       // 18 + 45 = 63 cycles
            bit $00
        }
    }
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
finished:                       //! pal: line=107 hits>=100
                                //! picture: images/swing-1.png cycles=8000000
                                //! picture: images/swing-2.png cycles=8600000
                                //! zoom: images/swing-zoom.png from=images/swing-1.png area=32,64,128,30 scale=4
    inc phase
    jsr waves
    pla
    tay
    pla
    tax
    pla
    rti

waves:                          // tables for the next frame
    lda phase
    sta $fb
    ldx #0
!:  ldy $fb
    lda sine,y
    sta offset,x
    and #7
    ora #8
    sta scroll,x
    lda sine,y
    lsr
    lsr
    lsr
    asl
    ora #$10                    // screen at BANK + $0400
    sta set,x
    lda $fb
    clc
    adc #2
    sta $fb
    inx
    cpx #COUNT
    bne !-
    rts

build:
    lda #<BANK                  // clear all 16 KB
    sta to
    lda #>BANK
    sta to+1
    lda #0
    tay
    ldx #64
!:  sta (to),y
    iny
    bne !-
    inc to+1
    dex
    bne !-
    lda #>BANK
    sta to+1
    ldx #0
glyph:                          // ROM shape of text character x goes to character x
    lda #0
    sta from+1
    lda text,x
    asl
    rol from+1
    asl
    rol from+1
    asl
    rol from+1
    sta from
    lda from+1
    ora #$d0
    sta from+1
    ldy #7
!:  lda (from),y
    sta (to),y
    dey
    bpl !-
    lda to
    clc
    adc #8
    sta to
    bcc !+
    inc to+1
!:  inx
    cpx #120
    bne glyph
    ldx #0                      // set k is set 0 moved k characters to the right
    .for (var p = 0; p < 4; p++) {
!:      lda BANK + p*$100,x
        .for (var k = 1; k < 8; k++) sta BANK + k*$808 + p*$100,x
        inx
        bne !-
    }
    rts

    .encoding "screencode_upper"
text:                           // 3 rows; the last 8 columns stay empty
    .text "TECH-TECH MOVES EVERY LINE OF A         "
    .text "PICTURE WITH $D016 AND ONE OF           "
    .text "EIGHT CHARACTER SETS IN $D018.          "

phase:  .byte 0
    .align $100
set:    .fill COUNT, 0
scroll: .fill COUNT, 0
    .align $100
sine:   .fill 256, round(31.5 + 31.5*sin(toRadians(i*360/256)))
