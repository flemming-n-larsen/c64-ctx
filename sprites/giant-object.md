---
type: reference
domain: sprites
granularity: recipe
verified: vice
summary: "Fly an object of 56 sprites over a text screen, up and down too, over bad lines; tested."
keywords: [giant sprite, huge sprite object, sprite bad line, flying object, sprites over text]
---

## facts
- Eight sprites side by side, used again in seven rows, make an object of 192 × 147 pixels. It moves in all directions over a normal text screen.
- The top and bottom borders are open, so it can go into them.
- It is one picture in 56 parts. All parts must change on time, or a stripe of the object is wrong.

## pictures
| one moment | later |
|---|---|
| ![A giant yellow balloon with the C= sign over lines of text](../images/giant-object-1.png) | ![The balloon at another place, partly in the top border](../images/giant-object-2.png) |

## facts — the problem: bad lines
- A new row needs new image pointers on one exact line, the last line of the row above. One write to `$D018` changes all eight, from a second screen with the same text; see [big-objects.md](big-objects.md).
- When the object moves up and down, that line is sometimes a bad line. With eight sprites the CPU then has one cycle left, and the write comes too late.
- Rows are 21 lines apart and bad lines 8. So with several rows, nearly every height has a row that meets one.

## facts — the solution: change earlier
- The pointers may change some lines too early, if the new images hold the end of the row above in their last lines. The VIC-II reads line 20 of the sprite from the new image; it must look like line 20 of the old one.
- Those lines of the new image are free: its own last lines are shown by the row after it, which also comes early.

| lines of an image | normal | changed 1 line early | changed 2 lines early |
|---|---|---|---|
| 0–18 | own row | own row | own row |
| 19 | own row | own row | **row above** |
| 20 | own row | **row above** | **row above** |

- Further down the object the change may come earlier, but never later again. Two lines are enough for seven rows.
- After the last row one more change shows the end of that row.
- The assembler works out which images are needed: 16 rows instead of 7.

## constraints
- **Side borders are closed.** To open them, a write must come on an exact cycle in every line, and on a bad line with eight sprites the CPU stands still then. The object can go behind the side borders, but is not seen there. Without text it can: [giant-object-borders.md](giant-object-borders.md).
- **Two screens** with the same text are needed, 2 KB. Color RAM is shared.
- **Memory:** 128 images take 8 KB, `$2000`–`$3FFF`.
- **All eight sprites** are used on the lines of the object. No other sprites fit there.
- **Height:** Y of the last change, `y + 147`, must be below line 248, where the bottom border is opened. In the example y goes from 26 to 98.
- **X below 256** for the first sprite. For places further left or right, handle the ninth bit for each sprite.
- Other interrupts must not delay the changes.
- The object has one color in the example.

## examples
```kickass
// A giant balloon, 192 x 147 pixels, flies over a normal text screen: 56 sprites from eight.
// It moves freely in both directions, over bad lines too (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const ROWS = 7
.const TOP  = 8                         // line for the work of each frame
.const PTR  = $80                       // images from $2000
.const xx   = $20                       // zero page: X of the first sprite
.const seam = $21                       // next row to start, 0-7
.const next = $22                       // $D018 for that row
.const rowy = $28                       // Y of each row; also the last line of the row before
.const line = $30                       // line where the pointers of each row are switched on
.const img  = $38                       // first image of each row

// The pointers of row k are due on line rowy(k). When that is a bad line, eight sprites leave no
// time for it. Then the switch is made s lines earlier, and the last s rows of the new images
// hold the end of the row above. s never gets smaller further down. After the last row comes
// one more switch, for the end of that row.
.function early(y, k) {                 // y = sprite Y of the first row
    .var s = 0
    .for (var j = 1; j <= k; j++) {
        .if (mod(y + 21*j - s, 8) == 3) .eval s++
    }
    .return s
}
.var need = List()                      // row*4 + s: the image rows that are needed at all
.for (var y = 0; y < 8; y++) {
    .for (var k = 0; k <= ROWS; k++) {
        .var found = k == ROWS && early(y, k) == 0      // nothing left to show
        .for (var j = 0; j < need.size(); j++) .if (need.get(j) == k*4 + early(y, k)) .eval found = true
        .if (!found) .eval need.add(k*4 + early(y, k))
    }
}
.function image(y, k) {
    .for (var j = 0; j < need.size(); j++) .if (need.get(j) == k*4 + early(y, k)) .return PTR + j*8
    .return 0
}
.print "image rows: " + need.size()

* = $4000
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    ldx #0
!:  .for (var p = 0; p < 4; p++) {      // the same text on two screens
        .var o = p == 3 ? 744 : p*256
        lda text + o,x
        sta $0400 + o,x
        sta $0c00 + o,x
        lda #11
        sta $d800 + o,x
    }
    inx
    bne !-
    stx $3fff                           // shown in the open top and bottom border
    stx $d020
    stx $d021
    stx $d017
    stx $d01b
    stx $d01c
    stx $d01d
    ldx #7
!:  lda #7
    sta $d027,x
    dex
    bpl !-
    lda #$ff
    sta $d015
    jsr settop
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

settop:
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    lda #TOP
    sta $d012
    lda #$1b
    sta $d011
    rts

top:                                    // once per frame, above the balloon
    pha
    txa
    pha
    tya
    pha
    inc anglex
    lda angley
    clc
    adc #3
    sta angley
    tax
    lda siney,x
    sta rowy
    and #7
    tay                                 // Y = sprite Y modulo 8: which images, which lines
    .for (var k = 0; k <= ROWS; k++) {
        lda images + k*8,y
        sta img + k
        .if (k > 0) {
            lda rowy + k - 1
            clc
            adc #21
            sta rowy + k
            sec
            sbc earlier + k*8,y
        } else {
            lda rowy
        }
        sta line + k
    }
    ldx anglex
    lda sinex,x
    sta xx
    ldy #0                              // Y collects the ninth bits
    .for (var c = 0; c < 8; c++) {
        sta $d000 + c*2
        .if (c < 7) {
            clc
            adc #24
            bcc !+
            ldy #(%11111110 << c) & $ff // all sprites further right are above 255 too
        !:
        }
    }
    sty $d010
    lda rowy
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
    lda img
    clc
    .for (var c = 0; c < 8; c++) {      // first row: screen $0400
        sta $07f8 + c
        adc #1
    }
    lda #$14
    sta $d018
    sta next
    lda #$1b                            // 25 rows again
    sta $d011
    lda #0
    sta seam
    lda line
    sta $d012
    lda #<switch
    sta $fffe
    lda #>switch
    sta $ffff
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti

switch:                                 // all eight pointers change with one write
    pha
    lda next
    sta $d018
    eor #$20
    sta next
    txa
    pha
    ldx seam
    cpx #ROWS
    bne !+
    jmp last
!:  lda rowy,x                          // wait until the VIC-II has started the new row
!:  cmp $d012
    bcs !-
    cpx #ROWS - 1                       // no row comes after the last one
    beq !+
    lda rowy + 1,x                      // Y for the row after it
    .for (var c = 0; c < 8; c++) sta $d001 + c*2
!:
    lda next                            // its pointers, in the screen that is not shown
    and #$20
    bne second
    lda img + 1,x
    clc
    .for (var c = 0; c < 8; c++) {
        sta $07f8 + c
        adc #1
    }
    jmp ready
second:
    lda img + 1,x
    clc
    .for (var c = 0; c < 8; c++) {
        sta $0ff8 + c
        adc #1
    }
ready:
    inc seam
    lda line + 1,x
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti
last:
    lda #248
    sta $d012
    lda #<bottom
    sta $fffe
    lda #>bottom
    sta $ffff
    asl $d019
    pla
    tax
    pla
    rti

bottom:                                 // 24 rows now: the bottom and top border stay open
    pha
    lda #$13
    sta $d011
    lda #TOP
    sta $d012
    lda #<top
    sta $fffe
    lda #>top
    sta $ffff
    asl $d019
finished:                       //! pal: line=248 hits>=100
                                //! picture: images/giant-object-1.png cycles=6400000
                                //! picture: images/giant-object-2.png cycles=7600000
    pla
    rti

anglex: .byte 0
angley: .byte 0
images:  .for (var k = 0; k <= ROWS; k++) .fill 8, image(i, k)
earlier: .for (var k = 0; k <= ROWS; k++) .fill 8, early(i, k)
    .align $100
sinex:  .fill 256, round(88 + 64*sin(toRadians(i*360/256)))
siney:  .fill 256, round(62 + 36*sin(toRadians(i*360/256)))
    .encoding "screencode_upper"
text:
.for (var r = 0; r < 25; r++) {
    .if (mod(r, 3) == 1) .text "   A NORMAL TEXT SCREEN, BAD LINES TOO  "
    else .fill 40, $20
}

.function balloon(x, y) {               // the balloon of the page big-objects.md
    .var dx = abs(x - 47.5)
    .var r  = sqrt(pow(dx, 2) + pow(y - 32.5, 2))
    .if (y > 73) .return dx < 8 && y < 83 && (y < 75.5 || y > 76.5) ? 1 : 0
    .if (y > 64) .return abs(dx - 8.5 + (y - 64)*0.15) < 0.7 ? 1 : 0
    .if (r > 32.5 && (y < 48 || dx > 28.5 - (y - 48)*1.17)) .return 0
    .var u = (x - 47.5)/0.28 + 65
    .var v = abs(y - 31.5)/0.28
    .var c = sqrt(pow(u - 61, 2) + pow(v, 2))
    .if (c > 32 && c < 61 && u < 78) .return 0
    .if (u >= 78 && v > 3 && v < 27 && u < 103 + v) .return 0
    .return 1
}

.function dot(u, v) {
    .return balloon((u + 0.5 - 96)/1.75 + 47.5, (v + 0.5)/1.75 - 0.5)
}
* = $2000
IMAGES:
.for (var n = 0; n < need.size(); n++) {
    .var row = floor(need.get(n)/4)
    .var s = mod(need.get(n), 4)
    .for (var col = 0; col < 8; col++) {
        .for (var i = 0; i < 63; i++) {
            .var l = floor(i/3)
            .var v = l > 20 - s ? row*21 + l - 21 : row*21 + l      // the last s rows: from above
            .var b = 0
            .for (var p = 0; p < 8; p++) .eval b = b*2 + dot(col*24 + mod(i, 3)*8 + p, v)
            .byte b
        }
        .byte 0
    }
}
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model: 0 wrong pixels for all 73 heights, and at 12 moments of the flight. The test does not repeat this, because the picture moves.
- Without early changes, 12 of 16 heights gave wrong pixels.
- The test was seen to fail on a copy that opens the bottom border on line 247.

## links
- pointers changed without a hurry, with two screens: [behind-text.md](behind-text.md)
- the whole picture covered, side borders too, but without text: [full-screen.md](full-screen.md)
- a smaller object, four sprites wide: [big-objects.md](big-objects.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- shape of the C= sign: Wikimedia Commons, [Commodore C= logo.svg](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg)
