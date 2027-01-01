// Explained in tasks/memory-clear.md: Fill any number of bytes, or a whole screen, with one value; bytes and cycles.
BasicUpstart2(start)
//! run: cycles=14000000

.const ptr = $fb                // address, low byte first

* = $0810
// Fill X:Y bytes (X = pages, Y = the rest) from ptr with A
fill: {
    sty rest
    ldy #0
    cpx #0
    beq last
page:
    sta (ptr),y
    iny
    bne page
    inc ptr+1
    dex
    bne page
last:
    ldy rest: #0
    beq done
!:  dey
    sta (ptr),y
    bne !-                      // STA does not change the flags from DEY
done:
    rts
}
fill_end:

// Fill the 1000 characters of a screen with A
screen: {
    ldx #250
!:  dex
    sta $0400,x
    sta $0400 + 250,x
    sta $0400 + 500,x
    sta $0400 + 750,x
    bne !-
    rts
}
screen_end:

// ---- test ----
.const area = $2000
.const n = $02
.const len = $03
.errorif fill_end - fill != 29, "size"
.errorif screen_end - screen != 18, "size"

start:
    TestInit()
    lda #0
    sta len
again:                          // lengths 0 to 1020, in steps of 4 pages / 256
    jsr clean
    lda #<area + 3
    sta ptr
    lda #>area
    sta ptr+1
    lda #0
    sta pages
    lda len
    asl
    rol pages
    asl
    rol pages
    tay
    ldx pages
    lda #$aa
    jsr fill
    lda #<area                  // 3 bytes before, len * 4 bytes, and the rest
    sta ptr
    lda #>area
    sta ptr+1
    ldy #0
    ldx #3
!:  lda (ptr),y
    cmp #$55
    Equal()
    jsr up
    dex
    bne !-
    ldx len
    beq after
!:  lda (ptr),y
    jsr up
    and (ptr),y
    jsr up
    and (ptr),y
    jsr up
    and (ptr),y
    jsr up
    cmp #$aa
    Equal()
    dex
    bne !-
after:
    lda (ptr),y
    cmp #$55
    Equal()
    inc len
    bne again

    ldx #0                      // 256 bytes: the numbers for the table
    stx ptr
    lda #>area
    sta ptr+1
    ldy #0
    ldx #1
    Timed(fill)
    Cycles(2839, 2839)
    lda #>area                  // 1000 bytes
    sta ptr+1
    ldx #3
    ldy #232
    Timed(fill)
    Cycles(11039, 11039)
    ldx #0                      // the screen: bytes 1000 to 1023 are kept
    lda #$55
!:  sta $0700,x
    inx
    bne !-
    lda #$20
    Timed(screen)
    Cycles(6251, 6251)
    ldx #250
!:  dex
    lda $0400,x
    and $0400 + 250,x
    and $0400 + 500,x
    and $0400 + 750,x
    cmp #$20
    Equal()
    cpx #0
    bne !-
    ldx #23
!:  lda $07e8,x
    cmp #$55
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
up: inc ptr
    bne !+
    inc ptr+1
!:  rts
clean:
    ldx #0
    lda #$55
!:  sta area,x
    sta area + $100,x
    sta area + $200,x
    sta area + $300,x
    sta area + $400,x
    inx
    bne !-
    rts
pages: .byte 0

#import "measure.asm"
