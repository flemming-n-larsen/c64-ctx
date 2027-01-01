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
The whole program: [../examples/kernal/time-irq.asm](../examples/kernal/time-irq.asm)

The most important lines:

```kickass excerpt
.const VECTOR = $ff8d
.const RESTOR = $ff8a
.const SETTIM = $ffdb
.const RDTIM  = $ffde
.const STOP   = $ffe1
.const UDTIM  = $ffea
// ...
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): timer values
- The code is this repository's own.
