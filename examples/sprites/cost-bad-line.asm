// Explained in sprites/cost.md: Cycles sprites take, also when hidden, and how to choose numbers and Y; tested.
// The first cycles after a bad line, with six sprites: numbers 0-5, then 1-6.
BasicUpstart2(start)
//! run: cycles=6000000
.const LINE  = 88              // irq1; stable point two lines later
.const WAIT1 = 432             // to line 99, cycle 11
.const WAIT2 = 1100             // to a line below the first six sprites
.const WAIT3 = 2229             // to line 163, cycle 11
.macro wait(n) {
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
    ldx #7
!:  txa
    asl
    tay
    lda xs,x
    sta $d000,y
    dex
    bpl !-
    lda #0
    sta $d010
    sta $d015
    sta $d017
    lda #$1b
    sta $d011
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:
    inc count
    bne main
    jmp main
count: .byte 0
xs: .byte 40,70,100,130,160,190,220,250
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
stable:
    lda #95                     // line 99 is a bad line inside the sprites
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    lda #%00111111              // sprites 0-5
    sta $d015
    wait(WAIT1)
low:                            //! pal: line=99 cycle=11 hits>=100
    nop                         // the bad line stops this one half way
low2:                           //! pal: line=100 cycle=8 hits>=100
    nop
low3:                           //! pal: line=100 cycle=10 hits>=100
    wait(WAIT2)
    lda #%01111110              // sprites 1-6, on lower lines
    sta $d015
    lda #159
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(WAIT3)
high:                           //! pal: line=163 cycle=11 hits>=100
    nop                         // the bad line stops this one half way
high2:                          //! pal: line=163 cycle=56 hits>=100
    nop
high3:                          //! pal: line=164 cycle=10 hits>=100
    wait(20)
    lda #0
    sta $d015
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
