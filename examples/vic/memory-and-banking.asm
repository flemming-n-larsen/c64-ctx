// Explained in vic/memory-and-banking.md: VIC-II banks, $DD00 and $D018 values with a tested formula, and where character ROM is seen.
// The four banks of the VIC-II, one band each, all with the same $D018.
BasicUpstart2(start)
//! run: cycles=15000000

.const SCREEN = $0400           // inside the bank
.const CHARS  = $1000           // inside the bank

.function bank(address)  { .return (address >> 14) ^ 3 }    // for $DD00, bits 0 and 1
.function d018(screen, graphics) {
    .return ((screen & $3fff) / $400) << 4 | ((graphics & $3fff) / $800) << 1
}

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$34                    // RAM everywhere
    sta $01
    ldx #0
copy:
    txa
    and #$3f
    .for (var b = 0; b < 4; b++) {              // the same text in all banks
        .for (var p = 0; p < 4; p++) sta b*$4000 + SCREEN + p*$100,x
    }
    lda stripes,x
    .for (var b = 1; b < 4; b++) {              // stripes at $1000 in banks 1, 2 and 3
        sta b*$4000 + CHARS,x
        sta b*$4000 + CHARS + $100,x
    }
    inx
    bne copy
    lda #$37
    sta $01
    ldx #0
    lda #1
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    lda #d018(SCREEN, CHARS)
    sta $d018

frame:
    ldx #3
next:
    lda colors,x
    sta color
    lda $dd00                   // bits 2-7 belong to the serial bus
    and #$fc
    ora banks,x
    tay
    lda lines,x
!:  cmp $d012
    bne !-
    .fill 25, NOP               // to the border at the right
    sty $dd00
    lda color: #0
    sta $d021
    dex
    bpl next
finished:                       //! pal: line=195 hits>=500
                                //! image: pal=1e8c9fb730a25a5c
                                //! picture: images/vic-banks.png
    jmp frame

lines:  .byte 194, 146, 98, 20  // the line above each band
banks:  .byte bank($c000), bank($8000), bank($4000), bank($0000)
colors: .byte 0, 11, 2, 6
stripes: .fill 256, (i & 4) == 0 ? $f0 : $0f
