// Explained in effects/dma-delay.md: a whole program that VICE's VSP crash cannot damage. Code, tables, stack, music and picture.
BasicUpstart2(start)
//! run: cycles=9800000

// ---- zero page: no address that ends in 7 or F ----
.label position = $02               // 2 bytes
.label moving   = $04               // 1 to the left, $ff back
.label fine     = $05
.label yscroll  = $06
.label into     = $08               // 2 bytes
.label row      = $0a
.label drawn    = $0b               // 1 when the trick of this frame is over
.label wait     = $0c
.label step     = $0d
.label phase    = $0e

// Instructions of together n bytes, 1-7, that do not reach an address ending in 7 or F. NOPs fill the gap.
.macro ROOM(n) {
    .if (mod(*, 8) + n > 7) .fill 8 - mod(*, 8), NOP
}
.macro ENDPAGE(value) { .fill 256 - mod(*, 256), value }

// ---- runs once, before the first VSP: this part needs no care ----
* = $0810 "start"
start:
    sei
    lda #$35                        // BASIC and KERNAL off
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    ldx #$fe                        // 6 bytes are on the stack when the trick runs: $01FE-$01F9
    txs
    ldy #7                          // $FFFF is the high byte of the interrupt vector
    lda #>irq1
!:  sta $ff00,y                     // all 32 bytes of its page that end in 7 or F get the same value
    tya
    clc
    adc #8
    tay
    lda #>irq1
    bcc !-
    lda #<irq1
    sta $fffe
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #0
!:  lda colors,x                    // color RAM is a chip of its own: nothing to protect
    sta $d800,x
    lda colors+256,x
    sta $d900,x
    lda colors+512,x
    sta $da00,x
    lda colors+768,x
    sta $db00,x
    inx
    bne !-

    lda #0                          // test: are the 32 bytes the same in each page of the list?
    sta $fb
    ldx #0
check:
    lda pages,x
    sta $fc
    ldy #7
    lda ($fb),y
    sta $fd
!:  lda ($fb),y
    cmp $fd
    bne wrong
    tya
    clc
    adc #8
    tay
    bcc !-
    inx
    cpx #pagesEnd-pages
    bne check
    beq safe
wrong:
    lda #2
    sta $d020
    jmp wrong
safe:
    lda #0
    sta $d020
    sta position
    sta position+1
    sta drawn
    sta step
    sta phase
    sta row
    lda #1
    sta moving
    sta wait
    lda #8
    sta fine
    lda #$3b
    sta yscroll
    lda #<slide
    sta into
    lda #>slide
    sta into+1
    lda sky
    sta $d021
    ldx #$18
!:  lda sid,x
    sta $d400,x
    dex
    bpl !-
    lda #$38                        // matrix at $0C00, bitmap at $2000
    sta $d018
    lda #47
    sta $d012
    lda #$3b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    cli
    jmp main
sid:                                // pulse, sawtooth and triangle
    .byte 0,0,0,8,$40,$09,$a4,  0,0,0,4,$20,$00,$68,  0,0,0,8,$10,$2a,$a9,  0,$30,$f2,$1f

// ---- the interrupts: all three start in one page, so the vector keeps its high byte ----
* = $1100 "interrupts"
irq1:
    ROOM(3)
    pha
    txa
    pha
    ROOM(2)
    tya
    pha
    ROOM(5)
    lda #<irq2
    sta $fffe
    ROOM(3)
    inc $d012
    ROOM(3)
    asl $d019
    ROOM(2)
    tsx
    cli
    .fill 14, NOP
bars:                               // the colors of the sky, one for each row
    ROOM(3)
    pha
    txa
    pha
    ROOM(2)
    ldx #2
!:  ROOM(3)
    dex
    bne !-
    ROOM(5)
    ldx row
    lda sky,x
    ROOM(5)
    sta $d021
    inx
    inx
    ROOM(5)
    stx row
    lda $d012
    ROOM(6)
    clc
    adc #8
    sta $d012
    ROOM(2)
    cpx #2*22
    ROOM(2)
    bne !+
    ROOM(5)
    lda #47
    sta $d012
    ROOM(5)
    lda #<irq1
    sta $fffe
!:  ROOM(3)
    asl $d019
    ROOM(4)
    pla
    tax
    pla
    rti
nmi:
    ROOM(1)
    rti

irq2:
    ROOM(3)
    txs
    ldx #6
!:  ROOM(3)
    dex
    bne !-
    ROOM(5)
    inc $11
    lda $d012                       // INC takes 5 cycles, and nothing uses $11
    ROOM(5)
    cmp $d012
    beq stable
stable:                             //! pal: line=49 cycle=3 hits>=100
    ROOM(6)
    lda sky
    sta $d021                       // black under the mountains, blue again here
    ROOM(2)
    ldx #4
!:  ROOM(3)
    dex
    bne !-
    ROOM(5)
    lda fine
    sta $d016
    ROOM(4)
    ldx #$3b
    lda yscroll                     // $3A: line 50 becomes a bad line. $3B: it does not
    ROOM(3)
    jmp (into)                      // each byte further in is one cycle less
after:
    ROOM(5)
    lda #58
    sta $d012
    ROOM(5)
    lda #<bars
    sta $fffe
    ROOM(4)
    lda #2
    sta row
    ROOM(3)
    asl $d019
    ROOM(4)
    lda #1
    sta drawn
    ROOM(4)
    pla
    tay
    pla
    tax
    ROOM(2)
    pla
    rti
    .errorif * > $1200, "the interrupts must start in one page"
    ENDPAGE(NOP)

// ---- the slide, in a page where the 32 bytes are $C9 ----
* = $1200 "slide"
    .fill 4, $c9
slide:
    .fill 38, $c9
    .byte $c5, $ea
write:                              //! pal: line=50 cycle=11-49 hits>=100
    sta $d011                       // the VIC starts to read here
    cmp #0                          // $C9 at an address that ends in 7
    stx $d011                       // the next line is a normal bad line: the picture starts
    jmp after
    ENDPAGE($c9)

// ---- tables: only the even addresses are used ----
.macro EVEN(list) { .for (var i = 0; i < list.size(); i++) .byte list.get(i), NOP }
.const notes = List()
.for (var n = 0; n < 60; n++) .eval notes.add(round(440*pow(2, (n-45)/12) * 16777216/985248))
.const low = List()
.const high = List()
.for (var n = 0; n < 60; n++) {
    .eval low.add(<notes.get(n))
    .eval high.add(>notes.get(n))
}
.function double(list) {            // note numbers become places in the tables
    .const result = List()
    .for (var i = 0; i < list.size(); i++) .eval result.add(list.get(i)*2)
    .return result
}
* = $1300 "tables"
lows:   EVEN(low)
highs:  EVEN(high)
    ENDPAGE(NOP)
sky:    EVEN(List().add(6,6,6,6,4,4,4,4,2,2,2,8,8,8,8,10,10,10,7,7,7, 0))
chords: EVEN(double(List().add(33,36,40,45, 29,33,36,41, 24,28,31,36, 31,35,38,43)))    // Am F C G
bass:   EVEN(double(List().add( 9, 9,21, 9,  5, 5,17, 5, 12,12,24,12,  7, 7,19, 7)))
lead:   EVEN(double(List().add(52,52,57,57,55,52,50,48, 48,48,53,53,52,50,48,45, 43,43,48,48,52,52,55,52, 50,50,47,47,50,55,59,55)))
    ENDPAGE(NOP)

// ---- the main program: after the trick it repairs the picture, moves and plays ----
* = * "main"
main:
    ROOM(4)
    lda drawn
    beq main
    ROOM(4)
    lda #0
    sta drawn
repair:                             //! pal: line=53 hits>=100
    .for (var p = 0; p < 32; p++) {
        .if (!equal(p)) {
            .const done = Hashtable()
            .for (var c = 0; c < 32; c++) {         // each value once, and all the places it belongs
                .const value = bits(p*32+c, 7)
                .if (!done.containsKey(value)) {
                    .eval done.put(value, 1)
                    ROOM(5)
                    lda #value
                    .for (var d = c; d < 32; d++) .if (bits(p*32+d, 7) == value) {
                        ROOM(3)
                        sta bitmap + p*256 + d*8 + 7
                    }
                }
            }
        }
    }
repaired:                           //! pal: line=118 hits>=100
    ROOM(3)
    jsr move
    ROOM(3)
    jsr prepare
    ROOM(3)
    jsr play
frame:                              //! pal: line=125-129 hits>=100
                                    //! picture: images/dma-delay-safe.png cycles=8400000
    ROOM(3)
    jmp main

move:                               // from 0 to 312 and back
    ROOM(5)
    clc
    lda position
    adc moving
    ROOM(2)
    sta position
    ROOM(4)
    lda moving
    bmi back
    ROOM(6)
    lda position+1
    adc #0
    sta position+1
    ROOM(5)
    beq !+
    lda position
    ROOM(4)
    cmp #<312
    bne !+
    ROOM(4)
    lda #$ff
    sta moving
!:  ROOM(1)
    rts
back:
    ROOM(6)
    lda position+1
    adc #$ff
    sta position+1
    ROOM(4)
    ora position
    bne !-
    ROOM(5)
    lda #1
    sta moving
    rts

prepare:                            // from the position to XSCROLL and a number of cells
    ROOM(7)
    lda #0
    sec
    sbc position
    and #7
    ROOM(4)
    ora #$10
    sta fine                        // multicolor, 38 columns
    ROOM(6)
    lda position
    clc
    adc #7
    tax
    ROOM(5)
    lda position+1
    adc #0
    lsr
    ROOM(5)
    txa
    ror
    lsr
    lsr
    tax
    ROOM(2)
    bne !+
    ROOM(4)
    lda #$3b
    sta yscroll                     // no cells: no bad line on line 50
    ROOM(5)
    lda #<slide
    sta into
    rts
!:  ROOM(4)
    lda #$3a
    sta yscroll
    ROOM(7)
    txa
    clc
    adc #<slide-1
    sta into
    rts

play:
    ROOM(4)
    dec wait
    beq !+
    ROOM(3)
    jmp arpeggio
!:  ROOM(4)
    lda #7
    sta wait
    ROOM(6)
    lda step
    and #$30
    lsr
    sta phase+2
    ROOM(6)
    lda step
    and #6
    ora phase+2
    ROOM(4)
    tax
    ldy bass,x
    ROOM(6)
    lda lows,y
    sta $d400
    ROOM(6)
    lda highs,y
    sta $d401
    ROOM(5)
    ldx step
    ldy lead,x
    ROOM(6)
    lda lows,y
    sta $d40e
    ROOM(6)
    lda highs,y
    sta $d40f
    ROOM(5)
    lda #$40
    sta $d404
    ROOM(5)
    lda #$41
    sta $d404
    ROOM(5)
    lda #$10
    sta $d412
    ROOM(5)
    lda #$11
    sta $d412
    ROOM(5)
    lda #$21
    sta $d40b
    ROOM(4)
    lda step
    clc
    adc #2
    ROOM(4)
    and #$3f
    sta step
arpeggio:
    ROOM(4)
    lda phase
    clc
    adc #2
    ROOM(4)
    and #6
    sta phase
    ROOM(5)
    ora phase+2
    tax
    ldy chords,x
    ROOM(6)
    lda lows,y
    sta $d407
    ROOM(7)
    lda highs,y
    sta $d408
    rts
    ENDPAGE(NOP)
codeEnd:
    .errorif * > $2000, "the code runs into the bitmap"

// ---- the picture: 320 x 200 and 24 cells more. One row is 8 lines lower at its right end, so the two ends meet ----
.function near(x) {
    .const a = toRadians(x*360/160)
    .return round(138 - 12*sin(2*a+1) - 8*sin(5*a) - 3*sin(13*a+2) - x/20)
}
.function far(x) {
    .const a = toRadians(x*360/160)
    .return round(114 - 10*sin(3*a+2) - 7*sin(7*a) - 2*sin(17*a) - x/20)
}
.function pixel(x, y) {             // 0: sky, 1: near mountains, 2: far mountains, 3: sun
    .if (y >= near(x)) .return 1
    .if (y >= far(x)) .return 2
    .return pow(2*x-200, 2) + pow(y-94, 2) < 484 ? 3 : 0
}
.function bits(cell, y) {
    .var b = 0
    .for (var x = 0; x < 4; x++) .eval b = b*4 + pixel(mod(cell,40)*4+x, floor(cell/40)*8+y)
    .return b
}
.function equal(page) {             // are the last lines of these 32 cells the same?
    .for (var c = 1; c < 32; c++) .if (bits(page*32+c, 7) != bits(page*32, 7)) .return false
    .return true
}
.label bitmap = $2000
* = $0c00 "matrix"
    .fill 1024, $06                 // the same two colors everywhere: black and blue
* = bitmap "bitmap"
.for (var c = 0; c < 1024; c++) .for (var y = 0; y < 8; y++) .byte bits(c, y)

* = $4000 "used once"
colors: .fill 1024, mod(floor(i/40), 25) < 11 ? 1 : 7        // the sun: white above, yellow below
pages:                              // the pages that the test at the start looks at
    .byte $0c, $0d, $0e, $0f, $ff
    .fill >(codeEnd-$1100), $11 + i
    .for (var p = 0; p < 32; p++) .if (equal(p)) .byte (>bitmap) + p
pagesEnd:
