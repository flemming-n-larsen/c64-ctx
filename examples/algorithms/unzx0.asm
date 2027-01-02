// Explained in algorithms/packers.md: The unpacker for ZX0, for #import: jsr zx0.unzx0
#if STREAM                      // drive/stream.asm imports this once more, for data that comes from the disk
.filenamespace zx0_stream
#else
.filenamespace zx0
#endif

.const back = $f5               // how far back to copy from, as a negative number
.const bits = $f7               // bits still to read, with a 1 behind the last one
.const len  = $f8
.label from = $fb               // packed data
.label to   = $fd               // where it goes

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
#if STREAM
    jsr literals_from_disk      // drive/stream.asm: the data comes block by block
#else
    lda from
    ldx from+1
    jsr move
    sty from                    // Y and A: the place after the last byte read
    sta from+1
#endif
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
#if !STREAM
getbyte:                        // carry is kept
    ldy #0
    lda (from),y
    inc from
    bne !+
    inc from+1
!:  rts
#endif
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
