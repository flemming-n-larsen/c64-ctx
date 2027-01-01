---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "The port of the 6510 at $00 and $01: memory banking, tape recorder and unused bits."
keywords: [processor port, LORAM, HIRAM, CHAREN, direction register, tape recorder, fast bank switch]
---

## facts
- `$00` sets the direction of each bit: `1` is output, `0` is input. `$01` is the value.
- After power on, `$00` is `$2F` and `$01` is `$37`.
- Bits 0 to 2 choose what the CPU sees in the memory. The eight values are in [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- Bits 0 to 2 as inputs go to `1` by themselves. With `$00` = 0 the normal ROMs are always there, and `$01` does nothing.
- `DEC $01` and `INC $01` switch between `$35` and `$34` in 5 cycles, without using a register.

## lookup
| bit | name | `1` | `0` | after power on |
|:---:|---|---|---|---|
| 0 | LORAM | BASIC ROM | RAM | output, 1 |
| 1 | HIRAM | KERNAL ROM | RAM | output, 1 |
| 2 | CHAREN | I/O chips | character ROM | output, 1 |
| 3 | tape: data out | | | output, 0 |
| 4 | tape: key | no key is down | a key is down | input |
| 5 | tape: motor | off | on | output, 1 |
| 6–7 | not connected | | | input |

The bits work together. For example, `%00` in bits 0 and 1 shows RAM everywhere, whatever bit 2 is.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Borrow the RAM under the I/O chips. $01 is $35 before and after: no register is used.
underio: {
    dec $01                     // $34: RAM everywhere
    sta $d020                   // goes to the RAM, not to the border
    inc $01                     // $35: the chips are back
    rts
}

// ---- test ----
start:
    lda $00                     // the values after power on
    cmp #$2f
    Equal()
    lda $01
    cmp #$37
    Equal()
    sei

    lda #$35
    sta $01
    lda #2                      // red border
    sta $d020
    lda #$5a
    jsr underio
    ldx $01
    cpx #$35
    Equal()
    lda $d020                   // the border is still red
    and #15
    cmp #2
    Equal()
    lda #$34
    sta $01
    lda $d020                   // and the byte is in the RAM
    cmp #$5a
    Equal()

    lda #$30                    // all RAM
    sta $01
    lda #0                      // all bits input: the three banking lines go high by themselves
    sta $00
    lda $a000
    cmp #$94                    // BASIC ROM
    Equal()
    lda $e000
    cmp #$85                    // KERNAL ROM
    Equal()
    lda $01
    and #%00010111              // no key on the tape recorder is down: bit 4 is 1
    cmp #%00010111
    Equal()
    lda #$37
    sta $01
    lda #$2f
    sta $00

    lda #$ff                    // bits 6 and 7 have no pin. Charge them as outputs,
    sta $00
    lda #$f7
    sta $01
    lda #$2f                    // then read them as inputs
    sta $00
    lda $01
    and #$c0
    cmp #$c0                    // they still hold the old value
    Equal()
    ldx #30                     // after 30 frames it is gone
!:  jsr test_line
    dex
    bne !-
    lda $01
    and #$c0
    Equal()
    lda #$37
    sta $01
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- A program MUST NOT write the `0`/`1` of bits 0 to 2 before it has thought about interrupts: see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- Bits 6 and 7 hold an old value for a while when they change from output to input. In VICE it was about 0.4 seconds. Mask them when you compare `$01`.
- `$34` to `$37` keep the motor off. A value without bit 5, such as `$05`, turns the motor on.
- The interrupt of the KERNAL reads and writes `$01` in every frame, to turn the motor on and off. It keeps bits 0 to 4.
- The KERNAL has bits 3 to 5 in use while it loads from tape.
- `DEC` and `INC` only work when the program knows that the value is `$35` or `$34`.
- There is RAM below `$00` and `$01` too: see [../memory/hidden-ram.md](../memory/hidden-ram.md).

## verification
- Covers: everything but the tape recorder, in VICE. Real hardware has not been run.
- The start values, the trick with `DEC` and `INC`, all bits as inputs, and bits 6 and 7 before and after they fall.
- The tape bits were read in the KERNAL listing: `$EA61`–`$EA79` in the interrupt, and `$FCCA`. They were not run with a tape recorder.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every value is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that does not switch back.

## links
- the eight values: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- memory map: [../memory/map.md](../memory/map.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [c64mem/c64mem_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_mapc64.txt): names of the bits
- c64ref: [c64disasm/c64disasm_en.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_en.txt): the motor and the key of the tape recorder
- The code is this repository's own.
