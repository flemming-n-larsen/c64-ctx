---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "What each value of `$01` shows, and how to use the RAM under ROM and I/O."
keywords: [bank switching, processor port, RAM under ROM, KERNAL off]
---

## facts
- `$01` decides what the CPU sees in three areas. The VIC does not follow it.
- Writing to a ROM area always reaches the RAM below. Writing to `$D000` to `$DFFF` reaches the chips when I/O is on.
- With the KERNAL off, an interrupt jumps through `$FFFE` in RAM, and NMI through `$FFFA`. The program must save A, X and Y itself.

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

// Leave the KERNAL off for good. Interrupts then use the addresses in $fffa-$ffff in RAM.
nokernal: {
    sei
    lda #$7f                    // no timer interrupts
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #$35                    // RAM at $a000 and $e000, I/O at $d000
    sta $01
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #100                    // raster interrupt in line 100
    sta $d012
    lda $d011
    and #$7f
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    cli
    rts
}
irq:
    pha                         // the KERNAL does not save A, X and Y here
    txa
    pha
    tya
    pha
    asl $d019
    inc frames
    pla
    tay
    pla
    tax
    pla
nmi:
    rti
frames: .byte 0
```

## constraints
- While I/O or the KERNAL is off, no interrupt may come, unless the program has its own addresses in `$FFFE` and `$FFFA`. Use `SEI`.
- `SEI` does not stop an NMI, such as the RESTORE key.
- The table is for a C64 without a cartridge. Bits 3 to 5 of `$01` belong to the tape recorder; `$30` to `$37` keep them as after power on.

## verification
- Covers: the results of every step, in VICE. Real hardware has not been run.
- All eight rows: one byte is read in each area and compared. The three reading routines. A raster interrupt in line 100 with the KERNAL off.
- `scripts/test-vice.ps1` runs the program. `passed:` is only reached when every result is right, and `irq:` must come in line 100. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong value in the table for `$33`.

## links
- own characters: [custom-charset.md](custom-charset.md)
- interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- the VIC's view: [../vic/INDEX.md](../vic/INDEX.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
