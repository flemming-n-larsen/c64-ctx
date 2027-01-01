// Explained in effects/line-crunch.md: Move a whole bitmap up and down any distance, without copying it.
BasicUpstart2(start)
//! run: cycles=9000000

.const PICTURE = $38            // $D011: bitmap, 25 rows
.const BLACK   = $78            // the same with ECM: a mode that does not exist, all black

* = $1000
start:
    sei
    lda #$35                    // BASIC and KERNAL off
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
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #$38                    // colors at $0C00, bitmap at $2000
    sta $d018
    lda #0
    sta $d020
    sta phase
    jsr prepare
    lda #44
    sta $d012
    lda #BLACK+3
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *
nmi:
    rti

    .align $100
irq1:
    pha
    txa
    pha
    tya
    pha
    lda #<irq2                  // a second interrupt on the next line, to start at a fixed cycle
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
stable:                         //! pal: line=46 cycle=3 hits>=100
    ldx #11
!:  dex
    bne !-
    bit $00
    ldy #0
line:                           // exactly 63 cycles, from line 47
    lda table,y
write:                          //! pal: line=47-141 cycle=5 hits>=5000
    sta $d011                   // crunch, wait, or start the picture
    ldx #9
!:  dex
    bne !-
    iny
    cpy count
    bne line

    lda last                    // 0: the picture goes on to the lower border
    beq prepared
!:  cmp $d012
    bne !-
    ldx #8                      // black after the last line of the picture, before the next row
!:  dex
    bne !-
    lda $d011
    ora #$40
    nop
    nop
off:                            //! pal: line=80-248 cycle=54-60 hits>=50
    sta $d011
prepared:
    lda #251
!:  cmp $d012
    bne !-
    inc phase
    jsr prepare
frame:                          //! pal: line=253-291 hits>=100
                                //! picture: images/line-crunch-1.png cycles=3850000
                                //! picture: images/line-crunch-2.png cycles=6400000
    lda #BLACK+3
    sta $d011
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #44
    sta $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
    rti

// The values for $D011 in the next frame.
prepare:
    ldx phase
    lda lasts,x
    sta last
    lda counts,x
    sta count
    lda rows,x                  // rows to take away
    sta crunched
    ldy #0
!:  cpy crunched
    beq wait
    tya                         // line 48+y is a bad line when it begins...
    and #7
    ora #BLACK
    sta table,y                 // ...until the next value is written
    iny
    bne !-
wait:
    iny                         // no bad line: YSCROLL is that of a line further down
    cpy count
    beq begin
    tya
    clc
    adc #1
    and #7
    ora #BLACK
    sta table-1,y
    jmp wait
begin:
    tya                         // the picture starts on line 46+count
    clc
    adc #46
    and #7
    ora #PICTURE
    sta table-1,y
    rts

phase:    .byte 0
count:    .byte 0
last:     .byte 0
crunched: .byte 0
    .align $100
table:    .fill 256, 0

// Where the picture is in each frame of the movement: from 170 lines above its normal place to
// 90 lines below it. At 170 the last text row is all that is left.
.const up    = List()
.for (var i = 0; i < 256; i++) .eval up.add(round(40 + 130*sin(toRadians(i*360/256))))
.function crunch(p) { .return p <= 3 ? 0 : ceil((p-3)/7) }
.function first(p)  { .return 51 + 8*crunch(p) - p }
.function end(p)    { .return first(p) + 8*(25-crunch(p)) - 1 }
rows:     .fill 256, crunch(up.get(i))
counts:   .fill 256, first(up.get(i)) - 46
lasts:    .fill 256, end(up.get(i)) > 249 ? 0 : end(up.get(i))

// ---- the picture: mountains in front of the evening sky, 40 x 25 cells and 24 more ----
.const sky = List().add(6,6,6,4,4,4,2,2,2,8,8,8,10,10,7,7)     // one color for each row
.function edge(x) {                     // height of the mountains, the same at both ends
    .const a = toRadians(x*360/320)
    .return round(84 - 18*sin(2*a+1) - 13*sin(5*a) - 4*sin(13*a+2))
}
.function pixel(x, y) {
    .if (y >= 128) .eval y = min(127, 255-y + round(1.4*sin(y*1.9)))    // the lake is a mirror
    .return y >= edge(mod(x+320, 320)) ? 1 : 0
}
.function color(cell) {
    .const row = mod(floor(cell/40), 25)
    .return sky.get(row < 16 ? row : max(0, 31-row))               // pixels 1 are black
}
* = $0c00 "colors"
colors: .fill 1024, color(i)
* = $2000 "bitmap"
.for (var c = 0; c < 1024; c++) .for (var y = 0; y < 8; y++) {
    .var b = 0
    .for (var x = 0; x < 8; x++) .eval b = b*2 + pixel(mod(c,40)*8+x, floor(c/40)*8+y)
    .byte b
}
