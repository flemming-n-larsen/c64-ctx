// Explained in effects/3d-dots.md: 144 dots that fly towards you, 50 pictures per second: one piece of code for each dot.
// 3D dots: 144 stars that fly towards you, 50 pictures per second.
BasicUpstart2(start)
//! run: cycles=9000000

.const DOTS   = 144
.const SPEED  = 2
.const WINDOW = $3800                   // 16 columns of 128 lines, as characters
.const ptr  = $fb                       // the low byte is always 0
.const time = $fd

.const olds = List()                    // where the address of each old dot is

.const place = List()                   // x and y from -127 to 127, not in the middle
.var r = 4711
.while (place.size() < DOTS * 2) {
    .eval r = mod(r * 69069 + 12345, 65536)
    .var x = mod(floor(r / 16), 255) - 127
    .eval r = mod(r * 69069 + 12345, 65536)
    .var y = mod(floor(r / 16), 255) - 127
    .if (abs(x) + abs(y) > 20) .eval place.add(x, y)
}

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
    stx ptr
!:  lda #0                              // character 0 to 255 are the window
    .for (var p = 0; p < 8; p++) sta WINDOW + p*$100,x
    lda #0                              // around it: black on black
    .for (var p = 0; p < 4; p++) sta $d800 + p*$100,x
    inx
    bne !-
    ldx #15
!:  .for (var r = 0; r < 16; r++) {
        txa
        asl
        asl
        asl
        asl
        ora #r
        sta $0400 + (r + 4)*40 + 12,x
        lda #1
        sta $d800 + (r + 4)*40 + 12,x
    }
    dex
    bmi !+
    jmp !-
!:  lda #$1e                            // characters at $3800
    sta $d018
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #211                            // the first line below the window
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                                    //! pal: line=212 hits>=200
                                        //! picture: images/3d-dots-1.png cycles=9000000
                                        //! picture: images/3d-dots-2.png cycles=9200000
    asl $d019
    lda time
    sec
    sbc #SPEED
    sta time
    jmp dots
ready:                                  //! pal: line=55-64 hits>=200
    jmp $ea81

// ---- one piece of code for each dot, with its place written into the instructions ----
// quarter[n] = n * n / 256, so quarter[s+x] - quarter[s-x] = s * x / 64
dots:
    lda #0                              // remove the old dots
    .for (var i = 0; i < DOTS; i++) {
old:    sta WINDOW
        .eval olds.add(old)
    }
    .for (var i = 0; i < DOTS; i++) {
        .var x = place.get(i*2)
        .var y = place.get(i*2 + 1)
        ldx time
        ldy size + mod(i * 101, 256),x  // how large everything is at this distance
        lda quarter64 + x,y
        sec
        sbc quarter - x,y
        tax                             // X = column on the screen, 64 is the middle
        bmi skip                        // outside
        lda quarter64 + y,y
        sec
        sbc quarter - y,y
        bmi skip                        // A = line on the screen
        ora column_low,x
        sta olds.get(i) + 1
        tay
        lda column_high,x
        sta olds.get(i) + 2
        sta ptr + 1
        lda (ptr),y
        ora bit,x
        sta (ptr),y
skip:
    }
    jmp ready

.align $100
size:        .fill 512, 96 / (1 + 7 * mod(i, 256) / 255)
column_low:  .fill 128, (i & 8) != 0 ? 128 : 0
column_high: .fill 128, >(WINDOW + (i >> 3) * 128)
bit:         .fill 128, $80 >> (i & 7)
.align $100
    .fill 128, (i - 128) * (i - 128) / 256
quarter: .fill 224, i * i / 256
.align $100
    .fill 128, 64 + (i - 128) * (i - 128) / 256
quarter64: .fill 224, 64 + i * i / 256
