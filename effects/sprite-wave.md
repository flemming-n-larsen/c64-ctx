---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A scroller of 15 large sprite letters on a wave, with 8 hardware sprites."
keywords: [sprite scroller, sprite letters, wave scroller, sine scroller, multiplexer, big letters]
---

## facts
- Sprite letters move to any pixel, in front of or behind other graphics, and without drawing anything. Only positions and pointers change.
- Eight sprites side by side cover 192 pixels. A line of 320 pixels needs 14 letters, and one more that comes in on the right.
- **The wave makes it possible.** With one whole wave over 16 letters, no raster line meets more than 8 letters. A hardware sprite is used again further down. This is the multiplexer of [sprite-multiplexer.md](sprite-multiplexer.md).
- Every letter has 24 pixels, so the text needs a new letter on the left only every 24 pixels. Then the wave steps one letter too, so each letter keeps its height.
- The letters come from the character ROM, 3 times larger. 7 lines of a character become the 21 lines of a sprite.

## lookup
The distance in lines between letters that use the same hardware sprite, the worst of all 256 positions of the wave. At least 29 lines are needed.

| lines up and down from the middle | `STEP` 12 | 14 | 16 | 20 | 24 | 32 |
|---:|---:|---:|---:|---:|---:|---:|
| 40 | 25 | 32 | 40 | 34 | 25 | 40 |
| 48 | 30 | 39 | 48 | 41 | 30 | 48 |
| 64 | 40 | 52 | 64 | 55 | 40 | 64 |

| event | raster line (PAL) |
|---|---:|
| work for the next frame starts | 251 |
| first 8 letters are ready | 301–308 |

## pictures
| one moment | 46 frames later |
|---|---|
| ![Large letters in many colors on a wave](../images/sprite-wave-1.png) | ![The text has moved to the left](../images/sprite-wave-2.png) |

## examples
The program is complete.

```kickass
// Scroller of 15 sprites on a wave: 8 hardware sprites, used again further down.
BasicUpstart2(start)
//! run: cycles=9000000

.const COUNT = 15               // letters on the screen: 14 whole ones, and one that comes in
.const LAST  = 251              // below the picture
.const TOP   = 70               // y of the highest letter
.const WAVE  = 64               // the letters move so many lines up and down from the middle
.const STEP  = 16               // from letter to letter, 256 is a whole wave
.const LETTERS = $2000          // 64 sprites
.const from  = $f7
.const to    = $f9

* = $0810
start:
    sei
    lda #0
    sta $d020
    sta $d021
    sta $d010
    sta $d017
    sta $d01d
    sta $d01c
    jsr $e544                   // clear the screen
    lda #$33                    // character ROM visible
    sta $01
    jsr build
    lda #$37
    sta $01
    ldx #COUNT-1
!:  txa
    sta order,x
    dex
    bpl !-
    jsr move
    jsr sort
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #LAST
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
main:                           // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $4000,x
    jmp main

top:                            // below the picture: new positions, then the first 8 letters
    asl $d019
began:                          //! pal: line=251 hits>=100
                                //! picture: images/sprite-wave-1.png cycles=9000000
                                //! picture: images/sprite-wave-2.png cycles=9900000
    jsr move
    jsr sort
    lda #0
    sta next
    ldx #8
!:  stx left
    jsr place
    ldx left
    dex
    bne !-
ready:                          //! pal: line=301-308 hits>=100
    lda #$ff
    sta $d015
    lda #<more
    sta $0314
    lda #>more
    sta $0315
    jsr aim
    jmp $ea81

more:                           // one or more hardware sprites are free: use them again
    asl $d019
again:
    jsr place
    lda next
    cmp #COUNT
    beq all
    jsr aim
    bcc again                   // the next line is already here
    jmp $ea81
all:
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #LAST
    sta $d012
    asl $d019
    jmp $ea81

aim:                            // interrupt when the sprite 8 places earlier has ended
    ldy next
    ldx order-8,y
    lda objy,x
    clc
    adc #22                     // y + 21 is its last line
    sta $d012
    asl $d019                   // forget an interrupt from the old line
    sec
    sbc #1                      // carry clear: the line is already here
    cmp $d012
    rts

place:                          // letter order[next] goes to hardware sprite next & 7
    ldy next
    ldx order,y
    tya
    and #7
    tay
    lda letter,x
    sta $07f8,y
    lda color,x
    sta $d027,y
    lda $d010                   // bit 8 of x
    and without,y
    sta $d010
    lda objhigh,x
    beq !+
    lda $d010
    ora with,y
    sta $d010
!:  tya
    asl
    tay
    lda objy,x
    sta $d001,y
    lda objx,x
    sta $d000,y
    inc next
    rts

sort:                           // insertion sort; the order from the last frame is almost right
    ldx #1
outer:
    stx left
    lda order,x
    sta hold
    tay
    lda objy,y
    sta key
inner:
    ldy order-1,x
    lda key
    cmp objy,y
    bcs insert
    tya
    sta order,x
    dex
    bne inner
insert:
    lda hold
    sta order,x
    ldx left
    inx
    cpx #COUNT
    bne outer
    rts

move:
    inc phase                   // the wave
    lda fine                    // the text: 2 pixels to the left
    sec
    sbc #2
    bne !+
    inc first                   // after 24 pixels: next letter of the text
    lda phase                   // each letter keeps its own height
    clc
    adc #STEP
    sta phase
    lda #24
!:  sta fine
    sta x_low
    lda #0
    sta x_high
    lda phase
    sta hold
    ldx #0
!:  ldy hold
    lda sine,y
    sta objy,x
    tya
    clc
    adc #STEP
    sta hold
    lda x_high
    sta objhigh,x
    lda x_low
    sta objx,x
    clc                         // the next letter is 24 pixels to the right
    adc #24
    sta x_low
    bcc next_letter
    inc x_high
next_letter:
    txa
    clc
    adc first
    tay
    lda message,y
    ora #LETTERS/64
    sta letter,x
    tya                         // the color follows the letter too
    and #15
    tay
    lda rainbow,y
    sta color,x
    inx
    cpx #COUNT
    bne !-
    rts

build:                          // 64 letters of the character ROM, 3 times larger: 24 x 21
    lda #<$d000
    sta from
    lda #>$d000
    sta from+1
    lda #<LETTERS
    sta to
    lda #>LETTERS
    sta to+1
    lda #64
    sta left
one:
    ldy #0                      // line in the letter
    ldx #0                      // byte in the sprite
line:
    lda (from),y
    sty hold
    sta key
    stx next
    ldx #8                      // each bit becomes 3 bits
bit:
    asl key
    php
    rol wide+2
    rol wide+1
    rol wide
    plp
    php
    rol wide+2
    rol wide+1
    rol wide
    plp
    rol wide+2
    rol wide+1
    rol wide
    dex
    bne bit
    ldy next
    ldx #3                      // and each line becomes 3 lines
copy:
    .for (var i = 0; i < 3; i++) {
        lda wide+i
        sta (to),y
        iny
    }
    dex
    bne copy
    tya
    tax
    ldy hold
    iny
    cpy #7
    bne line
    lda from
    clc
    adc #8
    sta from
    bcc !+
    inc from+1
!:  lda to
    clc
    adc #64
    sta to
    bcc !+
    inc to+1
!:  dec left
    bne one
    rts

next:    .byte 0
left:    .byte 0
hold:    .byte 0
key:     .byte 0
phase:   .byte 0
fine:    .byte 24
first:   .byte 0
x_low:   .byte 0
x_high:  .byte 0
wide:    .byte 0, 0, 0
with:    .fill 8, 1 << i
without: .fill 8, $ff - (1 << i)
rainbow: .byte 2, 8, 10, 7, 1, 7, 10, 8, 2, 6, 14, 3, 1, 3, 14, 6
color:   .fill COUNT, 0
objx:    .fill COUNT, 0
objhigh: .fill COUNT, 0
objy:    .fill COUNT, 0
letter:  .fill COUNT, 0
order:   .fill COUNT, 0
    .align $100
sine:    .fill 256, round(TOP + WAVE + WAVE*sin(toRadians(i*360/256)))
    .encoding "screencode_upper"
message:                        // 256 characters, so the index starts again by itself
    .for (var i = 0; i < 4; i++) .text "FIFTEEN LETTERS, EIGHT HARDWARE SPRITES, ONE WAVE ... C64 ...   "
```

## constraints
- A flat wave does not work: with 8 letters or more on one line, letters disappear. Check a new wave with the table first.
- X needs 9 bits. `$D010` is shared by all sprites, so each change MUST keep the other 7 bits.
- The message is 256 characters long here, so its index starts again by itself.
- All 8 hardware sprites are in use on the height of the wave.
- Each letter has one color, or three in multicolor with 12 dots across.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that places the letters of the character ROM: 0 wrong pixels of 64,000 in 8 moments. The test does not repeat this, because the picture changes every frame.
- The table of distances was calculated for all 256 positions of the wave, with the same sine and 15 letters.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts two lines earlier.

## links
- how the sprites are shared: [sprite-multiplexer.md](sprite-multiplexer.md)
- a wave of ordinary characters: [dycp.md](dycp.md)
- sprites on sine paths: [dysp.md](dysp.md)
- a plain text scroller: [scrolltext.md](scrolltext.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
