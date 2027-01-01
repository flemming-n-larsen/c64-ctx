// Explained in effects/rasterbars.md: Color bars: a new border and background color on every raster line, with tested code.
// Raster bars: one colour per raster line, in border and screen.
BasicUpstart2(start)
//! run: cycles=8000000

.const LINE  = 41               // stable raster: irq1 here, irq2 on the next line
.const FIRST = 44               // first coloured line
.const COUNT = 64
.const DELAY = 11
.const PAD   = 1

* = $0810
start:
    sei
    lda #$35
    sta $01
    ldx #0
    lda #$20                    // spaces, so the screen shows only $D021
!:  sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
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
    inc $5000,x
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
stable:                         //! pal: line=43 cycle=3 hits>=100
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    .for (var i = 0; i < COUNT; i++) {
        lda colors,x            // 4 cycles
        sta $d020               // 4
        sta $d021               // 4
        inx                     // 2
        .if (((FIRST + i) & 7) == 3 && FIRST + i >= 51) {
            .fill 3, NOP        // bad line: 20 cycles, the VIC takes the rest
        } else {
            .fill 23, NOP       // 14 + 49 = 63 cycles
            bit $00
        }
    }
    lda #14
    sta $d020
    lda #6
    sta $d021
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
finished:                       //! pal: line=108 hits>=100
                                //! image: pal=6c6b2a64390f19f1
                                //! picture: images/rasterbars.png
    pla
    tay
    pla
    tax
    pla
    rti

    .align $100
colors:
    .fill COUNT, List().add(0,11,12,15,1,15,12,11).get(i & 7)
