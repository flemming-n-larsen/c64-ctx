// Explained in game/positions.md: Keep positions as tile and place in the tile: collision lookup in 26 cycles, sprite X in 73.
BasicUpstart2(start)
//! run: cycles=9000000

// A position is two bytes. High byte: the tile, 32 pixels wide.
// Low byte: 5 bits for the pixel inside the tile, and 3 bits for eighths of a pixel.
.const px = $f7
.const py = $f9
.const speed = $fb              // with sign, in eighths of a pixel
.const at = $fd
.const camera = $02             // the left edge of the screen, in the same form
.const MAPWIDTH = 40
.const MAPHEIGHT = 24

* = $0810
// A = the tile at px, py
tileat: {
    ldx py+1
    lda rowlow,x
    sta at
    lda rowhigh,x
    sta at+1
    ldy px+1
    lda (at),y
    rts
}
tileat_end:

// px = px + speed
move: {
    ldx #0                      // the high byte of the speed
    lda speed
    bpl !+
    dex
!:  clc
    adc px
    sta px
    txa
    adc px+1
    sta px+1
    rts
}
move_end:

// The X of a sprite for an object at px: A = low byte, carry = bit 8.
// Y = 0 when it is outside the screen and must be switched off.
spritex: {
    lda px
    sec
    sbc camera
    tay
    lda px+1
    sbc camera+1
    tax
    tya
    clc
    adc #<(24 * 8)              // the left edge of the screen is X = 24
    tay
    txa
    adc #>(24 * 8)
    cmp #>(344 * 8)
    bcc visible
    bne outside
    cpy #<(344 * 8)             // the right border begins at 344
    bcs outside
visible:
    sta at+1
    tya
    lsr at+1
    ror
    lsr at+1
    ror
    lsr at+1                    // bit 8 of X is left in at+1 now
    ror
    lsr at+1
    ldy #1
    rts
outside:
    ldy #0
    rts
}
spritex_end:

rowlow:  .fill MAPHEIGHT, <(map + i * MAPWIDTH)
rowhigh: .fill MAPHEIGHT, >(map + i * MAPWIDTH)
map:     .fill MAPWIDTH * MAPHEIGHT, mod(i * 7 + floor(i / MAPWIDTH) * 3, 251)

// ---- test ----
.errorif tileat_end - tileat != 17, "size"
.errorif move_end - move != 18, "size"
.errorif spritex_end - spritex != 49, "size"
.const n = $04
.const want = $05               // two bytes
start:
    TestInit()
    lda #0                      // every tile, against a pointer that walks through the map
    sta py+1
    lda #<map
    sta walk
    lda #>map
    sta walk+1
rows:
    lda #0
    sta px+1
columns:
    Timed(tileat)
    cmp walk: $ffff
    Equal()
    inc walk
    bne !+
    inc walk+1
!:  inc px+1
    lda px+1
    cmp #MAPWIDTH
    bne columns
    inc py+1
    lda py+1
    cmp #MAPHEIGHT
    bne rows
    Cycles(25, 26)

    lda #0                      // every speed from 20 places
    sta n
speeds:
    .for (var k = 0; k < 20; k++) {
        lda #<(k * 311 + 200)
        sta px
        lda #>(k * 311 + 200)
        sta px+1
        ldx n
        stx speed
        Timed(move)
        lda n                   // the same without a sign: (place - 128) + (speed + 128)
        eor #$80
        clc
        adc #<(k * 311 + 200 - 128)
        php
        cmp px
        Equal()
        plp
        lda #>(k * 311 + 200 - 128)
        adc #0
        cmp px+1
        Equal()
    }
    inc n
    beq !+
    jmp speeds
!:  Cycles(24, 25)

    lda #<$0543                 // 4096 places around the screen, every eighth of a pixel
    sta camera
    lda #>$0543
    sta camera+1
    lda #<($0543 - 400)
    sta px
    lda #>($0543 - 400)
    sta px+1
    lda #<(-400 + 24 * 8)       // want = eighths from X = 0
    sta want
    lda #>(-400 + 24 * 8)
    sta want+1
places:
    Timed(spritex)
    sta gotlow
    lda #0
    rol
    sta gothigh
    lda want+1                  // outside: below 0, or 344 * 8 and more
    cmp #>(344 * 8)
    bcc in
    bne out
    lda want
    cmp #<(344 * 8)
    bcc in
out:
    cpy #0
    Equal()
    beq more
in:
    cpy #1
    Equal()
    ldx want                    // the same from tables: want / 8
    ldy want+1
    lda eighth,x
    clc
    adc times32,y
    cmp gotlow: #0
    Equal()
    lda #0
    cpy #8
    rol
    cmp gothigh: #0
    Equal()
more:
    inc px
    bne !+
    inc px+1
!:  inc want
    bne !+
    inc want+1
!:  lda want+1
    cmp #>3888
    bne places
    lda want
    cmp #<3888
    bne places
    Cycles(39, 73)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
.align $100
eighth:  .fill 256, i >> 3
times32: .fill 16, <(i * 32)

#import "measure.asm"
