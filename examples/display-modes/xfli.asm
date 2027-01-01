// Explained in display-modes/xfli.md: XFLI: hires FLI over eight multicolor sprites, with a new sprite color every second line.
// XFLI: hires FLI over eight multicolor sprites, 192 x 167 pixels. A new sprite color on
// most lines (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 220
.const COL   = 16                   // left column of the picture
.const LINES = 167
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 52                   // first line of the picture
.const SPRY  = FIRST - 1

.macro wait(n) {                    // n cycles, n = 0 or n >= 2
    .if (mod(n, 2) == 1) { bit $00 }
    .fill floor((n - mod(n, 2) * 3) / 2), $ea
}

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #$02                        // VIC bank $4000-$7FFF
    sta $dd00
    lda #0
    sta $d020
    sta $d021
    lda #$08                        // hires
    sta $d016
    lda #%11111111                  // side by side, 24 pixels each
    sta $d015
    sta $d017                       // double height
    sta $d01b                       // under the picture
    sta $d01c                       // multicolor
    lda #0
    sta $d01d
    lda #%11100000
    sta $d010
    ldx #9
!:  lda startcolor,x
    sta $d025,x
    dex
    bpl !-
    .for (var i = 0; i < 8; i++) {
        lda #<(24 + COL*8 + i*24)
        sta $d000 + i*2
    }
    lda #$3b                        // bitmap on; line 51 is a normal bad line
    sta $d011
    lda #$08                        // matrix 0
    sta $d018
    lda #LINE
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
main:                               // irregular load, so jitter is not hidden
    inc count
    bne main
    inc $3000,x
    jmp main
count:  .byte 0
nmi:
    rti

    .align $100
irq1:
    pha
    txa
    pha
    lda #<irq2
    sta $fffe
    lda #>irq2
    sta $ffff
    inc $d012
    asl $d019
    tsx
    cli
    .fill 14, $ea
irq2:
    txs
    ldx #$08
!:  dex
    bne !-
    bit $00
    lda $d012
    cmp $d012
    beq stable
stable:                         //! pal: line=47 cycle=3 hits>=200
    lda #$3b
    sta $d011
    lda #SPRY
    .for (var i = 0; i < 8; i++) sta $d001 + i*2
    wait(DELAY)
rows:                           //! pal: line=51 cycle=11 hits>=200
    .for (var y = 0; y < LINES; y++) {      // 16 cycles per line are free, 11-26
        .if (loads(y)) {
            ldx #value(y + 1)
            nop
        } else .if (register(y) != 0) {
            stx register(y)         // before the beam reaches the picture
        } else {
            nop
            nop
        }
        lda #matrix(y + 1) << 4 | $08
        sta $d018
        lda #$38 | mod(FIRST + y, 8)
        sta $d011                   // the bad line starts here, at column 12
    }
    lda #$7b                        // ECM with bitmap: black below the picture
    sta $d011
    lda #$08
    sta $d018
frameend:                       //! pal: line=219 hits>=200
                                //! image: pal=286cd2bcd1994be0
                                //! picture: images/xfli.png
                                //! zoom: images/xfli-zoom.png from=images/xfli.png area=160,45,32,16 scale=8 grid=8x8
    ldx #9                          // colors for the top again
!:  lda startcolor,x
    sta $d025,x
    dex
    bpl !-
    lda #<irq1
    sta $fffe
    lda #>irq1
    sta $ffff
    lda #LINE
    sta $d012
    asl $d019
    pla
    tax
    pla
    rti


.function matrix(y) { .return mod(y, 8) }

startcolor: .fill 10, i + 1             // $d025-$d02e

// ---- what the 4 cycles of each line are used for, in a pattern of 42 lines ----
// line 0: load the new Y; 1-8: move the sprites 42 lines down; 9-41: load a color, store it, ...
.function loads(y) { .var n = mod(y, 42); .return n == 0 || (n > 8 && mod(n, 2) == 1) }
.function number(y) { .return floor(y / 42)*16 + (mod(y, 42) - 10) / 2 }
.function register(y) {
    .var n = mod(y, 42)
    .if (n == 0 || loads(y)) .return 0
    .if (n <= 8) .return y < 126 ? $d001 + (n - 1)*2 : 0
    .return $d025 + mod(number(y), 10)
}
.function value(y) {
    .if (mod(y, 42) <= 8) .return SPRY + (floor(y / 42) + 1)*42
    .return mod(number(y)*3 + 2, 16)
}

// ---- memory: 64 sprites in the parts of the bitmap and of matrix 1-7 that are not seen ----
.var blocks = List()
.for (var m = 1; m < 8; m++) .eval blocks.add(m*16 + 14)
.for (var b = $80; b < $100; b++) {
    .var a = (b - $80)*64
    .var ok = true
    .for (var i = a; i < a + 64; i++) {
        .var c = mod(floor(i / 8), 40)
        .if (i >= 8000 || (i < 21*320 && c >= COL && c < COL + 24)) .eval ok = false
    }
    .if (ok && blocks.size() < 64) .eval blocks.add(b)
}
.errorif blocks.size() < 64, "no room for the sprites"

// ---- picture ----
.function under(y) { .return mod(floor(y / 2), 2) == 0 ? %00011011 : %00000111 }

.var bank = List()
.for (var i = 0; i < $4000; i++) .eval bank.add(0)
.for (var m = 0; m < 8; m++) .for (var i = 0; i < 8; i++) .eval bank.set(m*$400 + $3f8 + i, blocks.get(m*8 + i))
.for (var y = 0; y < LINES; y++) .for (var c = 0; c < 24; c++) {
    .var row = floor((y + 1) / 8)
    .eval bank.set(matrix(y + 1)*$400 + row*40 + COL + c, mod(c + y, 16) << 4 | mod(c + y + 8, 16))
    .eval bank.set($2000 + row*320 + (COL + c)*8 + mod(y + 1, 8), %11000000)
    .var o = matrix(y)*8 + floor(c / 3)                     // sprite pointers come from the line before
    .eval bank.set(blocks.get(o)*64 + mod(floor(y / 2), 21)*3 + mod(c, 3), under(y))
}
* = $4000
    .fill $4000, bank.get(i)
