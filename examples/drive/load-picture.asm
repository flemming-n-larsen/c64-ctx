// Explained in drive/load-picture.md: Load a packed Koala picture and show it on one frame, while sprites and music go on.
BasicUpstart2(start)
//! run: cycles=40000000
//! disk: empty

.const PACKED  = $8000          // the packed file is loaded here, and its first two bytes say so
.const COLORS  = $5800          // the unpacked picture, all in VIC bank 1: 1000 bytes for $D800,
.const BACK    = COLORS + 1000  // the color of the background,
.const SCREEN2 = $5c00          // the screen
.const BITMAP  = $6000          // and the bitmap
.const END     = BITMAP + 8000
.const BALL    = $0340          // the sprite, and the same one in bank 1
.const BALL2   = $4000 + BALL
.const SCREEN  = $0400
.const ROW     = 12             // the line of text
.const LEFT    = 11
.const WIDTH   = 18
.const START   = 115            // the copy of the colors starts here, and stays behind the beam

* = $0810
#import "loader.asm"
#import "../algorithms/unzx0.asm"

// ---- the main program ----
start:
    jsr save_picture            // only here: the test begins with an empty disk
    jsr detect
    jsr loader.install          // the last time that we need the KERNAL
    jsr setup                   // from now on the interrupt runs the effect and the music
    ldx #<name
    ldy #>name
    jsr loader.load
loaded:
    bcs *                       // not found, or not readable
    jsr test_loaded
    lda #<PACKED
    sta zx0.from
    lda #>PACKED
    sta zx0.from+1
    lda #<COLORS
    sta zx0.to
    lda #>COLORS
    sta zx0.to+1
    jsr zx0.unzx0
    ldx #7                      // the sprites on the new screen
    lda #BALL/64
!:  sta SCREEN2 + $3f8,x
    dex
    bpl !-
    jsr test_unpacked
    jsr copy_colors
    jmp test

// ---- once per frame, below the picture ----
irq: {                          //! picture: images/load-picture-1.png cycles=13700000
                                //! picture: images/load-picture-2.png cycles=19000000
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
    inc frames
    bne !+
    inc frames+1
!:  lda ready
    beq !+
    jsr show
!:  jsr music
    jsr balls
    lda part
    bne !+
    jsr light
!:  pla
    tay
    pla
    tax
    pla
    rti
}
show: {                         // bank and registers, in the first lines below the picture
    lda $d012
    sta line_registers          // for the test
    lda BACK
    sta $d021
    lda #%00111101              // VIC bank 1
    sta $dd02
    lda #$78                    // screen at $5C00, bitmap at $6000
    sta $d018
    lda #$18                    // multicolor
    sta $d016
    lda #$3b                    // bitmap
    sta $d011
    inc part
    lda #0
    sta ready
    rts
}
// There is only one color memory, so it is copied behind the beam: each row after the beam has drawn it for the
// last time in the old picture, and before the beam comes back to it in the new one. The interrupt goes on meanwhile
copy_colors: {
!:  lda $d012
    sec
    sbc #START
    cmp #16                     // a few lines later will do: a long interrupt can hide the first ones
    bcs !-
    inc ready                   // the interrupt on line 251 shows the picture
    .for (var block = 0; block < 5; block++) {
        ldx #39
!:      .for (var row = 0; row < 5; row++) {
            lda COLORS + (block*5 + row)*40,x
            sta $d800 + (block*5 + row)*40,x
        }
        dex
        bpl !-
        lda $d012
        sta line_block + block  // for the test
    }
    rts
}
ready:  .byte 0
part:   .byte 0                 // 0 = text, 1 = picture
frames: .word 0
.encoding "petscii_upper"
name:   .text "PICTURE"
        .fill 9, $a0

// ---- the effect: eight balls on a wave, and a light that runs over the text ----
balls: {
    lda frames
    asl
    sta angle
    ldx #14
!:  ldy angle
    lda wave,y
    sta $d001,x
    lda place,x
    sta $d000,x
    tya
    clc
    adc #20
    sta angle
    dex
    dex
    bpl !-
    rts
angle: .byte 0
place: .fill 16, 60 + (i >> 1)*27
}
light: {
    lda frames
    lsr
    and #31
    sta from
    ldx #WIDTH - 1
!:  txa
    sec
    sbc from: #0
    clc
    adc #2
    ldy #LIGHT_BLUE
    cmp #5
    bcs dark
    ldy #WHITE
dark:
    tya
    sta $d800 + ROW*40 + LEFT,x
    dex
    bpl !-
    rts
}
music: {                        // a bass, and chords as fast notes
    dec wait
    bpl chord
    lda #5                      // a new step every 6 frames
    sta wait
    inc step
    lda step
    lsr
    bcs chord
    and #1                      // every second bass note is an octave higher
    tax
    lda step
    lsr
    lsr
    lsr
    lsr
    and #3
    sta harmony
    tay
    lda bass,y
    clc
    adc octave,x
    tay
    lda freq_low,y
    sta $d400
    lda freq_high,y
    sta $d401
    lda #$40
    sta $d404
    lda #$41
    sta $d404
chord:
    ldx turn                    // notes 0, 1, 2 of the chord in turn
    inx
    cpx #3
    bne !+
    ldx #0
!:  stx turn
    lda harmony
    asl
    asl
    adc turn
    tax
    ldy chords,x
    lda freq_low,y
    sta $d407
    lda freq_high,y
    sta $d408
    rts
wait:    .byte 0
step:    .byte 255
harmony: .byte 0
turn:    .byte 0
octave:  .byte 0, 12
bass:    .byte 9, 5, 0, 7       // A, F, C, G
chords:  .byte 33,36,40,0, 33,36,41,0, 31,36,40,0, 31,35,38,0
freq_low:  .fill 48, <round(440*pow(2, (i - 33)/12)*16777216/985248)
freq_high: .fill 48, >round(440*pow(2, (i - 33)/12)*16777216/985248)
sid:     .byte 0,0, 0,8, $41, $09,$00,  0,0, 0,4, $41, $00,$60,  0,0, 0,0, 0, 0,0,  0,0, 0, 15
}

detect: {                       // the last line has the number 311 on PAL and 262 on NTSC
    ldx #0
!:  bit $d011                   // wait for line 256
    bpl !-
!:  cpx $d012                   // the highest low byte until the next frame
    bcs !+
    ldx $d012
!:  bit $d011
    bmi !--
    cpx #$30
    bcs !+
    inc ntsc
!:  rts
}
setup: {
    sei
    lda #$35                    // all RAM but the I/O area
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #0
    sta $d020
    sta $d021
    ldx #0
!:  lda #' '
    .for (var i = 0; i < 4; i++) sta SCREEN + i*250,x
    inx
    cpx #250
    bne !-
    ldx #WIDTH - 1
!:  lda text,x
    sta SCREEN + ROW*40 + LEFT,x
    dex
    bpl !-
    ldx #62
!:  lda ball,x
    sta BALL,x
    sta BALL2,x
    dex
    bpl !-
    ldx #7
!:  lda #BALL/64
    sta SCREEN + $3f8,x
    lda ball_color,x
    sta $d027,x
    dex
    bpl !-
    ldx #24
!:  lda music.sid,x
    sta $d400,x
    dex
    bpl !-
    lda #0
    sta $d010
    sta $d017
    sta $d01b
    sta $d01c
    sta $d01d
    jsr balls
    lda #$ff
    sta $d015
    lda #$15
    sta $d018
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #$1b
    sta $d011
    lda #251                    // below the picture
    sta $d012
    lda #1
    sta $d01a
    sta $d019
    jsr test_start
    cli
    rts
.encoding "screencode_upper"
text: .text "LOADING A PICTURE "
ball_color: .byte 2, 8, 10, 7, 5, 3, 14, 4
ball:   .for (var y = 0; y < 21; y++) {
            .var bits = 0
            .for (var x = 0; x < 24; x++) {
                .var dx = x - 11.5
                .var dy = y - 10
                .eval bits = bits*2 + (dx*dx + dy*dy < 105 && (dx + 4)*(dx + 4) + (dy + 4)*(dy + 4) > 6 ? 1 : 0)
            }
            .byte bits >> 16, (bits >> 8) & 255, bits & 255
        }
}
wave:   .fill 256, round(160 + 40*sin(toRadians(i*360/256)))

// ---- test ----
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const SAVE   = $ffd8
.const DISTANCE = 13            // from one sector of the file to the next
.const sum = $02
.const at  = $fb
.const PAGES = (>END) - >COLORS // the last 64 bytes are not in the sums
.const packed = LoadBinary("picture.zx0")
.const kla = LoadBinary("picture.kla", BF_KOALA)

save_picture: {
    lda #DISTANCE               // as in picture-disk.asm
    sta loader.sectors
    ldx #loader.distance - loader.commands
    jsr loader.command
    jsr loader.UNLSN
    lda #7
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #1
    jsr SETLFS
    lda #<PACKED
    sta at
    lda #>PACKED
    sta at+1
    lda #at
    ldx #<packed_end
    ldy #>packed_end
    jsr SAVE
    bcs *
    ldx #0                      // and away with it
    txa
!:  .for (var i = 0; i < ceil(packed.getSize()/256); i++) sta PACKED + i*256,x
    inx
    bne !-
    rts
}
test_start:                     // CIA 1: timer A is one PAL frame, timer B counts them
    lda #$ff
    sta $dc06
    sta $dc07
    ldx ntsc
    lda frame_low,x
    sta $dc04
    lda frame_high,x
    sta $dc05
    lda #%01010001
    sta $dc0f
    lda #%00010001
    sta $dc0e
    rts
test_loaded:
    lda frames
    sta time_loaded
    lda frames+1
    bne bad
    rts
test_unpacked:
    lda frames
    sec
    sbc time_loaded
    sta time_unpacked
    rts
bad:
    lda #2
    sta $d020
    jmp bad
test:
    ldx ntsc
    lda time_loaded
    cmp limit,x
    bcs bad
    lda time_unpacked
    cmp limit_unpack,x
    bcs bad
    ldx #0                      // the color memory holds the colors of the picture
!:  .for (var i = 0; i < 4; i++) {
        lda $d800 + i*250,x
        eor COLORS + i*250,x
        and #15
        bne bad
    }
    inx
    cpx #250
    bne !-
    lda #<COLORS                // two sums of each page must be those of the original
    sta at
    lda #>COLORS
    sta at+1
    ldx #0
page:
    lda #0
    sta sum
    sta sum+1
    tay
!:  clc
    lda (at),y
    adc sum
    sta sum
    clc
    adc sum+1
    sta sum+1
    iny
    bne !-
    lda sum
    cmp sums,x
    bne bad
    lda sum+1
    cmp sums2,x
    bne bad
    inc at+1
    inx
    cpx #PAGES
    bne page
    sei                         // every frame had its interrupt?
    lda frames
    clc
    adc $dc06                   // B counts down from 255
    cli
    clc
    adc #2
    cmp #3
    bcs late
    lda line_registers          // right below the old picture?
    cmp #251
    bcc late
    cmp #255
    bcs late
frame:
    lda #249
!:  cmp $d012
    bne !-
    lda #250
!:  cmp $d012
    bne !-
passed:                         //! pal: line=250 hits>=50
                                //! ntsc: line=250 hits>=50
    jmp frame
late:
    jmp bad
time_loaded:   .byte 0          // in frames
time_unpacked: .byte 0
line_registers: .byte 0
line_block:     .fill 5, 0
ntsc:           .byte 0         // 0 = PAL, 1 = NTSC
frame_low:      .byte <19655, <17094    // cycles of a frame, less one
frame_high:     .byte >19655, >17094
limit:          .byte 82, 98    // frames to load, at most
limit_unpack:   .byte 32, 38

.var s1 = List()
.var s2 = List()
.for (var p = 0; p < PAGES; p++) {
    .var a = 0
    .var b = 0
    .for (var i = 0; i < 256; i++) {
        .var n = p*256 + i
        .var v = 0
        .if (n < 1000) .eval v = kla.getColorRam(n)
        else .if (n == 1000) .eval v = kla.getBackgroundColor()
        else .if (n >= 1024 && n < 2024) .eval v = kla.getScreenRam(n - 1024)
        else .if (n >= 2040 && n < 2048) .eval v = BALL/64
        else .if (n >= 2048) .eval v = kla.getBitmap(n - 2048)
        .eval a = (a + (v & 255)) & 255
        .eval b = (b + a) & 255
    }
    .eval s1.add(a)
    .eval s2.add(b)
}
sums:  .fill PAGES, s1.get(i)
sums2: .fill PAGES, s2.get(i)

.errorif * > $4000, "the program is in the way of the picture"
* = PACKED                      // only for the test: a real disk image has the file already
    .fill packed.getSize(), packed.get(i)
packed_end:
