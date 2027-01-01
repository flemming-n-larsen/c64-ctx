// Explained in display-modes/hcb.md: Half Char Bitmap: four new colors in every 4 x 4 pixels, also from color RAM; tested code.
// HCB: new screen, color RAM and background every four raster lines (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 69
.const PAD   = 13
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first FLI line

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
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
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d021
    lda #$18                        // multicolor
    sta $d016
    lda #$3b                        // bitmap on; YSCROLL 3: line 51 is a normal bad line
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $3000,x
    jmp main
count:  .byte 0
nmi:
    rti

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=47 cycle=3 hits>=200
    HalfColors(0)                   // color RAM for the first half row
    lda #$08
    sta $d018
    lda #bgcolor(0)
    sta $d021
    wait(DELAY)                     // to line 51, just before its bad line
rows:                           //! pal: line=51 cycle=55 hits>=200
    .for (var r = 0; r < 25; r++) {
        // first line of the row: a normal bad line has just read the colors
        HalfColors(r*2 + 1)         // 180 cycles
        lda #$18
        sta $d018
        lda #bgcolor(r*2 + 1)
        sta $d021                   // in the border, just before line 4 of the row
        wait(PAD)
        lda #$3f                    // bad line again, after cycle 14: screen 2, same bitmap row
        sta $d011
        lda #$3b                    // line 0 of the next row gets its normal bad line
        sta $d011
        .if (r < 24) {
            HalfColors(r*2 + 2)
            lda #$08
            sta $d018
            lda #bgcolor(r*2 + 2)
            sta $d021
            wait(12)
        }
    }
    wait(180)
    lda #0
    sta $d021
frameend:                       //! pal: line=250 hits>=200
                                //! image: pal=2b3e316ce986da76
                                //! picture: images/hcb.png
                                //! zoom: images/hcb-zoom.png from=images/hcb.png area=48,35,32,16 scale=10 grid=8x8
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti

// Test picture. h is the half row, 0-49, and c the column.
.function color01(h, c) { .return mod(c + h, 16) }
.function color10(h, c) { .return mod(c + h + 4, 16) }
.function color11(h, c) { .return mod(c + h + 8, 16) }     // color RAM
.function bgcolor(h)    { .return mod(h, 16) }

// Writes the 37 colors of half row h to color RAM: one LDA per color, 180 cycles.
.macro HalfColors(h) {
    .var used = 0
    .for (var v = 0; v < 16; v++) {
        .var first = true
        .for (var c = 3; c < 40; c++) .if (color11(h, c) == v) {
            .if (first) { lda #v }
            .if (first) .eval used++
            .eval first = false
            sta $d800 + floor(h / 2)*40 + c
        }
    }
    wait((16 - used)*2)
}

.for (var s = 0; s < 2; s++) {
    * = $4000 + s*$400
    .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) {
        .byte color01(r*2 + s, c) << 4 | color10(r*2 + s, c)
    }
}
* = $6000
    .fill 8000, %01101100
