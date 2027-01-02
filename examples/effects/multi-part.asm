// Explained in effects/multi-part.md: A demo in four parts: each part is loaded from disk while the one before it runs.
// This source makes a whole disk, multi-part.d64. Start it with LOAD"*",8,1 and RUN.
//! run: cycles=56000000
//! disk: multi-part.d64

.const DISTANCE = 18            // sectors apart, for an interrupt that takes about 10,500 cycles

.const SCREEN  = $0400
.const COLORS  = $5800          // the picture of part 3, in VIC bank 1
.const SCREEN2 = $5c00
.const KEEP    = $5400          // its screen, while the real one is still black
.const BOTTOM  = 251            // the interrupt: below the picture
.const STEPS   = 5              // brightness 0 to 4; 4 is all black
.const PLASMA_ROW  = 4
.const PLASMA_ROWS = 16

.segmentdef Base  [start=$0801] // always in memory: loader, unpacker, music, fade and script
.segmentdef Part1 [start=$2000] // two places for the code of the parts, used in turn:
.segmentdef Part2 [start=$3000] // one part runs while the next one is loaded into the other place
.segmentdef Part3 [start=$2000]
.segmentdef Part4 [start=$3000]
.segmentdef Picture [start=$8000] // packed: its address is not used

#if !TWO_DISKS                  // two-disks.asm has its own disks and script
.disk [filename="multi-part.d64", name="C64 ATLAS", id="01", interleave=DISTANCE] {
    [name="DEMO", type="prg", segments="Base"],
    [name="PART 1", type="prg", hide, segments="Part1"],
    [name="PART 2", type="prg", hide, segments="Part2"],
    [name="PART 3", type="prg", hide, segments="Part3"],
    [name="PICTURE", type="prg", hide, segments="Picture"],
    [name="PART 4", type="prg", hide, segments="Part4"]
}
#endif
// What every part has at its start: three jumps
.const INIT  = 0                // set everything up, while the screen is black
.const FRAME = 3                // once per frame, from the interrupt
.const LEAVE = 6                // called at the end, comes back when the screen is black

.segment Base
BasicUpstart2(start)
* = $0810
#import "../drive/disk-places.asm"
#import "../drive/stream.asm"    // the loader, and the unpacker that works while it loads

// ---- the script: the whole demo, read from top to bottom ----
#if !TWO_DISKS
start:
    jsr loader.install
    jsr setup
    Load(name1)                 // the only time that the screen is black while the disk turns
again:
    Start($2000)
    Load(name2)
    Until(300)                  // part 1 is shown for 300 frames, or longer if the disk needs it
    jsr $2000 + LEAVE
    Start($3000)
    Load(name3)
    LoadPacked(name_picture, COLORS)
    Until(450)
    jsr $3000 + LEAVE
    Start($2000)
    Load(name4)
    Until(300)
    jsr $2000 + LEAVE
    Start($3000)
    Load(name1)                 // and from the beginning again
    Until(300)
    jsr $3000 + LEAVE
    jsr test
    jmp again
#endif

.macro Load(name) {
    ldx #<name
    ldy #>name
    jsr loader.load
    bcs *                       // not found, or not readable
}
.macro LoadPacked(name, to) {   // unpack it while it loads
    lda #<to
    sta stream.target
    lda #>to
    sta stream.target+1
    ldx #<name
    ldy #>name
    jsr stream.load
    bcs *
}
.macro Start(part) {
    lda #0                      // no part: only the music goes on
    sta running
    jsr normal_screen
    jsr part + INIT
    lda #>part                  // all parts start at a page
    sta part_call+1
    lda #0
    sta since
    sta since+1
    inc running
    jsr fade_in
}
.macro Until(frames) {          // wait until the part has run so long
    jsr test_ready
!:  lda since
    cmp #<frames
    lda since+1
    sbc #>frames
    bcc !-
}

// ---- once per frame, in all parts ----
irq: {                          //! picture: images/multi-part-1.png cycles=15000000
                                //! picture: images/multi-part-2.png cycles=22000000
                                //! picture: images/multi-part-3.png cycles=32000000
                                //! picture: images/multi-part-4.png cycles=38800000
    pha
    txa
    pha
    tya
    pha
    lda #1
    sta $d019
    inc frame
    jsr music                   // first, so that it is always on time
    jsr colors
    lda running
    beq !+
    inc since
    bne call
    inc since+1
call:
    jsr part: $2000 + FRAME
!:  pla
    tay
    pla
    tax
    pla
nothing:
    rti
}
.label part_call = irq.part
.label nothing_irq = irq.nothing
running: .byte 0
since:   .word 0                // frames since the part has started
frame:   .byte 0

wait: {                         // A frames
    clc
    adc frame
!:  cmp frame
    bne !-
    rts
}
fade_in: {
!:  dec level
    lda #4
    jsr wait
    lda level
    bne !-
    rts
}
fade_out: {
!:  inc level
    lda #4
    jsr wait
    lda level
    cmp #STEPS - 1
    bne !-
    rts
}
// Every color as it looks at the brightness of this moment. Parts take all their colors from here
colors: {
    ldx #15
next:
    ldy level
    txa
!:  dey
    bmi done
    stx keep
    tax
    lda darker,x
    ldx keep
    jmp !-
done:
    sta shown,x
    dex
    bpl next
    rts
keep: .byte 0
}
level:  .byte STEPS - 1
.align $10
shown:  .fill 16, 0             // must lie in one page
darker: .byte 0, 15, 9, 5, 2, 12, 0, 8, 2, 0, 2, 0, 11, 5, 6, 12   // from ../colors/luma-clusters.md

// 104 colors of a moving rainbow, for the letters of parts 1 and 4
wash: {
    lda frame
    and #63
    tay
    ldx #0
!:  lda rainbow,y
    sta get
    lda shown
.label get = * - 2
    sta washed,x
    iny
    inx
    cpx #104
    bne !-
    rts
}

normal_screen: {                // all black: text mode, VIC bank 0, no sprites, screen empty
    lda #0
    sta $d015
    sta $d010
    sta $d017
    sta $d01b
    sta $d01c
    sta $d01d
    sta $d020
    sta $d021
    tax
!:  .for (var i = 0; i < 4; i++) sta $d800 + i*250,x
    inx
    cpx #250
    bne !-
    ldx #0
    lda #' '
!:  .for (var i = 0; i < 4; i++) sta SCREEN + i*250,x
    inx
    cpx #250
    bne !-
    lda #$1b
    sta $d011
    lda #$08
    sta $d016
    lda #$15
    sta $d018
    lda #%00111100
    sta $dd02
    rts
}

music: {                        // bass, chords as fast notes, and a melody
    inc calls
    bne !+
    inc calls+1
!:  dec wait
    bmi step_on
    jmp chord
step_on:
    lda #5                      // a new step every 6 frames
    sta wait
    inc step
    lda step                    // a chord lasts 16 steps
    lsr
    lsr
    lsr
    lsr
    and #3
    sta harmony
    lda step
    lsr
    bcs chord
    pha
    and #31                     // the melody has a place on every second step
    tax
    lda melody,x
    beq !+
    tay
    lda freq_low,y
    sta $d40e
    lda freq_high,y
    sta $d40f
    lda #$10
    sta $d412
    lda #$11
    sta $d412
!:  pla
    and #1                      // every second bass note is an octave higher
    tax
    ldy harmony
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
calls:   .word 0
wait:    .byte 0
step:    .byte 255
harmony: .byte 0
turn:    .byte 0
octave:  .byte 0, 12
bass:    .byte 9, 5, 0, 7       // A, F, C, G
chords:  .byte 21,24,28,0, 21,24,29,0, 19,24,28,0, 19,23,26,0
melody:  .byte 40, 0,38,36, 0,33,36, 0
         .byte 33, 0,36,41, 0,40,36, 0
         .byte 31, 0,36,40, 0,38,36, 0
         .byte 35, 0,38,43, 0,38,35, 0
freq_low:  .fill 48, <round(440*pow(2, (i - 33)/12)*16777216/985248)
freq_high: .fill 48, >round(440*pow(2, (i - 33)/12)*16777216/985248)
sid:     .byte 0,0, 0,8, $41, $09,$00,  0,0, 0,4, $41, $00,$40,  0,0, 0,0, $11, $0a,$a9,  0,0, 0, 15
}

setup: {
    sei
    lda #$35                    // no KERNAL
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    jsr normal_screen
    ldx #24
!:  lda music.sid,x
    sta $d400,x
    dex
    bpl !-
    lda #<nothing_irq           // the RESTORE key
    sta $fffa
    lda #>nothing_irq
    sta $fffb
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #BOTTOM
    sta $d012
    lda #1
    sta $d01a
    sta $d019
    jsr test_start
    cli
    rts
}

.encoding "petscii_upper"
.macro Name(text) {
    .text text
    .fill 16 - text.size(), $a0
}
#if TWO_DISKS                   // found by name. On one disk they have places: see the end of this file
name1: Name("PART 1")
name2: Name("PART 2")
name3: Name("PART 3")
name4: Name("PART 4")
name_picture: Name("PICTURE")
#endif
.encoding "screencode_upper"

.align $100
washed:  .fill 104, 0           // must lie in one page
.align $40
rainbow: .fill 168, <(shown + List().add(6, 11, 4, 14, 3, 13, 1, 13, 7, 10, 8, 2, 9, 9, 6, 6).get((i >> 2) & 15))
base_end:
.errorif * > $2000, "the base is in the way of the parts"

// ---- part 1: a word in very large letters ----
.segment Part1
part1: {
    jmp init
    jmp each
    jmp fade_out
.const TOP = 6
.label at = $02
init:
    sei                         // the letters come from the character ROM
    lda #$33
    sta $01
    ldx #7
!:  .for (var i = 0; i < 5; i++) {
        lda $d000 + "ATLAS".charAt(i)*8,x
        sta letters + i*8,x
    }
    dex
    bpl !-
    lda #$35
    sta $01
    cli
    lda #<SCREEN + (TOP + 7)*40
    sta at
    lda #>SCREEN + (TOP + 7)*40
    sta at+1
    ldx #7                      // each pixel becomes a full character
row:
    ldy #7
pixel:
    .for (var i = 0; i < 5; i++) {
        lsr letters + i*8,x
        lda #' '
        bcc !+
        lda #$a0
!:      sta (at),y
        tya                     // the same pixel of the next letter, and back after the last one
        clc
        adc #i < 4 ? 8 : 256 - 32
        tay
    }
    dey
    bpl pixel
    lda at
    sec
    sbc #40
    sta at
    bcs !+
    dec at+1
!:  dex
    bpl row
    ldx #33
!:  lda text,x
    sta SCREEN + 18*40 + 3,x
    dex
    bpl !-
    rts
each:
    jsr wash
    ldx #39
!:  .for (var y = 0; y < 8; y++) {
        lda washed + y*3,x
        sta $d800 + (TOP + y)*40,x
    }
    dex
    bpl !-
    ldx #33
    lda shown + LIGHT_GRAY
!:  sta $d800 + 18*40 + 3,x
    dex
    bpl !-
    rts
letters: .fill 40, 0
text: .text "A DEMO IN FOUR PARTS FROM ONE DISK"
}
part1_end:

// ---- part 2: a plasma in color memory ----
.segment Part2
.macro Rows(first) {
    .for (var y = first; y < PLASMA_ROWS; y += 2) {
        ldy part2.down
        lda part2.sine + y*11,y // the wave down
        sta from
        ldx #39
!:      ldy part2.across,x
        lda from: part2.map,y
        sta $d800 + (PLASMA_ROW + y)*40,x
        dex
        bpl !-
    }
}
part2: {
    jmp init
    jmp each
    jmp fade_out
init:
    ldx #0
    lda #$a0                    // a full character
!:  .for (var i = 0; i < 3; i++) sta SCREEN + PLASMA_ROW*40 + i*213,x
    inx
    cpx #214
    bne !-
    rts
each:
    lda frame
    sta angle
    asl
    sta down
    ldx #63                     // 64 colors, as bright as the fade says
!:  ldy bands,x
    lda shown,y
    sta map,x
    dex
    bpl !-
    ldx #39                     // the wave to the side
!:  ldy angle
    lda sine,y
    sta across,x
    tya
    clc
    adc #7
    sta angle
    dex
    bpl !-
    lda frame                   // every second row in this frame, the others in the next one:
    lsr                         // this leaves time for loading and unpacking the next part
    bcc !+
    jmp odd
!:  Rows(0)
    rts
odd:
    Rows(1)
    rts
angle: .byte 0
down:  .byte 0
across: .fill 40, 0
bands: .fill 64, List().add(6, 11, 4, 14, 3, 13, 1, 13, 7, 10, 8, 2, 9, 9, 6, 6).get(i >> 2)
.align $100
map:    .fill 64, 0             // must start on a page: the wave down is its low byte
.align $100
sine:   .fill 512, round(15.5 + 15.5*sin(toRadians(i*360/256)))
}
part2_end:

// ---- part 3: a picture that is uncovered column by column, and eight balls ----
.segment Part3
part3: {
    jmp init
    jmp each
    jmp leave
.label BALL = $5000
init:
    ldx #0
!:  .for (var i = 0; i < 4; i++) {
        lda SCREEN2 + i*250,x
        sta KEEP + i*250,x
        lda #0
        sta SCREEN2 + i*250,x
    }
    inx
    cpx #250
    bne !-
    lda #0
    sta column
    sta covered
    ldx #62
!:  lda ball,x
    sta BALL,x
    dex
    bpl !-
    ldx #7
!:  lda #(BALL - $4000)/64
    sta SCREEN2 + $3f8,x
    dex
    bpl !-
    jsr balls
    lda #$ff
    sta $d015
    lda #%00111101              // VIC bank 1
    sta $dd02
    lda #$78                    // screen at $5C00, bitmap at $6000
    sta $d018
    lda #$18
    sta $d016
    lda #$3b
    sta $d011
    rts
each:
    jsr balls
    ldx column
    cpx #40
    bcc !+
    rts
!:  inc column
    lda covered
    beq !+
    jmp cover
!:  .for (var y = 0; y < 25; y++) {
        lda KEEP + y*40,x
        sta SCREEN2 + y*40,x
        lda COLORS + y*40,x
        sta $d800 + y*40,x
    }
    rts
cover:
    lda #0
    .for (var y = 0; y < 25; y++) {
        sta SCREEN2 + y*40,x
        sta $d800 + y*40,x
    }
    rts
leave:
    inc covered
    lda #0
    sta column
    jsr fade_out                // the balls
!:  lda column
    cmp #40
    bne !-
    rts
balls: {
    ldx #7
!:  ldy ball_color,x
    lda shown,y
    sta $d027,x
    dex
    bpl !-
    lda frame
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
}
column:  .byte 0
covered: .byte 0
place: .fill 16, 60 + (i >> 1)*27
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
wave:   .fill 256, round(160 + 40*sin(toRadians(i*360/256)))
}
part3_end:
.segment Picture
picture: .import binary "../drive/picture.zx0"
picture_end:

// ---- part 4: a last page of text, and stars behind it ----
.segment Part4
part4: {
    jmp init
    jmp each
    jmp fade_out
.const LINES = 5
.const TOP = 6
.label STAR = $0340
init:
    ldx #39
!:  .for (var i = 0; i < LINES; i++) {
        lda text + i*40,x
        sta SCREEN + (TOP + i*3)*40,x
    }
    dex
    bpl !-
    ldx #62
    lda #0
!:  sta STAR,x
    dex
    bpl !-
    lda #%11000000
    sta STAR
    ldx #7
!:  lda #STAR/64
    sta SCREEN + $3f8,x
    dex
    bpl !-
    ldx #14
!:  lda heights,x
    sta $d001,x
    asl                         // anywhere
    sta $d000,x
    dex
    dex
    bpl !-
    lda #$ff
    sta $d01b                   // behind the text
    sta $d015
    rts
each:
    jsr wash
    ldx #39
!:  .for (var i = 0; i < LINES; i++) {
        lda washed + i*6,x
        sta $d800 + (TOP + i*3)*40,x
    }
    dex
    bpl !-
    ldx #7
star:
    txa
    asl
    tay
    lda $d000,y                 // one to four pixels to the left
    sec
    sbc speed,x
    sta $d000,y
    bcs !+
    lda $d010                   // over the edge of 256: the ninth bit of x
    eor bit,x
    sta $d010
    and bit,x
    beq !+
    lda #$58                    // in again from the right
    sta $d000,y
!:  ldy bright,x
    lda shown,y
    sta $d027,x
    dex
    bpl star
    rts
speed:   .byte 1, 4, 2, 3, 1, 2, 4, 3
bright:  .byte 11, 1, 12, 15, 11, 12, 1, 15
bit:     .fill 8, 1 << i
heights: .fill 16, List().add(62, 84, 107, 131, 149, 172, 196, 221).get(i >> 1)
text:   .text "   EVERY PART CAME FROM THE DISK        "
        .text "   WHILE THE PART BEFORE IT WAS RUNNING "
        .text "   THE SCREEN WAS NEVER WAITING         "
        .text "   AND THE MUSIC NEVER STOPPED          "
        .text "   NOW IT ALL BEGINS AGAIN              "
}
part4_end:

// ---- test: no frame is lost, every part is ready in time, and the screen is black only for a moment ----
.segment Base
test_start: {                   // CIA 2: timer A is one frame, timer B counts them
    lda #$ff
    sta $dd06
    sta $dd07
    lda #<19655
    sta $dd04
    lda #>19655
    sta $dd05
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    rts
}
test_ready: {                   // the next part is in memory, "since" frames after the start of this one
    ldx parts
    cpx #8
    bcs !+
    lda since
    sta ready,x
    lda since+1
    sta ready+1,x
    inx
    inx
    stx parts
!:  rts
}
parts: .byte 0
ready: .fill 8, 0
test: {
    lda #1
    jsr wait                    // just after an interrupt
    lda #$ff
    sec
    sbc $dd06
    sta gone
    lda #$ff
    sbc $dd07
    sta gone+1
    lda music.calls             // equal, or one apart
    sec
    sbc gone
    tax
    lda music.calls+1
    sbc gone+1
    sta gone
    inx
    cpx #3
    bcs bad
#if !TWO_DISKS
    ldx #6                      // the next part was in memory before this one had to end?
!:  lda ready,x
    cmp shown_for,x
    lda ready+1,x
    sbc shown_for+1,x
    bcs bad
    dex
    dex
    bpl !-
#endif
!:  lda $d012
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
    rts
bad:
    lda #2
    sta $d020
    jmp bad
gone: .word 0
shown_for: .word 300, 450, 300, 300
}

// ---- where the files are on the disk. This must be the last thing in the base: its size decides where they begin ----
#if !TWO_DISKS
places:
.const SIZES = List().add(Blocks($0801, places + 5*16), Blocks(part1, part1_end), Blocks(part2, part2_end),
                          Blocks(part3, part3_end), Blocks(picture, picture_end), Blocks(part4, part4_end))
.const PLACES = Places(SIZES, DISTANCE)     // in the order of the .disk
.macro Place(number) {          // in place of a name: 1, track and sector
    .byte 1, >PLACES.get(number), <PLACES.get(number)
    .fill 13, 0
}
name1: Place(1)
name2: Place(2)
name3: Place(3)
name_picture: Place(4)
name4: Place(5)
#endif
