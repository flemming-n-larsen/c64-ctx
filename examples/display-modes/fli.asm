// Explained in display-modes/fli.md: Flexible Line Interpretation: new bitmap colors on every raster line, with tested code.
// FLI, multicolor bitmap: a new screen matrix on every raster line (PAL).
//! run: cycles=9000000
BasicUpstart2(start)

.const DELAY = 43                   // measured: 42, 43 and 44 give a correct picture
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
    lda #$3c                        // bitmap on; YSCROLL 4 keeps line 51 free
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
stable:                             //! pal: line=47 cycle=3 hits>=200
    wait(200 + DELAY)
    ldx #0
line:                               // 23 cycles: all a bad line leaves over
    lda d018,x
    sta $d018
    lda d011,x
    sta $d011
    inx
    cpx #200
    bne line
    lda #$3c
    sta $d011
frameend:                           //! pal: line=249 hits>=200
                                    //! image: pal=113c14b1086237f4
                                    //! picture: images/fli.png
                                    //! zoom: images/fli-zoom.png from=images/fli.png area=32,35,48,16 scale=10 grid=8x8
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

    .align $100
d018:   .fill 200, (mod(i, 8) << 4) | $08
    .align $100
d011:   .fill 200, $38 | mod(FIRST + i, 8)

// Test picture: line k of every cell takes its color from screen matrix k.
// Expected color at (column, line) = (column + row + k) & 15.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .fill 1000, mod(mod(i, 40) + floor(i / 40) + k, 16) << 4
}
* = $6000
    .fill 8000, %01010101
