// Explained in effects/text-animation.md: Water, fire and a pulsing menu line with two writes per frame: $D018 and $D022.
// Text that moves without being redrawn: a pulsing line with $D022, water and fire with $D018.
BasicUpstart2(start)
//! run: cycles=8000000

.const SETS  = $2000                    // four character sets, 2048 bytes apart
.const WATER = 27                       // characters 27 to 29 get new shapes
.const FLAME = 28
.const STICK = 29
.const count = $fb

* = $0810
start:
    sei
    lda #$33                            // character ROM instead of I/O
    sta $01
    ldx #0
!:  .for (var s = 0; s < 4; s++) {      // ECM has 64 characters: 512 bytes of each set
        lda $d000,x
        sta SETS + s*$800,x
        lda $d100,x
        sta SETS + s*$800 + $100,x
    }
    inx
    bne !-
    lda #$37
    sta $01
    ldx #23                             // the three new characters, different in each set
!:  .for (var s = 0; s < 4; s++) {
        lda shapes + s*24,x
        sta SETS + s*$800 + WATER*8,x
    }
    dex
    bpl !-
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        lda screen + p*250,x
        sta $0400 + p*250,x
        lda colors + p*250,x
        sta $d800 + p*250,x
    }
    inx
    cpx #250
    bne !-
    stx count
    lda #0
    sta $d020
    sta $d021
    lda #$5b                            // extended color mode
    sta $d011
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                                    //! pal: line=251 hits>=100
                                        //! picture: images/text-animation-1.png cycles=8000000
                                        //! picture: images/text-animation-2.png cycles=8320000
    asl $d019
    inc count
    lda count
    lsr
    lsr
    and #15
    tax
    lda pulse,x                         // the background of codes 64-127
    sta $d022
    lda count
    lsr
    lsr
    lsr
    and #3
    tax
    lda sets,x                          // the next character set every 8 frames
    sta $d018
done:                                   //! pal: line=252 hits>=100
    jmp $ea81

pulse: .byte 11, 11, 4, 4, 14, 14, 3, 3, 3, 3, 14, 14, 4, 4, 11, 11
sets:  .fill 4, $10 | (SETS / $400 + i * 2)

shapes:
.for (var s = 0; s < 4; s++) {
    .for (var y = 0; y < 8; y++) {      // water: two waves that move to the left
        .var b = 0
        .for (var x = 0; x < 8; x++) {
            .var top = 2 + round(1.4 * sin(toRadians((x + s * 2) * 45)))
            .eval b = b * 2 + (y >= top && (y < top + 2 || mod(x + s * 2 + y * 3, 4) != 0) ? 1 : 0)
        }
        .byte b
    }
    .var flames = List().add(            // one flame for each set
        List().add($08, $08, $1c, $2c, $3e, $36, $3e, $1c),
        List().add($10, $18, $18, $3c, $34, $7e, $3e, $1c),
        List().add($04, $10, $1c, $3c, $3e, $36, $3c, $1c),
        List().add($10, $08, $1c, $38, $3e, $3e, $36, $1c))
    .fill 8, flames.get(s).get(i)
    .fill 8, i < 7 ? $18 : $3c          // the stick is the same in all sets
}

.const lines = Hashtable().put(6, "THE LAKE", 10, "  START A NEW GAME  ", 12, "  LOAD A GAME       ", 14, "  TURN MUSIC OFF    ")
.function code(r, c) {                   // what stands in row r, column c
    .if (r > 19) .return WATER
    .if ((r == 8 || r == 9) && (c == 5 || c == 34)) .return r == 8 ? FLAME : STICK
    .if (!lines.containsKey(r)) .return 32
    .var line = lines.get(r)
    .var x = c - floor((40 - line.size()) / 2)
    .if (x < 0 || x >= line.size()) .return 32
    .var letters = " ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    .for (var k = 1; k < 27; k++) .if (line.charAt(x) == letters.charAt(k)) .return k + (r == 10 ? 64 : 0)
    .return 32 + (r == 10 ? 64 : 0)     // codes 64-127 have the background of $D022
}
screen: .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte code(r, c)
colors: .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte r > 19 ? (r == 20 ? 14 : 6) : (c == 5 || c == 34 ? (r == 8 ? 7 : 9) : 1)
