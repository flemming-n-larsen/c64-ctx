---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "What each value of `$01` shows, and how to use the RAM under ROM and I/O."
keywords: [bank switching, processor port, RAM under ROM, KERNAL off]
---

# Switch between ROM and RAM
The C64 has RAM hidden under its ROMs and I/O chips. Here you can look up what each value of `$01` makes visible, and see how to read the hidden RAM.

## facts
- `$01` decides what the CPU sees in three areas. The VIC does not follow it.
- When you write to a ROM area, the byte always goes to the RAM below. When you write to `$D000` to `$DFFF` and I/O is on, it goes to the chips.
- With the KERNAL off, an interrupt jumps through the address at `$FFFE` in RAM, and an NMI through the one at `$FFFA`. Your program must then save A, X and Y itself.

## lookup
| `$01` | `$A000`–`$BFFF` | `$D000`–`$DFFF` | `$E000`–`$FFFF` | use |
|---:|---|---|---|---|
| `$37` | BASIC | I/O | KERNAL | normal |
| `$36` | RAM | I/O | KERNAL | 8 KB more RAM, KERNAL calls still work |
| `$35` | RAM | I/O | RAM | demos: everything but the chips is RAM |
| `$34` | RAM | RAM | RAM | reach the RAM under the chips |
| `$33` | BASIC | character ROM | KERNAL | copy the character ROM |
| `$32` | RAM | character ROM | KERNAL | |
| `$31` | RAM | character ROM | RAM | |
| `$30` | RAM | RAM | RAM | the same as `$34` |

## examples
The whole program: [../examples/tasks/bank-switch-rom-ram.asm](../examples/tasks/bank-switch-rom-ram.asm)

The most important lines:

```kickass excerpt
// Read the RAM under the BASIC ROM. Interrupts may go on: the KERNAL stays.
readbasicram: {
    lda #$36
    sta $01
    lda $a000,x
    ldy #$37
    sty $01
    rts
}

// Read the RAM under the I/O chips and the KERNAL. No interrupt may come.
readallram: {
    sei
    lda #$34
    sta $01
    lda $d000,x
    ldy $e000,x
    ldx #$37
    stx $01
    cli
    rts
}

// Read the character ROM: line X of character "@" and on
readchar: {
    sei
    lda #$33
    sta $01
    lda $d000,x
    ldy #$37
    sty $01
    cli
    rts
}
```

## constraints
- While I/O or the KERNAL is off, no interrupt may come, unless your program has put its own addresses in `$FFFE` and `$FFFA`. Use `SEI` to stop interrupts.
- `SEI` does not stop an NMI, such as the one from the RESTORE key.
- The table is for a C64 without a cartridge.
- Bits 3 to 5 of `$01` belong to the tape recorder. The values `$30` to `$37` leave them as they are after power on.

## verification
- Covers: the results of every step, in VICE. Real hardware has not been run.
- For each of the eight rows, the program reads one byte in each area and compares it. It also tests the three reading routines, and a raster interrupt in line 100 with the KERNAL off.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right, and `irq:` must come in line 100. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong value in the table for `$33` fails the test, as it should.

## links
- own characters: [custom-charset.md](custom-charset.md)
- interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- the VIC's view: [../vic/README.md](../vic/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
