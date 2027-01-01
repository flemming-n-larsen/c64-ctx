---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "The KERNAL clock, a tested wait, the STOP key, and what the KERNAL interrupt costs."
keywords: [jiffy clock, RDTIM, SETTIM, wait, STOP key, KERNAL interrupt, interrupt cost]
---

## facts
- The KERNAL counts sixtieths of a second in `$A0`–`$A2`, high byte first. It is 60 per second on PAL **and** NTSC, because a CIA timer drives it, not the screen.
- After 24 hours the clock starts again at 0.
- The timer interrupt does not follow the picture. On PAL there are 306 or 307 interrupts in 256 frames.
- The interrupt takes 219 to 226 cycles when no key is down, and 1739 to 1756 when a key is held: 28 raster lines. An effect that runs well can tremble as soon as someone presses a key.

## lookup
| symbol | address | does |
|---|---:|---|
| `SETTIM` | `$FFDB` | sets the clock: A = low byte, X = middle, Y = high |
| `RDTIM` | `$FFDE` | reads it in the same way |
| `UDTIM` | `$FFEA` | one step forward, and looks at the STOP key |
| `STOP` | `$FFE1` | zero flag set: STOP is down |
| `VECTOR` | `$FF8D` | reads or sets the vectors `$0314`–`$0333` |
| `RESTOR` | `$FF8A` | vectors as after power on |

| interrupts | PAL | NTSC |
|---|---:|---:|
| timer value in `$DC04`/`$DC05` | `$4025` | `$4295` |
| cycles between them | 16422 | 17046 |
| in 256 frames | 306–307 | 256–257 |

Registers: [registers.md](registers.md).

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=13000000

.const VECTOR = $ff8d
.const RESTOR = $ff8a
.const SETTIM = $ffdb
.const RDTIM  = $ffde
.const STOP   = $ffe1
.const UDTIM  = $ffea

* = $0810
// Wait A sixtieths of a second (1 to 127). Interrupts must be on.
wait: {
    clc
    adc $a2                     // the low byte of the clock
    sta end
!:  lda $a2
    cmp end: #0
    bne !-
    rts
}

// Switch the STOP key off
nostop: {
    sei
    lda #<always
    sta $0328
    lda #>always
    sta $0329
    cli
    rts
always:
    lda #1                      // zero flag clear: not pressed
    rts
}

// ---- test ----
start:
    sei
    lda #$10                    // set the clock: Y high, X middle, A low
    ldx #$20
    ldy #$05
    jsr SETTIM
    jsr UDTIM                   // one step
    jsr RDTIM
    cmp #$11
    Equal()
    cpx #$20
    Equal()
    cpy #$05
    Equal()
    lda #$01                    // after 24 hours it starts again at 0
    ldx #$1a
    ldy #$4f
    jsr SETTIM                  // $4f1a01 = 24 * 60 * 60 * 60 + 1
    jsr UDTIM
    jsr RDTIM
    sta now
    txa
    ora now
    sty now
    ora now
    Equal()

    lda #$7f                    // the STOP key is down
    sta $91
    jsr STOP
    Equal()
    jsr nostop
    sei
    lda #$7f
    sta $91
    jsr STOP
    bne !+
    Fail()
!:  lda $0328
    cmp #<nostop.always
    Equal()
    jsr RESTOR                  // all 16 vectors as after power on
    lda $0328
    cmp #$ed
    Equal()
    sec                         // copy the vectors to X/Y
    ldx #<table
    ldy #>table
    jsr VECTOR
    ldx #31
!:  lda table,x
    cmp $0314,x
    Equal()
    dex
    bpl !-

    cli
!:  bit $d012                   // how many steps in 256 frames?
    bmi !-
!:  bit $d012
    bpl !-
    lda #0
    tax
    tay
    jsr SETTIM
    cli
    ldx #0
frame:                          // lines 128-255 come once per frame; the interrupt is shorter
    bit $d012
    bmi frame
!:  bit $d012
    bpl !-
    dex
    bne frame
    sei
    jsr RDTIM
    stx steps+1
    sta steps
    lda $02a6                   // 1 = PAL, 0 = NTSC
    asl
    tay
    lda steps
    sec
    sbc expect,y
    sta now
    lda steps+1
    sbc expect+1,y
    Equal()
    lda now                     // one step more or less
    cmp #2
    Less()

    cli
    lda #30
    jsr wait
    TestInit()
    lda #0
    tax
    tay
    jsr SETTIM
    lda #1                      // no flashing cursor, no key
    sta $cc
    ldx #0                      // the interrupt of the KERNAL itself, without a key
!:  Timed(interrupt)
    dex
    bne !-
    Cycles(239, 246)
    lda #$ff                    // and with a key: one line of the matrix is held low
    sta $dc03
    lda #$fd
    sta $dc01
    ldx #0
!:  Timed(interrupt)
    dex
    bne !-
    Cycles(1759, 1776)
    lda #0
    sta $dc03
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
                                //! ntsc: line=100 hits>=100
    jmp *-3

interrupt:
    lda #>back                  // 27 cycles to do what an interrupt does in 7
    pha
    lda #<back
    pha
    php
    pla
    and #%11101111              // not BRK
    pha
    jmp ($fffe)
back:
    rts
now:    .byte 0
steps:  .word 0
expect: .word 256, 306          // NTSC, PAL
table:  .fill 32, 0

#import "measure.asm"
```

## constraints
- Without the interrupt of the KERNAL the clock stands still. Then `wait` never ends.
- `wait` is right to one step: the first sixtieth can be shorter.
- Loading from disk or tape stops the clock for a part of the time. For real time use the clock in the CIA: see [../io/cia1.md](../io/cia1.md).
- When `STOP` finds the key down, it also empties the keyboard buffer and closes the channels.
- RUN/STOP with RESTORE is another way. It comes as an NMI: see [../irq/nmi.md](../irq/nmi.md).
- The cost is for a flashing cursor that is switched off, `$CC` = 1, and for no tape key.

## verification
- Covers: everything in the tables on PAL and NTSC, in VICE. Real hardware has not been run.
- The clock, the change of day, the STOP key on and off, the vectors, and the number of interrupts in 256 frames on PAL and NTSC.
- The cost: the program calls the interrupt 256 times itself. The jump into it takes 20 cycles more than a real interrupt; these are taken off in the text.
- The timer values were read in the KERNAL listing at `$FDE2` and `$FDEC`.
- `scripts/test-sources.ps1` compares every address with c64ref.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects fewer interrupts.

## links
- interrupts: [../irq/overview.md](../irq/overview.md)
- raster interrupt instead: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- CIA 1: [../io/cia1.md](../io/cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): timer values
- The code is this repository's own.
