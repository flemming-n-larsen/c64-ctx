// Explained in irq/raster-interrupt.md: Install raster interrupts with and without the KERNAL; two tested programs and the usual mistakes.
// Raster interrupts beside BASIC: the KERNAL stays on, and its own work runs once per frame.
BasicUpstart2(start)

.const TOP    = 100             // first interrupt line
.const BOTTOM = 200             // second interrupt line

* = $0810
start:
    sei                         // no interrupt while the setup is half done
    lda #$7f                    // CIA 1 timer interrupt off
    sta $dc0d
    lda $dc0d                   // reading clears one that is waiting
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #TOP
    sta $d012
    lda $d011                   // bit 7 is bit 8 of the line
    and #$7f
    sta $d011
    lda #1                      // raster interrupt on
    sta $d01a
    asl $d019                   // clear one that is waiting
    cli
    rts                         // back to BASIC

top:                            //! pal: line=100 hits>=1000
    lda #2                      // red
    sta $d020
    sta $d021
    lda #<bottom
    ldx #>bottom
    ldy #BOTTOM
    sta $0314
    stx $0315
    sty $d012
    asl $d019                   // acknowledge
    jmp $ea81                   // short end: restore A, X, Y and return

bottom:                         //! pal: line=200 hits>=1000
                                //! picture: images/raster-interrupt.png cycles=8000000
    lda #6                      // blue
    sta $d020
    sta $d021
    lda #<top
    ldx #>top
    ldy #TOP
    sta $0314
    stx $0315
    sty $d012
    asl $d019
    jmp $ea31                   // long end: clock, cursor and keyboard, once per frame
