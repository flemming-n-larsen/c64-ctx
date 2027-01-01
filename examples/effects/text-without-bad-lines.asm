// Explained in effects/text-without-bad-lines.md: 25 different rows of text with one bad line, so every line has the same cycles; tested.
// 25 rows of text with only one bad line, and 80 balloons from eight sprites over it.
// The first text row is shown again and again; each time with another character set (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const LINE   = 34                      // irq1; stable point two lines later
.const DELAY  = 883                     // to line 53
.const SPRY   = 45                      // first sprite row: lines 46-66
.const SCREEN = $4400                   // VIC bank 1, inside the unused part of set 0
.const IMAGE  = $4180

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), NOP
}

* = $0810
start:
    sei
    lda #$33                            // character ROM visible for the CPU
    sta $01
    .for (var r = 0; r < 8; r++) {      // text row r becomes the first 40 characters of set r
        ldy #39
    !:  lda text + r*40,y
        ldx #<($4000 + r*$0800)
        stx $fd
        ldx #>($4000 + r*$0800)
        stx $fe
        jsr copychar
        dey
        bpl !-
    }
    lda #$35
    sta $01
    ldx #39                             // the only screen row that is read: 0, 1, 2 ... 39
!:  txa
    sta SCREEN,x
    lda #15
    sta $d800,x
    dex
    bpl !-
    ldx #62
!:  lda balloon,x
    sta IMAGE,x
    dex
    bpl !-
    lda #$02                            // VIC bank 1
    sta $dd00
    lda #0
    sta $7fff
    sta $d020
    sta $d021
    sta $d017
    sta $d01b
    sta $d01c
    sta $d01d
    ldx #7
!:  lda #(IMAGE - $4000)/64
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    lda #$ff
    sta $d015
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    jsr newframe
    lda #1
    sta $d01a
    asl $d019
    cli
main:                                   // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $c800,x
    jmp main
nmi:
    rti

copychar:                               // screen code A to character Y of the set at $fd
    sta $fb
    lda #0
    sta $fc
    .for (var i = 0; i < 3; i++) {
        asl $fb
        rol $fc
    }
    lda $fc
    ora #$d0
    sta $fc
    tya
    pha
    asl
    asl
    asl
    sta $f7                             // carry: characters 32-39
    lda $fe
    adc #0
    sta $fe
    lda $fd
    clc
    adc $f7
    sta $fd
    ldy #7
!:  lda ($fb),y
    sta ($fd),y
    dey
    bpl !-
    pla
    tay
    rts

newframe:
    inc angle
    ldx angle
    ldy #0
    .for (var c = 7; c >= 0; c--) {
        lda sine + c*24,x               // every column has its own place in the wave
        clc
        adc #c*36
        sta $d000 + c*2
        tya
        rol                             // the ninth bit
        tay
    }
    sty $d010
    lda #SPRY
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    lda #setval(0)
    sta $d018
    lda #$1b
    sta $d011
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    rts
.function setval(row) {                 // $D018: the screen, and character set row modulo 8
    .return ((SCREEN - $4000) >> 6) | (mod(row, 8) << 1)
}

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
stable:
    wait(DELAY)
lines:                          //! pal: line=52 cycle=54 hits>=100
    .for (var line = 53; line <= 250; line++) {
        .var row = floor((line - 51)/8)
        .var r = mod(line - SPRY - 1, 21)
        .var next = floor((line - SPRY - 1)/21) + 1
        .var n = 38
        .if (mod(line, 8) == 3) {       // first line of a text row: the next character set
            stx $d018                   // in cycle 14, before the first character is drawn
            .eval n -= 4
        }
        .if (mod(line, 8) == 2 && row < 24) {
            ldx #setval(row + 1)
            .eval n -= 2
        }
        .var job = 4                    // sprite line for the new Y
        .if (mod(line - r + job, 8) == 2) .eval job = 6
        .if (mod(line - r + job, 8) == 3) .eval job = 5
        .if (next == 1) .eval job = 9   // the program starts in line 53
        .if (r == job && next < 10) {
            ldy #SPRY + next*21
            .for (var c = 0; c < 8; c++) sty $d001 + c*2
            .eval n -= 34
        }
        wait(n)
        // The last line of a text row becomes a bad line in cycle 55. That is too late to read
        // characters, but in time to keep the display going.
        lda #(mod(line, 8) == 2 && row < 24 ? $1a : $1b)
        sta $d011
    }
last:                           //! pal: line=250 cycle=54 hits>=100
    jsr newframe
    asl $d019
finished:                       //! picture: images/text-no-bad-lines-1.png cycles=5000000
                                //! picture: images/text-no-bad-lines-2.png cycles=6600000
    pla
    tay
    pla
    tax
    pla
    rti

angle:  .byte 0
colors: .byte 7, 10, 13, 3, 14, 4, 8, 5
balloon:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
    .encoding "screencode_upper"
text:
    .text "THIS IS TEXT, BUT THERE IS NO BAD LINE  "
    .text "FOR IT. THE VIC-II READS ONE ROW OF     "
    .text "CHARACTER CODES, 0 TO 39, AND SHOWS IT  "
    .text "25 TIMES. EACH TIME ANOTHER CHARACTER   "
    .text "SET IS SWITCHED ON, SO THE ROWS LOOK    "
    .text "DIFFERENT. ALL OTHER LINES HAVE THE SAME"
    .text "NUMBER OF CYCLES, ALSO WITH 8 SPRITES.  "
    .text "                                        "
    .align $100
sine:   .fill 512, round(46 + 22*sin(toRadians(i*360/256)))
