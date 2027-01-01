// Explained in tasks/bitstream.md: Read fields of 1 to 8 bits from packed data, with one byte of state.
BasicUpstart2(start)
//! run: cycles=7000000

.const bits = $fb               // bits not used yet, then a 1, then zeros

* = $0810
// Set `getbits.next` to the data, and call this first
openbits: {
    lda #$80
    sta bits
    rts
}

// Read the next bits, highest first. In: A = a single 1 bit that says how many:
// $80 = 1, $40 = 2, $20 = 3, $10 = 4, $08 = 5, $04 = 6, $02 = 7, $01 = 8. Out: A. X and Y are kept.
getbits: {
!:  asl bits
    bne ready
    pha                         // only the 1 was left: get a new byte
    lda next: $ffff
    inc next
    bne !+
    inc next+1
!:  rol                         // carry is 1 here: it becomes the new end mark
    sta bits
    pla
ready:
    rol
    bcc !--
    rts
}
getbits_end:

// ---- test: 200 fields of 1 to 8 random bits, packed by the assembler ----
.errorif getbits_end - getbits != 24, "size"
.var stream = ""
.var random = 12345
.const COUNT = 200
.const widths = List()
.const values = List()
.for (var i = 0; i < COUNT; i++) {
    .eval random = mod(random * 1103 + 12345, 65536)
    .var width = 1 + mod(floor(random / 256), 8)
    .eval random = mod(random * 1103 + 12345, 65536)
    .var value = mod(floor(random / 256), pow(2, width))
    .eval widths.add(width)
    .eval values.add(value)
    .for (var b = width - 1; b >= 0; b--) .eval stream = stream + mod(floor(value / pow(2, b)), 2)
}
.while (mod(stream.size(), 8) != 0) .eval stream = stream + "0"

* = $0fe0
data:   .fill stream.size() / 8, stream.substring(i * 8, i * 8 + 8).asNumber(2)
masks:  .fill COUNT, pow(2, 8 - widths.get(i))
wanted: .fill COUNT, values.get(i)

start:
    TestInit()
    lda #<data
    sta getbits.next
    lda #>data
    sta getbits.next+1
    jsr openbits
    ldy #0
!:  lda masks,y
    Timed(getbits)
    cmp wanted,y
    Equal()
    iny
    cpy #COUNT
    bne !-
    Cycles(12, 132)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
