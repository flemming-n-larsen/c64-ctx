---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "25 different rows of text with one bad line, so every line has the same cycles; tested."
keywords: [no bad lines with text, doubled text lines, repeat text row, YSCROLL trick, line 48, text and 8 sprites]
---

## facts
- Normally each text row needs a bad line, because the VIC-II reads the 40 character codes there.
- The trick: read one row, and let the VIC-II show it again and again. Each time another character set is on, so the rows look different.
- The example has 25 rows of text, **one** bad line, and 80 balloons from eight sprites over it.
- After the first row all lines have the same number of cycles: 44 with eight sprites. On a normal bad line with eight sprites there is 1.

## pictures
| one moment | later |
|---|---|
| ![Eight columns of ten colored balloons over 25 rows of text](../images/text-no-bad-lines-1.png) | ![The columns have moved sideways](../images/text-no-bad-lines-2.png) |

The balloons are on every line. The text has ![light gray](../images/color-f.png) light gray light gray letters.

## sequence
1. Fill the first screen row with the codes 0, 1, 2 … 39.
2. Copy the letters of text row 1 into the first 40 characters of set 0, those of row 2 into set 1, and so on.
3. Let line 51 be a normal bad line.
4. On the last line of each text row, set YSCROLL to that line modulo 8 **in cycle 55**. It becomes a bad line, but too late to read characters. The display goes on, and the row counter starts at 0 again.
5. On the next line, write `$D018` for the next character set before cycle 16.
6. Then set YSCROLL to another value, so the next last line is not a bad line too early.

| line modulo 8 | YSCROLL written in cycle 55 | why |
|---:|---:|---|
| 2, last line of a row | 2 | the row is shown again |
| all other lines | 3 | no real bad line |

## lookup — ways to avoid bad lines
| way | text | side effect |
|---|:---:|---|
| display off in line 48: [no-bad-lines.md](no-bad-lines.md) | no | no bad lines in the whole frame |
| move YSCROLL before each bad line: [fld.md](fld.md) | later | the text moves down |
| this page | yes | each row costs a character set |

## constraints
- **One character set for each row**, of which 40 characters are used: 320 bytes of 2 KB. A VIC bank has eight sets, so the example repeats after eight rows. For more rows, change the bank too. The gaps can hold sprites, the screen, or code.
- **The same colors in every row:** color RAM is read together with the character codes, so only on the one bad line.
- **The text cannot be written as usual.** To change a letter, copy its 8 bytes.
- **Not together with open side borders.** Step 4 needs a write in cycles 54–57 and the side border one in cycle 56. Two writes are at least four cycles apart. For text and open sides see [../sprites/open-sides-over-text.md](../sprites/open-sides-over-text.md).
- **The CPU follows the beam** from line 34 to 256. In the example there are 38 cycles per line to use, in fixed portions.
- If a line gets one cycle too few or too many, real bad lines come back and the picture falls apart. Of the delays 880–885 only 883 and 884 gave a right picture.
- The timing is for PAL and eight sprites.

## examples
```kickass
// 25 rows of text with only one bad line, and 80 balloons from eight sprites over it.
// The first text row is shown again and again; each time with another character set (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const LINE   = 34                      // irq1; stable point two lines later
.const DELAY  = 883                     // to line 53
.const SPRY   = 45                      // first sprite row: lines 46-66
.const SCREEN = $4400                   // VIC bank 1, inside the unused part of set 0
.const IMAGE  = $4180

.macro wait(n) {                        // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), NOP
}

* = $0810
start:
    sei
    lda #$33                            // character ROM visible for the CPU
    sta $01
    .for (var r = 0; r < 8; r++) {      // text row r becomes the first 40 characters of set r
        ldy #39
    !:  lda text + r*40,y
        ldx #<($4000 + r*$0800)
        stx $fd
        ldx #>($4000 + r*$0800)
        stx $fe
        jsr copychar
        dey
        bpl !-
    }
    lda #$35
    sta $01
    ldx #39                             // the only screen row that is read: 0, 1, 2 ... 39
!:  txa
    sta SCREEN,x
    lda #15
    sta $d800,x
    dex
    bpl !-
    ldx #62
!:  lda balloon,x
    sta IMAGE,x
    dex
    bpl !-
    lda #$02                            // VIC bank 1
    sta $dd00
    lda #0
    sta $7fff
    sta $d020
    sta $d021
    sta $d017
    sta $d01b
    sta $d01c
    sta $d01d
    ldx #7
!:  lda #(IMAGE - $4000)/64
    sta SCREEN + $3f8,x
    lda colors,x
    sta $d027,x
    dex
    bpl !-
    lda #$ff
    sta $d015
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    jsr newframe
    lda #1
    sta $d01a
    asl $d019
    cli
main:                                   // instructions of different length, so jitter shows
    inc $fb
    bne main
    inc $c800,x
    jmp main
nmi:
    rti

copychar:                               // screen code A to character Y of the set at $fd
    sta $fb
    lda #0
    sta $fc
    .for (var i = 0; i < 3; i++) {
        asl $fb
        rol $fc
    }
    lda $fc
    ora #$d0
    sta $fc
    tya
    pha
    asl
    asl
    asl
    sta $f7                             // carry: characters 32-39
    lda $fe
    adc #0
    sta $fe
    lda $fd
    clc
    adc $f7
    sta $fd
    ldy #7
!:  lda ($fb),y
    sta ($fd),y
    dey
    bpl !-
    pla
    tay
    rts

newframe:
    inc angle
    ldx angle
    ldy #0
    .for (var c = 7; c >= 0; c--) {
        lda sine + c*24,x               // every column has its own place in the wave
        clc
        adc #c*36
        sta $d000 + c*2
        tya
        rol                             // the ninth bit
        tay
    }
    sty $d010
    lda #SPRY
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    lda #setval(0)
    sta $d018
    lda #$1b
    sta $d011
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    rts
.function setval(row) {                 // $D018: the screen, and character set row modulo 8
    .return ((SCREEN - $4000) >> 6) | (mod(row, 8) << 1)
}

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
stable:
    wait(DELAY)
lines:                          //! pal: line=52 cycle=54 hits>=100
    .for (var line = 53; line <= 250; line++) {
        .var row = floor((line - 51)/8)
        .var r = mod(line - SPRY - 1, 21)
        .var next = floor((line - SPRY - 1)/21) + 1
        .var n = 38
        .if (mod(line, 8) == 3) {       // first line of a text row: the next character set
            stx $d018                   // in cycle 14, before the first character is drawn
            .eval n -= 4
        }
        .if (mod(line, 8) == 2 && row < 24) {
            ldx #setval(row + 1)
            .eval n -= 2
        }
        .var job = 4                    // sprite line for the new Y
        .if (mod(line - r + job, 8) == 2) .eval job = 6
        .if (mod(line - r + job, 8) == 3) .eval job = 5
        .if (next == 1) .eval job = 9   // the program starts in line 53
        .if (r == job && next < 10) {
            ldy #SPRY + next*21
            .for (var c = 0; c < 8; c++) sty $d001 + c*2
            .eval n -= 34
        }
        wait(n)
        // The last line of a text row becomes a bad line in cycle 55. That is too late to read
        // characters, but in time to keep the display going.
        lda #(mod(line, 8) == 2 && row < 24 ? $1a : $1b)
        sta $d011
    }
last:                           //! pal: line=250 cycle=54 hits>=100
    jsr newframe
    asl $d019
finished:                       //! picture: images/text-no-bad-lines-1.png cycles=5000000
                                //! picture: images/text-no-bad-lines-2.png cycles=6600000
    pla
    tay
    pla
    tax
    pla
    rti

angle:  .byte 0
colors: .byte 7, 10, 13, 3, 14, 4, 8, 5
balloon:
    .byte %00000000, %01111111, %00000000
    .byte %00000001, %11111111, %11000000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11100111, %11100000
    .byte %00000111, %11011001, %11110000
    .byte %00000111, %11011111, %11110000
    .byte %00000111, %11011001, %11110000
    .byte %00000011, %11100111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000011, %11111111, %11100000
    .byte %00000010, %11111111, %10100000
    .byte %00000001, %01111111, %01000000
    .byte %00000001, %00111110, %01000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %10011100, %10000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %01001001, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00111110, %00000000
    .byte %00000000, %00011100, %00000000
    .encoding "screencode_upper"
text:
    .text "THIS IS TEXT, BUT THERE IS NO BAD LINE  "
    .text "FOR IT. THE VIC-II READS ONE ROW OF     "
    .text "CHARACTER CODES, 0 TO 39, AND SHOWS IT  "
    .text "25 TIMES. EACH TIME ANOTHER CHARACTER   "
    .text "SET IS SWITCHED ON, SO THE ROWS LOOK    "
    .text "DIFFERENT. ALL OTHER LINES HAVE THE SAME"
    .text "NUMBER OF CYCLES, ALSO WITH 8 SPRITES.  "
    .text "                                        "
    .align $100
sine:   .fill 512, round(46 + 22*sin(toRadians(i*360/256)))
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that uses the character ROM: 0 wrong pixels at 6 moments. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `DELAY` = 885.

## links
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- a giant object over normal text: [../sprites/giant-object.md](../sprites/giant-object.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- the rule: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.5, "Doubled text lines"
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
