---
type: reference
domain: vic
granularity: atomic
verified: vice
summary: "Cycles the CPU gets per line: normal, bad line, and with every combination of sprites; tested."
keywords: [raster timing, cycles per line, sprite DMA, cycle stealing, CPU budget, raster time]
---

## facts
- A PAL line has 63 cycles and an NTSC line 65. The CPU has them all, except when the VIC-II needs the bus.
- A bad line costs up to 43 cycles: 40 for the characters and up to 3 before them.
- A sprite costs 2 cycles on each of its 21 lines, and up to 3 before them. Sprites that follow each other in number share those 3.
- The 3 cycles are lost only while the CPU wants to read. If it is writing, it can use them.
- Double height gives 42 lines instead of 21.

## lookup — sprites 0 to n on the same line
| number of sprites | cycles taken | left, PAL | left, NTSC |
|---:|---:|---:|---:|
| 0 | 0 | 63 | 65 |
| 1 | 5 | 58 | 60 |
| 2 | 7 | 56 | 58 |
| 3 | 9 | 54 | 56 |
| 4 | 11 | 52 | 54 |
| 5 | 13 | 50 | 52 |
| 6 | 15 | 48 | 50 |
| 7 | 17 | 46 | 48 |
| 8 | 19 | 44 | 46 |

| line | cycles taken | left, PAL | left, NTSC |
|---|---:|---:|---:|
| bad line | 43 | 20 | 22 |
| bad line and 8 sprites | 62 | 1 | 3 |

## lookup — which sprites
The numbers of the sprites matter more than how many there are:

| sprites | cycles taken | why |
|---|---:|---|
| 0, 1 | 7 | neighbors share the 3 cycles |
| 0, 2 | 9 | the gap of 2 cycles is too short for the CPU |
| 0, 3 | 10 | the 3 cycles are paid twice |
| 0, 1, 2, 3 | 11 | |
| 0, 2, 4, 6 | 17 | as much as sprites 0–6 |
| 0, 3, 6 | 15 | |

So use sprites with neighboring numbers on the same lines.

## lookup — one frame
| | PAL | NTSC |
|---|---:|---:|
| all cycles | 19,656 | 17,095 |
| 25 bad lines | −1,075 | −1,075 |
| 8 sprites, 21 lines | −399 | −399 |
| left | 18,182 | 15,621 |

## examples
The program measures all 256 combinations of sprites, then bad lines, then both together. It reaches `passed` only when every number is right:

```kickass
// How many cycles the VIC-II takes: a timer measures 1600 NOPs with all 256 sprite combinations.
BasicUpstart2(start)
//! run: cycles=16000000

.const time   = $fb             // result, 16 bits
.const none   = $fd             // the same without sprites and bad lines

* = $0810
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
    lda #$ff                    // timer A counts down from $FFFF
    sta $dc04
    sta $dc05
    ldx #14
!:  lda #60                     // all sprites on the same lines
    sta $d001,x
    dex
    dex
    bpl !-
again:
    lda #$0b                    // screen off: no bad lines
    ldx #0
    jsr measure
    lda time
    sta none
    lda time+1
    sta none+1
    ldx #0                      // X = the sprites that are on
sprites:
    lda #$0b
    jsr measure
    jsr subtract
    cmp low,x
    bne failed
    lda time+1
    cmp high,x
    bne failed
    inx
    bne sprites
    lda #$1b                    // screen on, no sprites: six bad lines
    jsr measure
    jsr subtract
    cmp #<(6*43)
    bne failed
    lda time+1
    cmp #>(6*43)
    bne failed
    ldx #$ff                    // eight sprites and seven bad lines
    lda #$1b
    jsr measure
    jsr subtract
    cmp #<(7*43 + 21*19)
    bne failed
    lda time+1
    cmp #>(7*43 + 21*19)
    bne failed
passed:                         //! pal: line=256 hits>=2
    jmp again
failed:
    inc $d020
    jmp failed

measure:                        // A = $D011, X = $D015
    ldy #40
!:  bit $d011                   // wait for line 40
    bmi !-
    cpy $d012
    bne !-
    sta $d011
    stx $d015
    lda #$11                    // load and start
    sta $dc0e
    .fill 1600, NOP
    lda #0                      // stop
    sta $dc0e
    sta $d015
    lda $dc04
    sta time
    lda $dc05
    sta time+1
!:  bit $d011                   // wait for the bottom of the frame
    bpl !-
    rts

subtract:                       // cycles taken = none - time
    sec
    lda none
    sbc time
    sta time
    lda none+1
    sbc time+1
    sta time+1
    lda time
    rts

// The bus is taken from 3 cycles before the first sprite to the end of its 2 cycles.
// Gaps that are too short for the CPU to get the bus back are lost too.
.function lost(mask) {
    .var cycles = 0
    .for (var c = -3; c < 16; c++) {
        .var taken = false
        .for (var s = 0; s < 8; s++) {
            .if (((mask >> s) & 1) == 1 && c >= 2*s - 3 && c <= 2*s + 1) .eval taken = true
        }
        .if (taken) .eval cycles++
    }
    .return cycles
}
    .align $100
low:  .fill 256, <(21*lost(i))
high: .fill 256, >(21*lost(i))
```

## constraints
- Cycle-exact code MUST be written for one set of sprites on its lines. Another set changes the timing.
- The numbers are for code that reads all the time, like `NOP`. A write in the 3 cycles before the VIC-II takes the bus makes the loss smaller. So measure exact code; do not only calculate it.

## verification
- Covers: PAL in VICE. The NTSC columns are the same losses taken from 65 cycles; NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy where one sprite costs one cycle more.

## links
- a frame without bad lines: [../effects/no-bad-lines.md](../effects/no-bad-lines.md)
- cost of hidden sprites: [../sprites/cost.md](../sprites/cost.md)
- when a line is a bad line: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- chips and frame lengths: [variants.md](variants.md)
- borders and positions: [../concepts/screen-geometry.md](../concepts/screen-geometry.md)
- stable raster: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
