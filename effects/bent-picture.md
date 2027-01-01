---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A logo that bends in two directions: each column has its own height, each line its own x."
keywords: [bending logo, bent picture, two waves, rubber, tech-tech, D016, distort]
---

## facts
- Two effects are used together, and they do not disturb each other.
- **Up and down:** the program draws the picture again in each frame, in characters. Every column of 8 pixels starts at its own line. This is the idea of [dycp.md](dycp.md).
- **To the sides:** the VIC-II moves every line, 0 to 15 pixels. `$D016` gives 0–7, and a second character set with the picture one column further to the right gives 8 more. This is the idea of [swing.md](swing.md).
- Each byte is stored twice, once for each character set. That costs 5 cycles more per byte, and doubles the movement.
- The wave to the sides needs no work between frames. It lies in a table of 256 steps that ends where it starts, and the program only begins at another place in it.
- Two empty lines above and below each column remove the old picture. Nothing is cleared.

## lookup
| event | raster line (PAL) |
|---|---:|
| stable raster | 82 |
| window of 16 rows | 83–210 |
| drawing | 211 to 47 in the next frame |

| to change | cost |
|---|---:|
| one byte of the picture, two character sets | 14 cycles |
| 8 pixels wider, 53 lines | 742 cycles, 12 raster lines |
| 8 pixels more to the sides: a third character set | 5 cycles for each byte |

## pictures
| one moment | 36 frames later |
|---|---|
| ![The text C64 in many colors, bent like a wave](../images/bent-1.png) | ![The same text with another bend](../images/bent-2.png) |

## examples
The program is complete.

```kickass
// A picture that bends in both directions: each column has its own height, each line its own x position.
BasicUpstart2(start)
//! run: cycles=9000000

.const LINE    = 80             // stable raster: irq1 here, irq2 on the next line
.const ROW     = 4              // the window: rows 4 to 19
.const COLUMN  = 13             // and columns 13 to 25
.const COUNT   = 128            // lines in the window
.const DELAY   = 9
.const PAD     = 2
.const SCREEN  = $0400
.const set0    = $3000          // characters with the picture
.const set1    = $3800          // the same, 8 pixels to the right
.const WIDTH   = 12             // the picture, in characters: three letters, 4 times wider
.const SCALE   = 7              // and 7 times higher
.const MARGIN  = 2              // empty lines above and below: they remove the old picture
.const HEIGHT  = 7*SCALE + 2*MARGIN
.const WAVE    = 16             // the highest wave: 16 lines up and down
.const from    = $f7
.const number  = $f9
.const pair    = $fa

.var colors = List().add(6, 4, 14, 3, 13, 7, 1, 1, 7, 10, 8, 2, 4, 6, 14, 3)

* = $0810
start:
    sei
    lda #$33                    // character ROM visible
    sta $01
    jsr build
    lda #$35
    sta $01
    ldx #0
!:  lda #255                    // an empty character
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    lda #0
    .for (var p = 0; p < 16; p++) sta set0 + p*$100,x
    inx
    bne !-
    stx $d020
    stx $d021
    ldx #WIDTH
!:  .for (var y = 0; y < 16; y++) {
        lda columns,x           // character 0 to 15 is the first column, 16 to 31 the next
        ora #y
        sta SCREEN + (ROW + y)*40 + COLUMN,x
        lda #colors.get(y)
        sta $d800 + (ROW + y)*40 + COLUMN,x
    }
    dex
    bmi !+
    jmp !-
!:  lda #$7f                    // CIA interrupts off
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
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
    inc $0340,x
    jmp main

    .align $100
irq1:
    pha
    txa
    pha
    tya
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, NOP
irq2:
    txs
    ldx #8
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=82 cycle=3 hits>=100
    ldx #DELAY
!:  dex
    bne !-
    .fill PAD, NOP
    ldx side                    // where the wave to the side starts. X goes from 255 to 0 by itself
    .for (var i = 0; i < COUNT; i++) {
        lda set,x               // 4 cycles
        sta $d018               // 4
        lda scroll,x            // 4
        sta $d016               // 4
        inx                     // 2
        .if ((i & 7) == 0) {
            nop                 // bad line: the VIC takes the rest
        } else {
            .fill 21, NOP       // 18 + 45 = 63 cycles
            bit $00
        }
    }
shown:                          //! pal: line=210 hits>=100
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    lda side
    clc
    adc #3
    sta side
    lda down
    clc
    adc #2
    sta down
    jsr draw
finished:                       //! pal: line=47 hits>=100
                                //! picture: images/bent-1.png cycles=9000000
                                //! picture: images/bent-2.png cycles=9700000
    pla
    tay
    pla
    tax
    pla
    rti

// The letters, 4 times wider and 7 times higher. Each column of the picture is HEIGHT bytes
build:
    lda #2
    sta number
letter:
    ldx number
    lda text,x                  // characters up to 63: the address is $d000 + 8 * number
    asl
    asl
    asl
    sta from
    lda #$d0
    adc #0                      // the last ASL can set the carry
    sta from+1
    ldy #6
row:
    lda (from),y
    .for (var c = 0; c < 4; c++) {
        ldx #0                  // two dots of the letter are one byte
        asl
        bcc !+
        ldx #$f0
!:      stx pair
        asl
        bcc !+
        pha
        txa
        ora #$0f
        sta pair
        pla
!:      pha
        ldx at,y
        lda pair
        .for (var i = 0; i < SCALE; i++) sta picture + c*HEIGHT + MARGIN + i,x
        pla
    }
    dey
    bmi !+
    jmp row
!:  dec number
    bmi !+
    jmp move
!:  rts
move:                           // the next letter to the left: move what is there to the right
    ldx #0
!:  lda picture + 4*HEIGHT,x
    sta picture + 8*HEIGHT,x
    lda picture,x
    sta picture + 4*HEIGHT,x
    inx
    cpx #4*HEIGHT
    bne !-
    jmp letter
at: .fill 7, i*SCALE

    .encoding "screencode_upper"
text:    .text "C64"
columns: .fill 13, i * 16
side:    .byte 0
down:    .byte 0
picture: .fill WIDTH*HEIGHT, 0

    .align $100
.function Side(i) .return round(7.5 + 7.5*sin(toRadians(i*3*360/256)))  // 0 to 15 pixels
set:    .fill 256, Side(i) < 8 ? $1c : $1e      // screen $0400, characters $3000 or $3800
scroll: .fill 256, 8 + (Side(i) & 7)
height: .fill 256, round((COUNT - HEIGHT)/2 + WAVE*sin(toRadians(i*360/256)))

// Every column of the picture to its own height, in both character sets: 14 cycles for each byte
* = $4000
draw:
    .for (var c = 0; c < WIDTH; c++) {
        lda down
        clc
        adc #c*9
        tax
        ldy height,x
        .for (var i = 0; i < HEIGHT; i++) {
            lda picture + c*HEIGHT + i
            sta set0 + c*128 + i,y
            sta set1 + c*128 + 128 + i,y
        }
    }
    rts
```

## constraints
- From one frame to the next, a column MUST NOT move more than the empty lines: 2 here. Make `MARGIN` larger for a faster wave.
- The drawing MUST end before line 80, where the next picture starts. 32 raster lines are free here.
- During the window the CPU only writes `$D018` and `$D016`. Use the spare `NOP`s for colors on lines without a bad line.
- Columns are 8 pixels wide, so a steep wave up and down has steps. Draw every 4 pixels with their own height for a smoother one: that costs `AND` and `ORA` for each byte.
- The colors belong to the screen and not to the picture, because color memory does not move.
- **In a bitmap** the next 8 lines of a column lie 320 bytes further on, so one index register cannot move a whole column. Characters that stand in columns, as here, are the simple way: 128 lines follow each other in memory.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model that bends the letters of the character ROM: 0 wrong pixels of 15,360 in 12 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts 20 cycles later.

## links
- only to the sides: [swing.md](swing.md)
- letters that move up and down: [dycp.md](dycp.md)
- each line from any place in a picture: [fpp.md](fpp.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
