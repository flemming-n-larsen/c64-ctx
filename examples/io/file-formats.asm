// Explained in io/file-formats.md: A program that checks itself. The P00, T64 and TAP beside it were made from it with file-formats.py.
BasicUpstart2(start)
//! run: cycles=35000000
//! also: file-formats.p00 file-formats.t64 file-formats.tap

.const bytes = List()           // 256 different bytes, in a scattered order
.for (var i = 0; i < 256; i++) .eval bytes.add(mod(i * 109 + 41, 256) ^ (i >> 3))

start:
    sei
    ldx #0                      // a sum in which the place of each byte counts too

!:  clc
    lda part
    adc data,x
    sta part
    bcc *+5
    inc part + 1
    clc
    lda total
    adc part
    sta total
    lda total + 1
    adc part + 1
    sta total + 1
    inx
    bne !-
    lda total
    cmp #<SUM
    bne wrong
    lda total + 1
    cmp #>SUM
    bne wrong
    lda $2d                     // LOAD leaves the address behind the last byte here
    cmp #<end
    bne wrong
    lda $2e
    cmp #>end
    bne wrong
    lda #5                      // green: everything is right
    sta $d020
wait:
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=100 hits>=100
    jmp wait
wrong:
    lda #2
    sta $d020
    jmp *
part:  .word 0
total: .word 0
data:  .fill 256, bytes.get(i)
end:
.var weighted = 0
.for (var i = 0; i < 256; i++) .eval weighted = weighted + bytes.get(i) * (256 - i)
.label SUM = weighted & $ffff
