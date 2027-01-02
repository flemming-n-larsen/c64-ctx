// Explained in effects/fpp.md: A carpet that waves in the light. Only every second line is a bad line (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const FIRST = 51                       // first line of the picture
.const DELAY = 25                       // the first STA to $D018 ends in the right border
.const PAIRS = 96                       // pairs of lines on the screen
.const LINES = 48                       // pairs of lines in memory
.const BANK  = $4000                    // VIC bank 1
.const WAVE  = 64                       // pairs of lines in one wave
.const part  = $fb                      // the part of the place in the carpet after the point
.const phase = $fc

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #39                             // only the first 40 characters are ever shown
    lda #8 + RED                        // 8 = multicolor
!:  sta $d800,x
    dex
    bpl !-
    lda #$02                            // VIC bank $4000-$7FFF
    sta $dd00
    lda #1
    sta $fd
    lda #0
    sta phase
    sta $d020
    sta $d021
    lda #$18                            // multicolor
    sta $d016
    lda #$1c                            // YSCROLL 4 keeps line 51 free
    sta $d011
    lda #FIRST - 1
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                                   // test load: instructions of 2 to 7 cycles in an irregular
    lda $fd                             // order, so the interrupt comes at every possible cycle
    asl
    bcc !+
    eor #$1d
!:  sta $fd
    and #3
    tax
!:  dex
    bpl !-
    inc $c000,x
    lda ($fe),y
    pha
    pla
    lsr $3000
    jmp main
nmi:
    rti

.align $100
irq:                                    //! pal: line=50 cycle=9-15 hits>=200
    pha                                 // 7 possible cycles; the loop works with all of them
    txa
    pha
    tya
    pha
    ldx #0
    ldy #0
    sty part
    wait(DELAY)
loop:                                   //! pal: line=50-234 hits>=200
copy: .for (var i = 0; i < 4; i++) {    // 83 cycles for two lines
        lda which,x                     // which pair of lines is shown here
        sta $d018
        lda #$18 | mod(FIRST + 2*i, 8)  // a bad line: the VIC starts the same row once more
        sta $d011
        .label lit1 = * + 1
        lda light1,x                    // the light, in the border
        sta $d022
        .label lit2 = * + 1
        lda light2,x
        sta $d023
        clc                             // the same pair of lines in the next frame:
        .label way = * + 1
        lda step,x                      // 0 to 1 further in the carpet
        adc part
        sta part
        tya
        adc #0
        tay
        lda show,y
        sta which,x
        inx
        .if (i < 3) {
            .fill 12, $ea               // free: 24 cycles
        } else {
            .fill 7, $ea
            bit $00
            cpx #PAIRS
            bcs done
            jmp loop                    // the last branch and this jump are part of the 83
        }
    }
done:
    .fill 12, $ea                       // until the last line has ended
    lda #$7c                            // a forbidden mode: black until the next picture
    sta $d011
    asl $d019
    ldx phase                           // the next frame is ready, only the wave must move on
    inx
    txa
    and #WAVE-1
    sta phase
    .for (var i = 0; i < 4; i++) {
        sta copy[i].way
        sta copy[i].lit1
        sta copy[i].lit2
    }
    cmp #20
    bne ready
shot:                                   //! image: pal=5f4708fee784186c
    nop
ready:                                  //! pal: line=245 hits>=200
                                        //! picture: images/carpet-1.png cycles=9000000
                                        //! picture: images/carpet-2.png cycles=9500000
    pla
    tay
    pla
    tax
    pla
    rti

which:  .fill PAIRS, d018(LINES - 1)
.function bright(i) .return floor(1.999 - 1.999 * sin((i - 6) * 2 * PI / WAVE))
.var field = List().add(BLUE, BLUE, LIGHT_BLUE, CYAN)
.var yarn  = List().add(BROWN, ORANGE, LIGHT_RED, YELLOW)
    .align $100
step:   .fill WAVE + PAIRS, 150 + 100 * sin(i * 2 * PI / WAVE)      // parts of a pair, 1/256
    .align $100
light1: .fill WAVE + PAIRS, field.get(bright(i))
    .align $100
light2: .fill WAVE + PAIRS, yarn.get(bright(i))
show:   .fill 128, i < LINES ? d018(i) : d018(LINES - 1)            // after the carpet: empty

// ---- the carpet: 160 x 96 pixels. 1 and 2 change with the light, 3 is always red ----
.function pixel(x, y) {
    .var px = x - 32
    .var py = y - 2
    .if (px < 0 || px >= 96 || py < 0 || py >= 92) .return 0
    .if (py < 4 || py >= 88) .return mod(px, 2) == 0 ? 2 : 0                // fringe
    .if (px < 3 || px >= 93 || py < 7 || py >= 85) .return 3
    .var far = abs(mod(px - 3, 30) - 15) * 13 + abs(mod(py - 7, 26) - 13) * 15
    .if (far < 50) .return 2
    .if (far < 90) .return 3
    .if (far < 130) .return 1
    .return far < 165 ? 2 : 1
}

// ---- the picture in memory: like fpp.asm, but the top two lines of each character are used ----
.const codes = List()                   // characters 0-4 and 128-132 lie under the screens; 255 stays empty
.for (var c = 5; c < 255; c++) .if (c < 128 || c > 132) .eval codes.add(c)
.for (var s = 0; s < 6; s++) {
    * = BANK + s*$400 "screen"
    .fill 40, codes.get(s*40 + i)
}
.for (var m = 0; m < 8; m++) {
    .for (var s = 0; s < 6; s++) .for (var c = 0; c < 40; c++) {
        * = BANK + m*$800 + codes.get(s*40 + c)*8 "pair"
        .for (var y = 0; y < 2; y++) {
            .var b = 0
            .for (var x = 0; x < 4; x++) .eval b = b*4 + pixel(c*4 + x, 2*(m*6 + s) + y)
            .byte b
        }
    }
}
.function d018(pair) .return (mod(pair, 6) << 4) | (floor(pair / 6) << 1)
