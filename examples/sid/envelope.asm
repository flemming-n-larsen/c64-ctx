// Explained in sid/envelope.md: Attack, decay, sustain and release: all 16 times in cycles, and the shape of the curve.
BasicUpstart2(start)
//! run: cycles=88000000 sid=6581,8580

.const rate = $02
.const p = $fb
.const bitmap = $2000
.const curve = $5000            // 320 levels

* = $0810
// ---- test: the time from 0 to 255, and from 255 to 0, for all 16 values ----
start:
    TestInit()
    lda #0
    sta rate
rates:
    jsr quiet
    lda rate
    asl
    asl
    asl
    asl
    sta $d413
    jsr begin
    lda #%00010001              // triangle, GATE on: attack
    sta $d412
!:  lda $d41c                   // ENV3
    cmp #255
    bne !-
    jsr end                     // 255 steps
    ldx rate
    lda attack_low,x
    ldy attack_mid,x
    pha
    lda attack_high,x
    tax
    pla
    jsr within

    lda #0                      // up fast
    sta $d413
    sta $d412
    jsr pause
    lda #$f0
    sta $d414
    lda #%00010001
    sta $d412
!:  lda $d41c
    cmp #255
    bne !-
    jsr pause
    lda rate
    sta $d413
    jsr begin
    lda #0                      // sustain 0: decay to the bottom
    sta $d414
!:  lda $d41c
    bne !-
    jsr end                     // 756 steps
    ldx rate
    lda decay_low,x
    ldy decay_mid,x
    pha
    lda decay_high,x
    tax
    pla
    jsr within
    inc rate
    lda rate
    cmp #16
    beq !+
    jmp rates
!:
    lda #0                      // sustain: the level is 17 * the value
    sta rate
levels:
    jsr quiet
    lda rate
    asl
    asl
    asl
    asl
    sta $d414
    lda #%00010001
    sta $d412
    jsr pause
    jsr pause
    lda $d41c
    ldx rate
    cmp level,x
    Equal()
    inc rate
    lda rate
    cmp #16
    bne levels

// ---- one note as a picture: a dot every 5862 cycles, 5.9 ms ----
    jsr quiet
    ldx #0
!:  .for (var i = 0; i < 4; i++) {
        lda screen+i*$100,x
        sta $0400+i*$100,x
    }
    lda #0
    .for (var i = 0; i < 32; i++) sta bitmap+i*$100,x
    inx
    beq !+
    jmp !-
!:  lda #BLACK
    sta $d020
    lda #$18
    sta $d018
    lda #$99                    // attack 9, decay 9
    sta $d413
    lda #$89                    // sustain 8, release 9
    sta $d414
    lda #0
    sta x
    sta x+1
    lda #<5862-1                // 6 steps, so each dot is in the middle of a step
    sta $dd04
    lda #>5862-1
    sta $dd05
    lda #%00010001
    sta $d412
!:  lda $d41c                   // the first step
    beq !-
    ldx #90
!:  dex
    bne !-
    lda $dd0d
    lda #%00010001
    sta $dd0e
draw:
    lda $dd0d                   // CIA 2 timer A has run out
    lsr
    bcc draw
    lda x+1
    bne !+
    lda x
    cmp #160                    // GATE off after 160 dots
    bne !+
    lda #%00010000
    sta $d412
!:  lda $d41c
    sta to: curve
    inc to
    bne !+
    inc to+1
!:  inc x
    bne !+
    inc x+1
!:  lda x+1
    beq draw
    lda x
    cmp #<320
    bne draw
    lda #0
    sta x
    sta x+1
columns:
    jsr plot
    inc x
    bne !+
    inc x+1
!:  lda x+1
    beq columns
    lda x
    cmp #<320
    bne columns
    lda #$3b
    sta $d011
    jsr test_line
    jsr test_line
shot:                           //! image: pal=d44ec4480232ccb4
                                //! picture: images/sid-envelope.png
    jsr test_line
passed:                         //! pal: line=100 hits>=1
    jmp *-3

plot: {                         // a column from the level down to the bottom
    lda #<curve
    clc
    adc x
    sta p
    lda #>curve
    adc x+1
    sta p+1
    ldy #0
    lda (p),y
    lsr
    eor #$ff
    sec
    sbc #96                     // line 32 is 255, line 159 is 0
    tay
next:
    lda row_low,y
    sta p
    lda row_high,y
    sta p+1
    lda x
    and #$f8
    clc
    adc p
    sta p
    lda p+1
    adc x+1
    sta p+1
    lda x
    and #7
    tax
    lda bits,x
    sty keep
    ldy #0
    ora (p),y
    sta (p),y
    ldy keep: #0
    iny
    cpy #160
    bcc next
    rts
bits: .byte 128, 64, 32, 16, 8, 4, 2, 1
}
x: .word 0

quiet:                          // envelope at 0
    lda #0
    sta $d413
    sta $d414
    sta $d412
!:  lda $d41c
    bne !-
pause: {                        // longer than any count that is still running: 32768 cycles
    ldy #28
    ldx #0
!:  dex
    bne !-
    dey
    bne !-
    rts
}
begin:                          // timer B counts how often timer A runs out: 32 bits
    lda #$ff
    sta $dd04
    sta $dd05
    sta $dd06
    sta $dd07
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    rts
end:
    lda #0
    sta $dd0e
    ldx #2
!:  lda $dd04,x
    eor #$ff
    sta time,x
    dex
    bpl !-
    rts
time: .fill 3, 0

within: {                       // time - X/Y/A must be 0 to 1.5 steps + 99 cycles
    sta low
    sty middle
    stx high
    lda time
    sec
    sbc low: #0
    sta time
    lda time+1
    sbc middle: #0
    sta time+1
    lda time+2
    sbc high: #0
    Equal()
    ldx rate
    lda time
    cmp limit_low,x
    lda time+1
    sbc limit_high,x
    Less()
    rts
}
// Cycles for one step of the envelope
.const steps = List().add(9, 32, 63, 95, 149, 220, 267, 313, 392, 977, 1954, 3126, 3907, 11720, 19532, 31251)
.function Attack(i) .return 254 * steps.get(i)
.function Decay(i)  .return 755 * steps.get(i)
attack_low:  .fill 16, <Attack(i)
attack_mid:  .fill 16, >Attack(i)
attack_high: .fill 16, Attack(i) >> 16
decay_low:   .fill 16, <Decay(i)
decay_mid:   .fill 16, >Decay(i)
decay_high:  .fill 16, Decay(i) >> 16
.function Limit(i) .return floor(1.5 * steps.get(i)) + 99
limit_low:   .fill 16, <Limit(i)
limit_high:  .fill 16, >Limit(i)
level:       .fill 16, i * 17

.function Color(i) {
    .var column = mod(i, 40)
    .return column < 5 ? LIGHT_GREEN : (column < 8 ? YELLOW : (column < 20 ? WHITE : LIGHT_BLUE))
}
screen:   .fill 1024, Color(i) << 4
row_low:  .fill 200, <(bitmap + (i >> 3) * 320 + (i & 7))
row_high: .fill 200, >(bitmap + (i >> 3) * 320 + (i & 7))
.errorif * > bitmap, "the program reaches the bitmap"

#import "measure.asm"
