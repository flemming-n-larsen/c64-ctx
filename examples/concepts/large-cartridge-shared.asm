// Explained in concepts/large-cartridges.md: Write a CRT file, and show pictures that lie across several banks. For #import.
#importonce

.const PICTURE_PAGES = 40       // 32 for the bitmap, 4 for the screen, 4 for the colors
.const PICTURES = 3

// ---- the file: numbers have their high byte first ----
.macro CrtHeader(type, exrom, game, name) {
    .encoding "ascii"
    .text "C64 CARTRIDGE   "
    .byte 0, 0, 0, $40, 1, 0, >type, <type, exrom, game, 0, 0, 0, 0, 0, 0
    .text name
    .fill 32 - name.size(), 0
}
.macro Chip(kind, bank, address) {      // kind 0 = ROM, 2 = flash; then 8 KB of data
    .encoding "ascii"
    .text "CHIP"
    .byte 0, 0, $20, $10, 0, kind, >bank, <bank, >address, <address, $20, 0
}

// ---- the data: three pictures after each other, each from the start of a page ----
.const kla = LoadBinary("../drive/picture.kla", BF_KOALA)
.const night = List().add(0, 15, 9, 14, 6, 11, 0, 10, 2, 9, 8, 0, 11, 5, 4, 12)     // another color for each
.const plain = List().add(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
.const stream = List()
.const sums = List()
.for (var p = 0; p < PICTURES; p++) {
    .var map = p == 1 ? night : plain
    .var sum = 0
    .for (var i = 0; i < $2000; i++) {
        .var b = 0
        .var row = floor(i / 320)
        .var line = i & 7
        .if (i < 8000) .eval b = kla.getBitmap(p > 0 ? i : (24 - row) * 320 + i - row * 320 + 7 - 2 * line)
        .eval stream.add(b)
        .eval sum = sum + (b & $ff)     // the first picture is upside down
    }
    .eval sums.add(sum & $ffff)
    .for (var i = 0; i < 1024; i++) {
        .var from = p == 0 ? (24 - floor(i / 40)) * 40 + mod(i, 40) : i
        .if (i < 1000) .eval stream.add(map.get((kla.getScreenRam(from) >> 4) & 15) * 16 + map.get(kla.getScreenRam(from) & 15))
        else .eval stream.add(map.get(kla.getBackgroundColor() & 15))
    }
    .for (var i = 0; i < 1024; i++) {
        .var from = p == 0 ? (24 - floor(i / 40)) * 40 + mod(i, 40) : i
        .eval stream.add(i < 1000 ? map.get(kla.getColorRam(from) & 15) : 0)
    }
}
.macro Part(number) {           // 8 KB of the pictures, for one chip packet
    .fill $2000, number * $2000 + i < stream.size() ? stream.get(number * $2000 + i) : $ff
}

// ---- the program: it runs in RAM, since each bank takes the place of the one before ----
.macro Program(LAST_PAGE, CODE_BANK, OFF_REGISTER, OFF) {
main:
    lda #$3f
    sta $dd02
    lda #$03
    sta $dd00
    lda #0
    sta $d015
    sta $d020
    lda #$18
    sta $d016
    sta $d018
    ldx #0
    stx number
show:
    lda #$0b                    // no picture while it is copied
    sta $d011
    ldx number
    lda banks,x                 // where the picture begins
    sta bank
    lda pages,x
    sta from+1
    lda #$20
    ldy #32
    jsr copy                    // the bitmap goes on into the next bank
    lda #$04
    ldy #4
    jsr copy
    lda #$d8
    ldy #4
    jsr copy
    lda $0400 + 1000
    sta $d021
    lda #$3b
    sta $d011

    lda #CODE_BANK              // a routine that runs in a bank of its own
    sta $de00
    jsr SUM                     // A and X = sum of the bitmap
    ldy number
    cmp sumlow,y
    bne bad
    txa
    cmp sumhigh,y
    bne bad

    ldx #25                     // half a second
!:  lda #251
    cmp $d012
    bne *-3
    cmp $d012
    beq *-3
    dex
    bne !-
    inc number
    lda number
    cmp #PICTURES
    bne show

    lda #$5a                    // writes go to the RAM below the cartridge
    sta $8000
    lda $8000
    cmp #$5a
    beq bad
    lda #OFF                    // the cartridge off: now this RAM can be read
    sta OFF_REGISTER
    lda $8000
    cmp #$5a
    bne bad
    jmp end
bad:
    lda #2
    sta $d020
    jmp *

// Copy Y pages to page A, from wherever the last copy ended
copy: {
    sta to+1
next:
    lda bank
    sta $de00
    ldx #0
!:  lda from: $8000,x
    sta to: $2000,x
    inx
    bne !-
    inc to+1
    inc from+1
    lda from+1
    cmp #LAST_PAGE + 1
    bne same
    lda #$80                    // the end of the bank: go on at the start of the next one
    sta from+1
    inc bank
same:
    dey
    bne next
    rts
}
.label from = copy.from
bank:    .byte 0
number:  .byte 0
.label PAGES = LAST_PAGE - $7f
banks:   .fill PICTURES, 1 + floor(i * PICTURE_PAGES / PAGES)
pages:   .fill PICTURES, $80 + mod(i * PICTURE_PAGES, PAGES)
sumlow:  .fill PICTURES, <sums.get(i)
sumhigh: .fill PICTURES, >sums.get(i)
end:
}

.label SUM = $8000
.macro Sum() {                  // for the bank with code: A and X = sum of $2000-$3fff
    lda #0
    sta $02
    sta $03
    sta $04
    lda #$20
    sta $05
    ldy #0
!:  clc
    lda ($04),y
    adc $02
    sta $02
    bcc *+4
    inc $03
    iny
    bne !-
    inc $05
    lda $05
    cmp #$40
    bne !-
    lda $02
    ldx $03
    rts
}
