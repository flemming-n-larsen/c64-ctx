---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Attack, decay, sustain and release: all 16 times in cycles, and the shape of the curve."
keywords: [ADSR, envelope, attack, decay, sustain, release, ENV3]
---

## facts
- The envelope is a number from 0 to 255. GATE on starts the attack, up to 255. Then the decay goes down to the sustain level and stays there. GATE off starts the release, down to 0.
- The attack is a straight line of 255 steps.
- Decay and release are a curve: the lower the level, the longer each step takes. From 255 to 0 takes as long as 756 steps, three times the attack.
- The sustain level is 17 × the value: 0, 17, 34 … 255.
- Everything is counted in cycles of the computer. So the times are a little shorter on NTSC.
- A new value for attack, decay or release can come up to 33 ms late: see [../music/hard-restart.md](../music/hard-restart.md).

![Envelope of one note: green attack, yellow decay, white sustain, blue release](../images/sid-envelope.png)

One note, read from ENV3 every 5.9 ms: attack (green), decay (yellow), sustain (white), release (blue). The values are 9, 9, 8 and 9.

## lookup
| value | cycles per step | attack, cycles | on PAL | decay or release from 255 to 0, cycles | on PAL |
|---:|---:|---:|---:|---:|---:|
| 0 | 9 | 2295 | 2.3 ms | 6804 | 6.9 ms |
| 1 | 32 | 8160 | 8.3 ms | 24192 | 24.6 ms |
| 2 | 63 | 16065 | 16.3 ms | 47628 | 48.3 ms |
| 3 | 95 | 24225 | 24.6 ms | 71820 | 72.9 ms |
| 4 | 149 | 37995 | 38.6 ms | 112644 | 114 ms |
| 5 | 220 | 56100 | 56.9 ms | 166320 | 169 ms |
| 6 | 267 | 68085 | 69.1 ms | 201852 | 205 ms |
| 7 | 313 | 79815 | 81.0 ms | 236628 | 240 ms |
| 8 | 392 | 99960 | 101 ms | 296352 | 301 ms |
| 9 | 977 | 249135 | 253 ms | 738612 | 750 ms |
| 10 | 1954 | 498270 | 506 ms | 1477224 | 1.50 s |
| 11 | 3126 | 797130 | 809 ms | 2363256 | 2.40 s |
| 12 | 3907 | 996285 | 1.01 s | 2953692 | 3.00 s |
| 13 | 11720 | 2988600 | 3.03 s | 8860320 | 8.99 s |
| 14 | 19532 | 4980660 | 5.06 s | 14766192 | 14.99 s |
| 15 | 31251 | 7969005 | 8.09 s | 23625756 | 23.98 s |

| level | cycles for one step down |
|---|---|
| 255–94 | 1 × the number in the table |
| 93–55 | 2 × |
| 54–27 | 4 × |
| 26–15 | 8 × |
| 14–7 | 16 × |
| 6–1 | 30 × |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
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
```

## constraints
- The sustain level MUST be set before the decay ends. The decay takes the time from 255 to the sustain level, not the whole time in the table.
- A release from a low sustain level is shorter than in the table.
- Only voice 3 can be read. All three voices are made the same way.
- The first step can come up to one step early or late, because the counter runs all the time.

## verification
- Covers: all times, levels and the picture, with both SID models, in VICE. Real hardware has not been run.
- All 16 attack times and all 16 decay times, within 1.5 steps, and all 16 sustain levels.
- The picture was compared with a separate model of the curve: no difference in any of the 320 columns.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong step time for value 2.

## links
- registers: [registers.md](registers.md)
- start notes cleanly: [../music/hard-restart.md](../music/hard-restart.md)
- play a note: [play-note.md](play-note.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
