// Explained in algorithms/packers.md: A short unpacker for ZX0, the packer that gives nearly the smallest files.
BasicUpstart2(start)
//! run: cycles=7000000

.const back = $f5               // how far back to copy from, as a negative number
.const bits = $f7               // bits still to read, with a 1 behind the last one
.const len  = $f8
.const from = $fb               // packed data
.const to   = $fd               // where it goes

* = $0810
// Unpack data of ZX0 version 2. In: from = packed data, to = where it goes.
// Out: from and to = the places after the last byte. Changes A, X, Y
unzx0: {
    lda #$80                    // no bits left
    sta bits
    lda #$ff                    // the first distance is 1
    sta back
    sta back+1
literals:
    jsr number
    lda from
    ldx from+1
    jsr move
    sty from                    // Y and A: the place after the last byte read
    sta from+1
    jsr getbit
    bcs newback
    jsr number                  // once more the same distance
copy:
    lda to                      // from = to - distance
    clc
    adc back
    pha
    lda to+1
    adc back+1
    tax
    pla
    jsr move
    jsr getbit
    bcc literals
newback:
    lda #$fe                    // the distance is stored as its opposite, negative
    jsr number.begin
    ldx len
    inx
    beq done                    // 256 = the end
    txa
    ror                         // carry was set
    sta back+1
    jsr getbyte
    ror                         // its last bit is the first one of the length
    sta back
    lda #0
    sta len+1
    lda #1
    bcs !+
    jsr number.more
!:  sta len
    inc len                     // the length of a copy is at least 2
    bne copy
    inc len+1
    bne copy
done:
    rts
}
// Read a number of 1 or more into len. Bits come in pairs: 1 = the end, 0 = one more bit follows
number: {
    lda #1
begin:
    ldy #0
    sty len+1
next:
    asl bits
    bne !+
    jsr refill
!:  bcs end
more:
    asl bits
    bne !+
    jsr refill
!:  rol                         // A = the low byte
    rol len+1
    bcc next                    // always
end:
    sta len
    rts
}
getbit:                         // out: carry
    asl bits
    beq refill
    rts
refill:                         // A is kept
    tax
    jsr getbyte
    rol                         // carry was set: it marks the end of the eight bits
    sta bits
    txa
    rts
getbyte:                        // carry is kept
    ldy #0
    lda (from),y
    inc from
    bne !+
    inc from+1
!:  rts
// Copy len bytes from A/X to to, the first one first. Out: Y/A = the place after the last byte read
move: {
    sta source
    stx source+1
    ldy #0
    ldx len
    beq loop
    inc len+1
loop:
    lda source: $ffff,y
    sta (to),y
    iny
    beq page
back:
    dex
    bne loop
    dec len+1
    bne loop
    tya
    clc
    adc to
    sta to
    bcc !+
    inc to+1
!:  tya
    clc
    adc source
    tay
    lda source+1
    adc #0
    rts
page:
    inc source+1
    inc to+1
    bne back
}
unzx0_end:

// ---- test ----
.function Level() {             // 25 rows of 40 tiles: sky, hills, platforms, ground
    .var l = List()
    .for (var y = 0; y < 25; y++) .for (var x = 0; x < 40; x++) {
        .var t = 0
        .if (y > 17 + 3 * sin(x / 5)) .eval t = 1
        .if (y == 12 && mod(x, 13) > 7) .eval t = 2 + mod(x, 2)
        .if (y >= 22) .eval t = 4 + mod(x, 2) + 2 * mod(y, 2)
        .eval l.add(t)
    }
    .return l
}
.const data = Level()
.const target = $7000
.errorif unzx0_end - unzx0 != 207, "size"
start:
    TestInit()
    ldx #0                      // something else there before
    lda #$a5
!:  .for (var i = 0; i < 4; i++) sta target + i * $100,x
    inx
    bne !-
    lda #<packed
    sta from
    lda #>packed
    sta from+1
    lda #<target
    sta to
    lda #>target
    sta to+1
    Timed(unzx0)
    Cycles(28135, 28135)
    lda from                    // all packed bytes read?
    cmp #<packed_end
    Equal()
    lda from+1
    cmp #>packed_end
    Equal()
    lda to                      // and 1000 bytes written?
    cmp #<target + data.size()
    Equal()
    lda to+1
    cmp #>target + data.size()
    Equal()
    ldx #0
!:  .for (var i = 0; i < 4; i++) {
        lda target + i * 250,x
        cmp wanted + i * 250,x
        Equal()
    }
    inx
    cpx #250
    bne !-
    lda target + data.size()    // not one byte too many
    cmp #$a5
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

* = $3000                       // fixed, so that the cycles stay the same
packed:                         // the level, packed with zx0 2.2
    .byte $95, $00, $05, $63, $02, $03, $bd, $fc, $e4, $a0, $03, $f1, $cc, $f0, $fe, $16
    .byte $97, $01, $81, $b4, $7d, $ac, $5f, $c4, $e1, $ac, $7f, $ed, $b2, $5e, $ac, $47
    .byte $fc, $ec, $b4, $5f, $c0, $7e, $f5, $fc, $14, $62, $04, $05, $05, $22, $06, $07
    .byte $05, $38, $60, $57, $55, $55, $80
packed_end:
wanted:
    .fill data.size(), data.get(i)

#import "measure.asm"
