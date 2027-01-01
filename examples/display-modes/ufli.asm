// Explained in display-modes/ufli.md: UFLI: hires bitmap with a bad line every two lines, over six wide sprites; tested code.
// UFLI: hires bitmap, new colors every two lines, and six wide sprites under it (PAL).
BasicUpstart2(start)
//! run: cycles=9000000

.const DELAY = 204
.const WINDOW = 48                  // free cycles on every second line
.const LINE  = $2d                  // irq1; stable point two lines later
.const FIRST = 51                   // first line of the picture
.const SPRY  = 49                   // sprite rows change on lines 50, 52, 54, ...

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
    ldx #11                         // six sprites side by side, 48 pixels each
!:  lda spritex,x
    sta $d000,x
    dex
    bpl !-
    ldx #5
!:  lda spritecolor,x
    sta $d027,x
    dex
    bpl !-
    lda #%00100000                  // sprite 5 starts at X = 288
    sta $d010
    lda #%00111111
    sta $d015
    sta $d017                       // double height: every row is shown on two lines
    sta $d01b                       // under the picture
    sta $d01d                       // double width
    lda #0
    sta $d01c
    lda #$3b                        // bitmap on, YSCROLL 3: line 51 is a normal bad line
    sta $d011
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
    lda #SPRY                       // set here: earlier, the sprites would also start in line 305
    .for (var i = 0; i < 6; i++) sta $d001 + i*2
    wait(DELAY)
rows:                               // line 51 has its normal bad line now//! pal: line=51 cycle=11 hits>=200
    .for (var p = 0; p < 100; p++) {
        // second line of pair p: 48 cycles
        .var free = WINDOW
        lda #matrix(p + 1) << 4 | $48
        sta $d018                   // colors and sprite pointers for the next pair
        .eval free -= 6
        .if (mod(p, 20) >= 16 && p < 96) {
            // Matrix of this pair is not needed for three pairs: next set of sprites
            .for (var c = 0; c < 6; c++) {
                lda #sprite(p + 4, c)
                sta $53f8 + matrix(p)*$400 + c
            }
            .eval free -= 36
        }
        .if (newy(p) != 0) {
            lda #newy(p)
            .for (var i = 0; i < 6; i++) sta $d001 + i*2
            .eval free -= 26
        }
        .if (mod(p, 4) == 3) {
            lda #$3b                // the next line gets a normal bad line
            sta $d011
            .eval free -= 6
        }
        wait(free)
        // first line of pair p + 1: 9 cycles before the VIC-II may take the bus
        .if (p >= 98) {
            wait(48)                // no bad line after line 247
        } else .if (mod(p, 4) == 3) {
            wait(5)
        } else {
            wait(2)
            lda #$38 | mod(FIRST + 2*p + 2, 8)
            sta $d011               // bad line, but after cycle 14: the row goes on
        }
    }
frameend:                       //! pal: line=251 hits>=200
                                //! image: pal=e5f04c9aad71818c
                                //! picture: images/ufli.png
                                //! zoom: images/ufli-zoom.png from=images/ufli.png area=56,35,16,8 scale=16 grid=8x2
    .for (var p = 0; p < 4; p++) .for (var c = 0; c < 6; c++) {
        lda #sprite(p, c)           // pointers for the top again
        sta $53f8 + matrix(p)*$400 + c
    }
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

spritex:                            // columns 3-38
    .fill 12, mod(i, 2) == 0 ? <(48 + 24*i) : 0
spritecolor:
    .byte 2, 5, 6, 7, 4, 3

// ---- picture ----
.function matrix(p) { .return mod(p, 4) }
// 60 sprites: a new set of 12 every 40 lines. In a set, pairs use two groups of 6 in turn.
.function sprite(p, c) { .return floor(p / 20)*12 + mod(p, 2)*6 + c }
// The Y registers move 42 lines down in these pairs.
.function newy(p) {
    .if (p == 5)  .return SPRY + 42
    .if (p == 26) .return SPRY + 84
    .if (p == 48) .return SPRY + 126
    .if (p == 68) .return SPRY + 168
    .return 0
}
// One sprite byte is two characters wide. The dot moves on every line.
.function under(y) { .return mod(y, 2) == 0 ? %00010001 : %00100010 }

.var sprites = List()
.for (var i = 0; i < 60*64; i++) .eval sprites.add(0)
.for (var p = 0; p < 100; p++) .for (var c = 0; c < 6; c++) .for (var l = 0; l < 2; l++) .for (var i = 0; i < 3; i++) {
    .eval sprites.set(sprite(p, c)*64 + mod(p + l, 21)*3 + i, under(2*p + l))
}
* = $4000 "Sprites"
    .fill sprites.size(), sprites.get(i)
.for (var m = 0; m < 4; m++) {
    * = $5000 + m*$400 "Matrix"
    .for (var i = 0; i < 1000; i++) {
        .var c = mod(mod(i, 40) + floor(i / 40)*4 + m, 16)
        .byte c << 4 | mod(c + 8, 16)
    }
}
* = $6000 "Bitmap"
    .fill 8000, %11110000
