// Explained in effects/sprite-stars.md: 72 stars at any place from 8 sprites: one pixel each, used again in 9 bands of the screen.
// 72 stars with 8 sprites: each sprite has one pixel, and is used again in 9 bands of the screen.
BasicUpstart2(start)
//! run: cycles=8000000

.const BANDS = 9
.const STEP  = 22                       // lines from one band to the next
.const TOP   = 50                       // Y of the sprites in the first band
.const band  = $fb
.const SHAPES = $2000                   // 15 shapes, with the pixel in line 3 to 17

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx $d01c
    stx $d017
    stx $d01d
!:  lda #' '
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    inx
    bne !-
    lda #$ff
    sta $d015
    jsr move
    jsr first
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

first:                                  // band 0 is set up below the screen
    ldx #0
    stx band
    jmp set
irq:
    asl $d019
    ldx band
    inx
    cpx #BANDS
    beq below
    stx band
set_band:                               //! pal: line=69-223 hits>=1000
    jsr set
band_set:                               //! pal: line=74-229 hits>=1000
                                        //! picture: images/sprite-stars-1.png cycles=8000000
                                        //! picture: images/sprite-stars-2.png cycles=8200000
    jmp $ea81
below:                                  //! pal: line=249 hits>=100
    jsr move
    jsr first
moved:                                  //! pal: line=280-282 hits>=100
    jmp $ea81

set: {                                  // the 8 sprites of band X
    lda ys,x
    .for (var s = 0; s < 8; s++) sta $d001 + s*2
    lda high,x
    sta $d010
    .for (var s = 0; s < 8; s++) {
        lda low + s*BANDS,x
        sta $d000 + s*2
        lda shape + s*BANDS,x
        sta $07f8 + s
        lda color + s*BANDS,x
        sta $d027 + s
    }
    lda next,x
    sta $d012
    rts
}

move: {                                 // all stars to the left, each with its own speed
    .for (var s = 0; s < 8; s++) {
        ldx #BANDS - 1
star:   lda low + s*BANDS,x
        sec
        sbc speed + s*BANDS,x
        sta low + s*BANDS,x
        bcs same
        lda high,x                      // over 256, or out at the left
        eor #1 << s
        sta high,x
        and #1 << s
        beq same
        lda #<343                       // in again at the right
        sta low + s*BANDS,x
same:   dex
        bpl star
    }
    rts
}

.const r = List()
.var v = 4711
.for (var i = 0; i < 400; i++) { .eval v = mod(v * 69069 + 12345, 65536); .eval r.add(floor(v / 16)) }
.const x0 = List()
.for (var i = 0; i < 72; i++) .eval x0.add(mod(r.get(i), 344))
.function kind(i) .return mod(r.get(i + 200), 4)        // 0 = near and fast
ys:    .fill BANDS, TOP + i*STEP
next:  .fill BANDS, i < BANDS - 1 ? TOP + (i + 1)*STEP - 4 : 249
low:   .fill 72, <x0.get(i)
high:  .for (var b = 0; b < BANDS; b++) { .var h = 0; .for (var s = 0; s < 8; s++) .if (x0.get(s*BANDS + b) > 255) .eval h = h | (1 << s); .byte h }
speed: .fill 72, List().add(4, 2, 1, 1).get(kind(i))
color: .fill 72, List().add(1, 15, 12, 11).get(kind(i))
shape: .fill 72, SHAPES/64 + mod(r.get(i + 100), 15)

* = SHAPES
.for (var k = 0; k < 15; k++) { .fill 63, i == (k + 3)*3 ? $80 : 0; .byte 0 }
