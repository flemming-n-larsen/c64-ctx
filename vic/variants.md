---
type: reference
domain: vic
granularity: atomic
verified: vice
summary: "PAL, NTSC, old NTSC and PAL-N: lines, cycles and frame rate, with a tested detection routine."
keywords: [PAL, NTSC, PAL-N, 6567, 6569, 8565, chip variants, PAL NTSC detection]
---

## lookup
| | chips | lines | cycles per line | cycles per frame | CPU clock | frames per second |
|---|---|---:|---:|---:|---:|---:|
| PAL | 6569, 8565 | 312 | 63 | 19,656 | 985,248 Hz | 50.12 |
| NTSC | 6567R8, 8562 | 263 | 65 | 17,095 | 1,022,730 Hz | 59.83 |
| old NTSC | 6567R56A | 262 | 64 | 16,768 | 1,022,730 Hz | 60.99 |
| PAL-N (Drean) | 6572 | 312 | 65 | 20,280 | 1,023,440 Hz | 50.47 |

- Lines are numbered from 0. NTSC has no line above 262, and old NTSC none above 261. An interrupt set there never comes.
- 6569R1, the first PAL chip, has 5 brightness levels instead of 9; see [../colors/luma-clusters.md](../colors/luma-clusters.md).

## lookup — what to change for NTSC
| part | PAL | NTSC |
|---|---|---|
| music called once per frame | 50 calls per second | 60: too fast; skip every sixth call |
| movement once per frame | 50 steps per second | 60 |
| code with an exact number of cycles per line | 63 | 65: other delays |
| time outside the screen, lines 251–50 | 112 lines, 7,056 cycles | 63 lines, 4,095 cycles |

## examples
A timer counts the cycles of one frame. The high byte alone tells the four apart: `$4C`, `$42`, `$41` or `$4F`. The name is printed in the top left corner.

```kickass
// Which VIC-II: a CIA timer counts the cycles of one frame.
BasicUpstart2(start)
//! run: cycles=10000000

* = $0810
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
again:
    lda #$0b                    // screen off: no bad lines while counting
    sta $d011
    lda #$ff                    // count down from $FFFF
    sta $dc04
    sta $dc05
    jsr top
    lda #$11                    // load and start timer A
    sta $dc0e
    jsr top
    lda #0                      // stop
    sta $dc0e
    lda #$1b
    sta $d011
    lda $dc05
    eor #$ff                    // high byte of the number of cycles
    ldx #3
!:  cmp high,x
    beq found
    dex
    bne !-
found:                          // X = 0 also when no other matches
    stx model                   // 0 PAL, 1 NTSC, 2 old NTSC, 3 PAL-N
    txa
    asl
    asl
    asl
    tax
    ldy #0
!:  lda names,x
    sta $0400,y
    lda #1
    sta $d800,y
    inx
    iny
    cpy #8
    bne !-
    lda model
    cmp #1
    beq isNtsc
    bcs other
isPal:                          //! pal: line=4 hits>=50
    jmp again
isNtsc:                         //! ntsc: line=4 hits>=50
    jmp again
other:
    jmp again

top:                            // wait for line 0
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    rts

model:  .byte 0
high:   .byte >(312*63), >(263*65), >(262*64), >(312*65)
        .encoding "screencode_upper"
names:  .text "PAL     NTSC    OLD NTSCPAL-N   "
```

## constraints
- The display MUST be off or the interrupts disabled while counting; the example does both.
- Detection by the highest line number alone cannot tell PAL from PAL-N.

## verification
- Covers: PAL and NTSC in the test. Old NTSC and PAL-N were run once with the VICE models `oldntsc` and `drean`, and were recognized. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong number for NTSC.
- Measured cycles per frame: 19,657, 17,095, 16,773 and 20,280. The waiting loop is exact to 7 cycles.
- The clock rates are those in the source code of VICE. Frames per second is the clock divided by cycles per frame.

## links
- cycles the CPU gets: [timing.md](timing.md)
- stable raster on both: [../irq/stable-timing.md](../irq/stable-timing.md)
- music speed: [../music/pal-ntsc-playback.md](../music/pal-ntsc-playback.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
