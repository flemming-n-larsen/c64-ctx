---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "The port of the 6510 at $00 and $01: memory banking, tape recorder and unused bits."
keywords: [processor port, LORAM, HIRAM, CHAREN, direction register, tape recorder, fast bank switch]
---

# The processor port at `$00` and `$01`
The first two addresses of the C64 belong to a port inside the CPU. It decides whether you see ROM, the chips or RAM, and it also controls the tape recorder. Here you can look up what each bit does.

## facts
- `$00` sets the direction of each bit: `1` is output, `0` is input. `$01` holds the values of the bits.
- After power on, `$00` is `$2F` and `$01` is `$37`.
- Bits 0 to 2 choose what the CPU sees in memory. For the eight values, see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- If you make bits 0 to 2 inputs, they go to `1` by themselves. With `$00` = 0 the normal ROMs are always there, and `$01` does nothing.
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

The bits work together. For example, `%00` in bits 0 and 1 gives RAM everywhere, whatever bit 2 is.

## examples
The whole program: [../examples/io/processor-port.asm](../examples/io/processor-port.asm)

The most important lines:

```kickass excerpt
// Borrow the RAM under the I/O chips. $01 is $35 before and after: no register is used.
underio: {
    dec $01                     // $34: RAM everywhere
    sta $d020                   // goes to the RAM, not to the border
    inc $01                     // $35: the chips are back
    rts
}
```

## constraints
- You MUST NOT write the `0`/`1` of bits 0 to 2 before you have thought about interrupts: see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- When bits 6 and 7 change from output to input, they keep their old value for a while. In VICE it was about 0.4 seconds. Mask them out when you compare `$01`.
- `$34` to `$37` keep the motor off. A value without bit 5, such as `$05`, turns the motor on.
- In every frame the interrupt of the KERNAL reads and writes `$01`, to turn the motor on and off. It keeps bits 0 to 4.
- The KERNAL uses bits 3 to 5 while it loads from tape.
- `DEC` and `INC` only work when the program knows that the value is `$35` or `$34`.
- There is RAM below `$00` and `$01` too: see [../memory/hidden-ram.md](../memory/hidden-ram.md).

## verification
- Covers: everything but the tape recorder, in VICE. Real hardware has not been run.
- The test checks the start values, the trick with `DEC` and `INC`, all bits as inputs, and bits 6 and 7 before and after they fall.
- The tape bits were read in the KERNAL listing: `$EA61`–`$EA79` in the interrupt, and `$FCCA`. They have not been tested with a tape recorder.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every value is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that does not switch back fails the test, as it should.

## links
- the eight values: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- memory map: [../memory/map.md](../memory/map.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [c64mem/c64mem_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_mapc64.txt): names of the bits
- c64ref: [c64disasm/c64disasm_en.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_en.txt): the motor and the key of the tape recorder
- The code is this repository's own.
