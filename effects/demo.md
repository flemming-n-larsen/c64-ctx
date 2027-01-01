---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A demo from start to end: two parts with fades, and music and scroller that never stop."
keywords: [demo, demo structure, parts, script, fade, transition, intro, sequencer]
---

## facts
- **The script** is the main program, and reads like one: start part 1, fade in, wait 256 frames, fade out, start part 2. It has nothing else to do, so it can wait.
- **The interrupts** are the same in all parts: one below the picture for everything that moves, and one for the scroller. They never stop, so the music does not either.
- **A part** is three routines: a start, one for every frame, and an end. The interrupt calls the middle one through an address that the script changes.
- **The fade** is one table of 16 colors, calculated for each frame. Parts read all colors from it and need no code for the fade.
- **Between parts** everything is black and no part is called. Here the next one is loaded or unpacked, while music and scroller go on.
- Order inside a frame: music first, so that it always comes at the same time. Then the part, from the top of the picture and down. Last, what has no hurry.

## lookup
| raster line (PAL) | what |
|---:|---|
| 251 | music, part, fade, scroller |
| 301, or 181 in the next frame | finished: part 1, part 2 |
| 242 | `$D016` for the scroller |

| to add | where |
|---|---|
| a part | three routines, one place in `part_low` and `part_high`, and some lines in the script |
| a split or open border in one part | its own lines and vectors: let the start of the part put them in the chain |
| a larger tune | `music`, and its start in `setup`: [../music/player.md](../music/player.md) |
| parts from disk | after `part1_exit`, with a loader that works while interrupts run: [../tools/irq-loaders.md](../tools/irq-loaders.md) |

## pictures
| part 1 | part 2 |
|---|---|
| ![A title with a light running over it, and eight balls on a wave](../images/demo-1.png) | ![Plasma in large blocks, with the scroller below](../images/demo-2.png) |

## examples
The program is complete.

```kickass
// A small demo from start to end: two parts, music and a scroller that go on through the change.
BasicUpstart2(start)
//! run: cycles=20000000

.const SCREEN = $0400
.const SCROLL_ROW = 24
.const TITLE_ROW = 8
.const PLASMA_ROW = 3
.const PLASMA_ROWS = 16
.const BOTTOM = 251             // the main interrupt: below the picture
.const SPLIT = 242              // the last line above the scroller
.const STEPS = 5                // brightness 0 to 4; 4 is all black

* = $0810
// ---- the script: the whole demo, read from top to bottom ----
start:
    jsr setup
    jsr part1_init              // while everything is black
    ldx #1
    jsr use_part
    jsr fade_in
    lda #4                      // 4 * 64 frames: 5 seconds
    jsr wait
    jsr fade_out
    ldx #0                      // no part: only music and scroller, and the main program has time.
    jsr use_part                // Here the next part is loaded or unpacked
    jsr part1_exit
part2_start:                    //! pal: line=291 hits>=1
    jsr part2_init
    ldx #2
    jsr use_part
    jsr fade_in
    lda #4
    jsr wait
    jsr fade_out
    ldx #0
    jsr use_part
    jsr part2_exit
the_end:                        //! pal: line=52 hits>=1
    jsr test
    jmp *                       // or from the beginning again, or a reset

// ---- help for the script ----
wait: {                         // A * 64 frames
    asl
    asl
    sta left
next:
    lda #16
    jsr frames
    dec left
    bne next
    rts
left: .byte 0
}
frames: {                       // A frames
    clc
    adc frame
!:  cmp frame
    bne !-
    rts
}
use_part: {                     // X = part. Both bytes change between two interrupts
    sei
    lda part_low,x
    sta part_call
    lda part_high,x
    sta part_call+1
    cli
    lda #1                      // it has been called once when this returns
    jmp frames
}
fade_in: {
    ldx #STEPS
!:  dex
    stx level
    lda #4
    jsr frames
    ldx level
    bne !-
    rts
}
fade_out: {
!:  inc level
    lda #4
    jsr frames
    lda level
    cmp #STEPS - 1
    bne !-
    lda #2                      // until the black colors are on the screen
    jmp frames
}

// ---- the interrupts: two in each frame, in all parts ----
bottom:                         //! pal: line=251 hits>=600
                                //! picture: images/demo-1.png cycles=6000000
                                //! picture: images/demo-2.png cycles=12000000
    pha
    txa
    pha
    tya
    pha
    lda #$08                    // the picture above stands still
    sta $d016
    lda #<split
    sta $fffe
    lda #>split
    sta $ffff
    lda #SPLIT
    sta $d012
    asl $d019
    inc frame
    jsr music                   // first, so it always comes at the same time
    jsr part_call: nothing      // then the part, from the top of the picture and down
    jsr colors                  // and what has no hurry
    jsr scroller
ready:                          //! pal: line=181-301 hits>=600
    pla
    tay
    pla
    tax
    pla
nothing_irq:
    rti
split:                          //! pal: line=242 hits>=600
    pha
    lda fine
    sta $d016
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    lda #BOTTOM
    sta $d012
    asl $d019
    pla
    rti
nothing:
    rts
part_low:  .byte <nothing, <part1, <part2
part_high: .byte >nothing, >part1, >part2
frame: .byte 0

// ---- part 1: a title and balls on a wave ----
part1_init: {
    ldx #15
!:  lda title,x
    sta SCREEN + TITLE_ROW*40 + 12,x
    dex
    bpl !-
    ldx #62
!:  lda ball,x
    sta $0340,x
    dex
    bpl !-
    ldx #7
!:  lda #$0340/64
    sta SCREEN + $3f8,x
    dex
    bpl !-
    lda #0
    sta $d010
    sta $d01c
    sta $d017
    sta $d01d
    rts
}
part1: {
    lda #$ff
    sta $d015
    ldy #7
!:  lda ball_color,y            // all colors go through the fade table
    tax
    lda shown,x
    sta $d027,y
    dey
    bpl !-
    lda frame
    asl
    sta angle
    ldx #14
!:  ldy angle
    lda wave,y
    sta $d001,x
    lda ball_x,x
    sta $d000,x
    tya
    clc
    adc #20
    sta angle
    dex
    dex
    bpl !-
    lda frame                   // a light that runs over the letters
    lsr
    and #31
    sta angle
    ldx #15
letter:
    txa
    sec
    sbc angle
    clc
    adc #2
    ldy shown + LIGHT_BLUE
    cmp #5
    bcs !+
    ldy shown + WHITE
!:  tya
    sta $d800 + TITLE_ROW*40 + 12,x
    dex
    bpl letter
    rts
angle: .byte 0
}
part1_exit: {
    lda #0
    sta $d015
    ldx #15
    lda #' '
!:  sta SCREEN + TITLE_ROW*40 + 12,x
    dex
    bpl !-
    rts
}

// ---- part 2: a plasma in color memory ----
part2_init: {
    ldx #0
    lda #$a0                    // a full character
!:  .for (var i = 0; i < 3; i++) sta SCREEN + PLASMA_ROW*40 + i*213,x
    inx
    cpx #214
    bne !-
    rts
}
part2: {
    lda frame
    sta angle
    asl
    sta down
    ldx #63                     // 64 colors, as bright as the fade says
!:  ldy rainbow,x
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
    .for (var y = 0; y < PLASMA_ROWS; y++) {
        ldy down
        lda sine + y*11,y       // the wave down
        sta from
        ldx #39
!:      ldy across,x            // 18 cycles for each character
        lda from: map,y
        sta $d800 + (PLASMA_ROW + y)*40,x
        dex
        bpl !-
    }
    rts
angle: .byte 0
down:  .byte 0
}
part2_exit: {
    ldx #0
    lda #' '
!:  .for (var i = 0; i < 3; i++) sta SCREEN + PLASMA_ROW*40 + i*213,x
    inx
    cpx #214
    bne !-
    rts
}

// ---- in all parts ----
setup: {
    sei
    lda #$35                    // no KERNAL
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #0
    sta $d015
    sta $d020
    sta $d021
    ldx #0
!:  lda #' '
    .for (var i = 0; i < 4; i++) sta SCREEN + i*250,x
    lda #0
    .for (var i = 0; i < 4; i++) sta $d800 + i*250,x
    inx
    cpx #250
    bne !-
    ldx #39
    lda #LIGHT_GRAY             // the scroller does not fade
!:  sta $d800 + SCROLL_ROW*40,x
    dex
    bpl !-
    lda #$15
    sta $d018
    ldx #24                     // silence, then the sound of the voices
!:  lda sid,x
    sta $d400,x
    dex
    bpl !-
    lda #<nothing_irq           // the RESTORE key
    sta $fffa
    lda #>nothing_irq
    sta $fffb
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    lda #BOTTOM
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    jsr test_start
    cli
    rts
}
colors: {                       // every color, level steps darker
    ldx #15
next:
    txa
    ldy level
    beq done
!:  stx keep
    tax
    lda darker,x
    ldx keep
    dey
    bne !-
done:
    sta shown,x
    dex
    bpl next
    rts
keep: .byte 0
}
scroller: {
    dec fine
    bpl done
    lda #7
    sta fine
    ldx #0
!:  lda SCREEN + SCROLL_ROW*40 + 1,x
    sta SCREEN + SCROLL_ROW*40,x
    inx
    cpx #39
    bne !-
    ldx place
    lda message,x
    bne !+
    ldx #0
    lda message
!:  sta SCREEN + SCROLL_ROW*40 + 39
    inx
    stx place
done:
    rts
place: .byte 0
}
// A very small tune: bass, and chords as fast notes. A full player is in ../music/player.md
music: {
    inc calls
    bne !+
    inc calls+1
!:  dec wait
    bpl chord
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
    and #1
    bne chord
    ldx harmony
    ldy bass,x
    lda step                    // every second bass note is an octave higher
    and #2
    beq !+
    tya
    clc
    adc #12
    tay
!:  lda freq_low,y
    sta $d400
    lda freq_high,y
    sta $d401
    lda #$40
    sta $d404
    lda #$41
    sta $d404
chord:
    ldy turn                    // notes 0, 1, 2 of the chord in turn
    iny
    cpy #3
    bne !+
    ldy #0
!:  sty turn
    lda harmony
    asl
    asl
    adc turn
    tay
    lda chords,y
    tay
    lda freq_low,y
    sta $d407
    lda freq_high,y
    sta $d408
    rts
wait:    .byte 0
step:    .byte 255
harmony: .byte 0
turn:    .byte 0
calls:   .word 0
}
sid:    .byte 0,0, 0,8, $41, $09,$00,  0,0, 0,4, $41, $00,$60,  0,0, 0,0, 0, 0,0,  0,0, 0, 15
bass:   .byte 9, 5, 0, 7                // A, F, C, G
chords: .byte 33,36,40,0, 33,36,41,0, 31,36,40,0, 31,35,38,0    // A minor, F, C, G
freq_low:  .fill 48, <round(440*pow(2, (i - 33)/12)*16777216/985248)
freq_high: .fill 48, >round(440*pow(2, (i - 33)/12)*16777216/985248)

level:  .byte STEPS - 1
fine:   .byte 7
shown:  .fill 16, 0
darker: .byte 0, 15, 9, 5, 2, 12, 0, 8, 2, 0, 2, 0, 11, 5, 6, 12   // from ../colors/luma-clusters.md
rainbow: .fill 64, List().add(6, 11, 4, 14, 3, 13, 1, 13, 7, 10, 8, 2, 9, 9, 6, 6).get(i >> 2)
across: .fill 40, 0
ball_color: .byte 2, 8, 10, 7, 5, 3, 14, 4
ball_x: .fill 16, 58 + i*14
ball:   .for (var y = 0; y < 21; y++) {
            .var bits = 0
            .for (var x = 0; x < 24; x++) {
                .var dx = x - 11.5
                .var dy = y - 10
                .eval bits = bits*2 + (dx*dx + dy*dy < 105 && (dx + 4)*(dx + 4) + (dy + 4)*(dy + 4) > 6 ? 1 : 0)
            }
            .byte bits >> 16, (bits >> 8) & 255, bits & 255
        }
.encoding "screencode_upper"
title:   .text "C64 ATLAS: DEMO "
message: .text "THE MUSIC AND THIS LINE GO ON WHILE THE PARTS CHANGE.   EACH PART HAS A START, A ROUTINE FOR EVERY FRAME, AND AN END.   "
    .byte 0
.align $100
map:    .fill 64, 0             // must start on a page: the wave down is its low byte
.align $100
sine:   .fill 512, round(15.5 + 15.5*sin(toRadians(i*360/256)))
wave:   .fill 256, round(160 + 40*sin(toRadians(i*360/256)))

// ---- test: no frame is lost, also while the parts change ----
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
test: {
    lda #1
    jsr frames                  // just after an interrupt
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
passed:                         //! pal: line=278 hits>=1
    rts
bad:
    lda #2
    sta $d020
    jmp bad
gone: .word 0
}
```

## constraints
- All work in the interrupt MUST end before line 242. Otherwise the scroller comes a frame late and the music loses a beat.
- A new part MUST NOT be seen before it is ready. Start it while `level` is at its darkest.
- Each part MUST clean up: sprites, modes, and the screen. The next one begins with what the last one left.
- Memory: two parts are in memory at the same time during a change, unless the first one ends before the next is loaded.
- The KERNAL is off, and RESTORE only runs an `RTI`. So the `LOAD` of the KERNAL cannot be used here without switching it on.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- At the end, the number of calls to the music is compared with the number of frames that a CIA timer has counted: no frame was lost, also not during the change.
- The pictures are not compared, because they change all the time.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when no frame was lost. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that waits in the interrupt until line 249.

## links
- interrupts in a chain: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- fade table: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- text at the bottom: [scrolltext.md](scrolltext.md), and the end: [credits.md](credits.md)
- plasma with more colors: [plasma.md](plasma.md), [line-plasma.md](line-plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
