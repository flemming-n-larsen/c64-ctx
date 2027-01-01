// Explained in algorithms/packers.md: A short unpacker for ZX0, the packer that gives nearly the smallest files.
BasicUpstart2(start)
//! run: cycles=7000000


* = $0810
#import "unzx0.asm"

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
.errorif zx0.unzx0_end - zx0.unzx0 != 207, "size"
start:
    TestInit()
    ldx #0                      // something else there before
    lda #$a5
!:  .for (var i = 0; i < 4; i++) sta target + i * $100,x
    inx
    bne !-
    lda #<packed
    sta zx0.from
    lda #>packed
    sta zx0.from+1
    lda #<target
    sta zx0.to
    lda #>target
    sta zx0.to+1
    Timed(zx0.unzx0)
    Cycles(28135, 28135)
    lda zx0.from                // all packed bytes read?
    cmp #<packed_end
    Equal()
    lda zx0.from+1
    cmp #>packed_end
    Equal()
    lda zx0.to                  // and 1000 bytes written?
    cmp #<target + data.size()
    Equal()
    lda zx0.to+1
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
