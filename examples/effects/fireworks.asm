// Explained in effects/fireworks.md: Fireworks from the BASIC screen. A letter becomes a sprite with the same pixels,
// flies away in a curve, bursts in colors and is gone. The screen and the black come from basic-copy.asm
#define FIREWORKS
//! run: cycles=40000000

.const SLOTS   = 8              // one sprite for each letter in the air
.const GRAVITY = $40            // 1/256 pixel per frame, faster in every frame
.const JUMP    = -$0280         // the speed at the start: up
.const FRAMES  = 8              // pictures of the burst, two frames each
#import "basic-copy.asm"

.const SPRITES = $5000          // a block for the letter of each slot, and after them the burst
.const LETTER  = (SPRITES - $4000)/64
.const BURST   = LETTER + SLOTS

// ---- 1: fireworks. Once per frame, below the last row ----
fall:
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
same:                           //! picture: images/fireworks-1.png cycles=4900000
                                //! picture: images/fireworks-2.png cycles=6000000
    lda wait
    beq !+
    dec wait
    bne to_end
    jsr sprites                 // before the first letter
to_end:
    jmp end
!:  lda #0
    sta busy
    ldx #SLOTS - 1
slot:
    lda state,x                 // 0 = free, 1 = it flies, 2 and more = it bursts
    beq free
    inc busy
    cmp #1
    beq flies
    jsr burst
    jmp next
flies:
    jsr fly
    jmp next
free:
    lda letters
    ora letters+1
    beq next
    dec pause                   // not all at once
    bne next
    lda #2
    sta pause
    inc busy
    jsr launch
next:
    dex
    bpl slot
    jsr beam
    lda busy
    bne !+
    lda #REST                   // the last one is gone
    sta wait
    lda closed
    inc closed
    cmp #1
    bne !+
    jsr close
!:  jmp end

sprites:
    lda #0                      // nobody sees them yet
    sta $d015
    sta $d010
    sta $d017
    sta $d01d
    sta $d01b
    sta $d01c
    ldx #0
    txa
!:  .for (var i = 0; i < SLOTS*64; i += 256) sta SPRITES + i,x
    inx
    bne !-
    rts

// The letter goes from the bitmap to a sprite in the same place, in the same color. This change cannot be seen
launch: {
    jsr pick
    txa                         // sprite blocks: 64 bytes for each slot
    lsr
    lsr
    ora #>SPRITES
    sta to+1
    txa
    and #3
    lsr
    ror
    ror
    sta to
    ldy pick.y
    lda column,x
    asl
    asl
    asl
    php
    clc
    adc line_low,y
    sta p
    lda line_high,y
    adc #0
    plp
    adc #0
    sta p+1
    ldy #0
!:  lda (q),y
    sta to: $ffff               // one byte in each line of the sprite
    eor (p),y
    sta (p),y                   // and away from the bitmap
    lda to
    clc
    adc #3
    sta to
    iny
    cpy #8
    bne !-
    ldy pick.y                  // the color is in the high half of the cell
    lda row_low,y
    sta p
    lda row_high,y
    sta p+1
    ldy column,x
    lda (p),y
    lsr
    lsr
    lsr
    lsr
    sta $d027,x
    tya                         // x = 24 + 8 * column
    asl
    asl
    asl
    sta x_pixel,x
    lda #0
    rol
    sta x_high,x
    lda x_pixel,x
    clc
    adc #24
    sta x_pixel,x
    bcc !+
    inc x_high,x
!:  lda pick.y                  // y = 50 + 8 * row
    asl
    asl
    asl
    adc #50
    sta y_pixel,x
    lda #0
    sta x_low,x
    sta y_low,x
    lda #<JUMP
    sta up_low,x
    lda #>JUMP
    sta up_high,x
    jsr random                  // to the middle, up to two pixels per frame
    sta side_low,x
    lda seed+1
    and #1
    sta side_high,x
    cpy #20
    bcc !+
    lda side_low,x
    eor #$ff
    sta side_low,x
    lda side_high,x
    eor #$ff
    sta side_high,x
!:  jsr random                  // it bursts after 22 to 37 frames
    and #15
    adc #22
    sta time,x
    lda seed+1                  // and has one of four rows of colors
    and #%00011000
    sta hue,x
    lda #1
    sta state,x
    txa
    clc
    adc #LETTER
    sta COLORS + $3f8,x
    lda bit,x                   // normal size again
    eor #$ff
    pha
    and $d017
    sta $d017
    pla
    and $d01d
    sta $d01d
    jsr show
    lda $d015
    ora bit,x
    sta $d015
    rts
}

// One step through the air
fly: {
    clc
    lda up_low,x
    adc #GRAVITY
    sta up_low,x
    bcc !+
    inc up_high,x
!:  clc
    adc y_low,x
    sta y_low,x
    lda y_pixel,x
    adc up_high,x
    sta y_pixel,x
    clc
    lda x_low,x
    adc side_low,x
    sta x_low,x
    lda x_pixel,x
    adc side_high,x
    sta x_pixel,x
    lda side_high,x             // the sign goes to the high byte too
    and #$80
    beq !+
    lda #$ff
!:  adc x_high,x
    sta x_high,x
    dec time,x
    beq bursts
    lda y_pixel,x               // not below the screen
    cmp #215
    bcc show
    cmp #240
    bcs show                    // this is above it
bursts:
    lda x_pixel,x               // the burst is 48 x 42 pixels, with its middle on the letter
    sec
    sbc #20
    sta x_pixel,x
    bcs !+
    dec x_high,x
!:  lda y_pixel,x
    sec
    sbc #17
    sta y_pixel,x
    lda $d017
    ora bit,x
    sta $d017
    lda $d01d
    ora bit,x
    sta $d01d
    lda #2
    sta state,x
    bne burst.draw
}
show: {                         // where the sprite is
    txa
    asl
    tay
    lda x_pixel,x
    sta $d000,y
    lda y_pixel,x
    sta $d001,y
    lda x_high,x
    lsr
    lda $d010
    ora bit,x
    bcs !+
    eor bit,x
!:  sta $d010
    rts
}

// The pictures of the burst. Out: state 0 after the last one
burst: {
    inc state,x
draw:
    lda state,x                 // from 2 on, two frames for each picture
    lsr
    sec
    sbc #1
    cmp #FRAMES
    bcs over
    pha
    clc
    adc #BURST
    sta COLORS + $3f8,x
    pla
    ora hue,x
    tay
    lda colors,y
    sta $d027,x
    jmp show
over:
    lda #0
    sta state,x
    lda bit,x
    eor #$ff
    and $d015
    sta $d015
    rts
}

gone:                           //! pal: line=120 hits>=1
    jmp begin                   // the test was right: no letter is left

bit:       .fill 8, 1 << i
state:     .fill SLOTS, 0
time:      .fill SLOTS, 0
hue:       .fill SLOTS, 0
x_low:     .fill SLOTS, 0       // 1/256 pixel
x_pixel:   .fill SLOTS, 0
x_high:    .fill SLOTS, 0
y_low:     .fill SLOTS, 0
y_pixel:   .fill SLOTS, 0
side_low:  .fill SLOTS, 0       // the speed
side_high: .fill SLOTS, 0
up_low:    .fill SLOTS, 0
up_high:   .fill SLOTS, 0
pause:     .byte 1
row_low:   .fill 25, <(COLORS + i*40)
row_high:  .fill 25, >(COLORS + i*40)
colors:    .byte 1, 1, 7, 7, 10, 8, 2, 9        // from white to dark
           .byte 1, 1, 13, 13, 5, 5, 11, 11
           .byte 1, 1, 3, 3, 14, 14, 6, 6
           .byte 1, 1, 15, 10, 10, 4, 4, 11

// ---- the burst: 16 rays that grow, sink and get thin ----
* = SPRITES + SLOTS*64 "burst"
.for (var f = 0; f < FRAMES; f++) {
    .var dots = List()
    .for (var i = 0; i < 64; i++) .eval dots.add(0)
    .for (var k = 0; k < 16; k++) {
        .for (var n = 0; n < 3; n++) {          // three dots on each ray
            .var far = (1 - pow(1 - (f + 1)/FRAMES, 2))*(mod(k, 2) == 0 ? 11 : 8) - n*1.6
            .var dx = round(11.5 + far*cos(toRadians(k*22.5)))
            .var dy = round(9.5 + far*sin(toRadians(k*22.5))*0.85 + f*f/32)
            .if (far > 0 && n < 4 - f/2 && mod(k*5 + n*3 + f, 8) >= f - 2 && dx >= 0 && dx < 24 && dy >= 0 && dy < 21) {
                .var at = dy*3 + floor(dx/8)
                .eval dots.set(at, dots.get(at) | (128 >> mod(dx, 8)))
            }
        }
    }
    .fill 64, dots.get(i)
}
