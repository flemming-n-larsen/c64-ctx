---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "144 dots that fly towards you, 50 pictures per second: one piece of code for each dot."
keywords: [3D dots, 3D starfield, dot field, perspective, generated code, plot]
---

## facts
- Each dot has a fixed place to the side and up or down. Only its distance changes, and that is the same counter for all dots, with another start for each.
- Near things are larger: place on the screen = place in the room × size. A table gives the size for each of 256 distances, so nothing is divided.
- The multiplication is two table reads: a × s / 64 = `quarter[s+a] - quarter[s-a]`, with `quarter[n]` = n² / 256. The place a is known when the program is made, so it stands in the address, and Y holds s. That takes 10 cycles.
- There is a piece of code for each dot, so there is no loop and no table of dots. One dot takes about 70 cycles.
- Each dot remembers where it was drawn: the address stands in the `STA` that removes it in the next frame.
- The dots are drawn while the beam is outside the window, so one window is enough.

## lookup
| event | raster line (PAL) |
|---|---:|
| drawing starts, just below the window | 212 |
| finished | 55–64 in the next frame |
| first line of the window | 83 |

| part | bytes |
|---|---:|
| code for 144 dots | about 8000 |
| tables | about 1800 |
| window of 128 × 128 pixels | 2048 |

## pictures
| one moment | 10 frames later |
|---|---|
| ![White dots, dense in the middle and spread out at the edges](../images/3d-dots-1.png) | ![The dots have moved outwards](../images/3d-dots-2.png) |

## examples
The program is complete.

```kickass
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
```

## constraints
- Place × size / 64 MUST stay between −192 and 191. Then one byte tells if a dot is inside: 0 to 127. Here the places go to ±127 and the size to 96.
- A dot that is outside is only skipped. It comes back when its distance starts again at 255.
- The program is large because the assembler writes the code for every dot. To load faster, let a small loop write it when the program starts.
- Dots near the middle hardly move. The example leaves them out.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the 144 dots: 0 wrong pixels in 3 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts two lines later.

## links
- turning, and lines between the dots: [../algorithms/3d-math.md](../algorithms/3d-math.md)
- stars without depth: [starfield.md](starfield.md), [sprite-stars.md](sprite-stars.md)
- the multiplication: [../math/multiply.md](../math/multiply.md)
- code written for each object: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
