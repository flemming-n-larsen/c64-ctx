// Explained in display-modes/fli-background.md: FLI with a new background color on every line: three free colors per line, with tested code.
// FLI with a new background color on every raster line too (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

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
    ldx #0                          // color RAM: green
    lda #5
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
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
stable:                         //! pal: line=47 cycle=3 hits>=200
    wait(200 + DELAY)
    .for (var i = 0; i < 200; i++) {    // 23 cycles per line, unrolled
        lda #mod(i, 16)                 // the picture's own background for this line
        sta $d021
        lda #mod(i, 8) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + i, 8)
        sta $d011
        wait(FIRST + i < 248 ? 5 : 45)  // no bad line after line 247: wait those 40 cycles
    }
    lda #0
    sta $d021
    lda #$3c
    sta $d011
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=64e79a2b33b81ec5
                                //! picture: images/fli-background.png
                                //! zoom: images/fli-background-zoom.png from=images/fli-background.png area=48,35,24,16 scale=10 grid=8x8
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

// Test picture: pairs 01, 10, 11, 00 in every cell. In line k, 01 and 10 come from matrix k,
// 11 from color RAM (the same in all lines) and 00 from the background of the line.
.for (var k = 0; k < 8; k++) {
    * = $4000 + k*$400
    .fill 1000, mod(mod(i, 40) + k, 16) << 4 | mod(mod(i, 40) + k + 8, 16)
}
* = $6000
    .fill 8000, %01101100
