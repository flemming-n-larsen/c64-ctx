// Explained in drive/load-unpack.md: Load a file packed with ZX0 and unpack it while it comes, for #import.
// The packed file is never in memory: one buffer of 254 bytes is enough
#importonce
#import "loader.asm"
#define STREAM
#import "../algorithms/unzx0.asm"
#undef STREAM

.label BUFFER = $0200           // free when the KERNAL is switched off
.namespace zx0_stream {
.label next = $fb               // the next byte in the buffer. The loader has its "to" in the same place,
.label last = $fc               // but only while the buffer is empty
}

// Load the file with the name or the place at X/Y, as loader.load does, and unpack it to "target".
// Out: carry set = not found, not readable, or not complete. zx0_stream.to = the place after the last byte
stream: {
load:
    jsr loader.open
    tsx                         // an error ends everything from deep inside the unpacker
    stx stack
    lda target
    sta zx0_stream.to
    lda target+1
    sta zx0_stream.to+1
    jsr more
    lda #2                      // the first two bytes are the address of the packed file
    sta zx0_stream.next
    jsr zx0_stream.unzx0
!:  jsr block                   // the drive still has to say that this was all
    bcc !-
    cmp #255
    rts
block:
    lda #<BUFFER
    sta loader.to
    lda #>BUFFER
    sta loader.to+1
    jmp loader.next_block
more:                           // the next block into the buffer
    jsr block
    bcs broken
    lda loader.next_block.count
    sta zx0_stream.last
    lda #0
    sta zx0_stream.next
    rts
broken:
    ldx stack: #0
    txs
    rts                         // carry set
target: .word 0
}

.namespace zx0_stream {
getbyte:                        // as in unzx0.asm: keeps carry and X
    lda next
    eor last
    beq empty
    ldy next
    lda BUFFER,y
    inc next
    rts
empty:
    php
    txa
    pha
    jsr stream.more
    pla
    tax
    plp
    jmp getbyte
literals_from_disk: {           // copy len bytes from the buffer to "to"
    lda len
    beq !+
    inc len+1
!:  ldy #0
    ldx next
loop:
    cpx last
    beq empty
copy:
    lda BUFFER,x
    sta (to),y
    inx
    iny
    beq page
back:
    dec len
    bne loop
    dec len+1
    bne loop
    stx next
    tya
    clc
    adc to
    sta to
    bcc !+
    inc to+1
!:  rts
page:
    inc to+1
    bne back
empty:
    tya
    pha
    jsr stream.more
    pla
    tay
    ldx next
    jmp copy
}
}
