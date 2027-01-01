---
type: reference
domain: cpu
granularity: recipe
verified: vice
summary: "Small mistakes in 6502 code that no assembler finds, each next to the code that works."
keywords: [pitfalls, common mistakes, missing #, 16-bit increment, signed compare, loop mistakes]
---

## facts
- The assembler cannot see these mistakes: every line is valid.
- The example has the wrong and the right code side by side, and the test shows what each of them does.

## lookup
| wrong | what happens | right |
|---|---|---|
| `LDA 5` | reads the byte at address 5 | `LDA #5` |
| `INC lo`, `BCC` | `INC` does not touch the carry: the high byte is not counted up | `INC lo`, `BNE`, `INC hi` |
| `ADC` without `CLC` | sometimes 1 too much | `CLC`, `ADC` |
| `DEX`, `LDA`, `BNE` | `LDA` sets the flags again: the loop does not end | `DEX` right before `BNE` |
| `LDX #199` … `DEX`, `BPL` | 198 counts as a negative number: one round only | `LDX #200`, address − 1, `BNE` |
| `CMP`, `BMI` with signed numbers | wrong when the difference does not fit: −128 and 127 | `SEC`, `SBC`, `BVC`, `EOR #$80`, then N |
| `JMP ($12FF)` | wrong high byte | see [6502/addressing-modes.md](6502/addressing-modes.md) |

## examples
The whole program: [../examples/cpu/pitfalls.asm](../examples/cpu/pitfalls.asm)

The most important lines:

```kickass excerpt
// Each pair: the way that looks right, and the way that is right.

// 16 bit: INC does not change the carry, so the high byte is asked with BNE
step_wrong: {
    inc number
    bcc !+
    inc number+1
!:  rts
}
step_right: {
    inc number
    bne !+
    inc number+1
!:  rts
}

// ADC adds the carry that happens to be there
add_wrong: {
    adc #10
    rts
}
add_right: {
    clc
    adc #10
    rts
}

// LDA changes Z: the result of DEX is lost
loop_wrong: {
    ldx #5
    ldy #0
!:  iny
    dex
    lda #1                      // Z clear: the loop would never end
    cpy #20                     // (stopped here for the test)
    bcs !+
    lda #1
    bne !-
!:  rts
}
loop_right: {
    ldx #5
    ldy #0
!:  iny
    lda #1                      // first the work ...
    dex                         // ... then the counter, right before the branch
    bne !-
    rts
}

// BPL ends a loop at once when it starts above 128
clear_wrong: {
    ldy #0
    ldx #199
!:  iny
    dex
    bpl !-
    rts
}
clear_right: {
    ldy #0
    ldx #200
!:  iny                         // the address is then base - 1,x
    dex
    bne !-
    rts
}

// Signed numbers: CMP and BCC or BMI are not enough. Is A smaller than B? N set = yes
.const B = $7f
signed_wrong: {
    cmp #B
    php
    pla
    rts
}
signed_right: {
    sec
    sbc #B
    bvc !+
    eor #$80                    // turn the sign around after an overflow
!:  php
    pla
    rts
}

number: .word 0
```

## constraints
- `BPL` loops work up to 128 rounds, with X from 127 or less down to 0.
- The signed comparison gives its answer in N. A is changed.
- A loop with `DEX` and `BNE` never runs with X = 0. Its table is read at the address minus 1.

## verification
- Covers: every wrong and right pair, in VICE. Real hardware has not been run.
- All rows but the last. The wrong routines must give the wrong result that the table tells.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy without the `CLC` in the right routine.

## links
- flags: [6502/registers-flags.md](6502/registers-flags.md)
- addressing: [6502/addressing-modes.md](6502/addressing-modes.md)
- code that changes itself: [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: codebase64.net, [Common pitfalls](https://codebase64.net/doku.php?id=base:common_pitfalls) — CC BY-NC-SA 4.0. The code is this repository's own.
