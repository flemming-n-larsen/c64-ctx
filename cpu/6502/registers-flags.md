---
type: reference
domain: cpu/6502
granularity: recipe
verified: vice
summary: "Registers and flags: what ADC, SBC, CMP, BIT and decimal mode do to them, and the stack."
keywords: [registers, status flags, carry, overflow, decimal mode, signed compare, stack pointer]
---

## facts
- A, X, Y and S have 8 bits, and the program counter has 16. S points to the next free byte in the stack, `$0100` + S.
- Carry after an addition: the sum was 256 or more. After a subtraction or a comparison it is turned around: set means that nothing was borrowed.
- V only has a meaning for numbers with a sign: the result did not fit in −128 to 127.
- An interrupt does not clear the decimal flag. A handler that adds or subtracts needs `CLD` first, if the main program uses decimal mode.

## lookup
| bit | flag | set when |
|---:|---|---|
| 7 | N | bit 7 of the result is 1 |
| 6 | V | the result with sign does not fit; after `BIT`: bit 6 of the memory |
| 5 | — | always 1 in the byte that `PHP` saves |
| 4 | B | 1 in the byte that `PHP` or `BRK` saves, 0 in the one of an interrupt |
| 3 | D | decimal mode is on |
| 2 | I | IRQ must wait; NMI does not |
| 1 | Z | the result is 0 |
| 0 | C | carry, or not borrowed |

| after `CMP #n` | branch |
|---|---|
| A = n | `BEQ` |
| A ≠ n | `BNE` |
| A < n, without sign | `BCC` |
| A ≥ n, without sign | `BCS` |

| calculation | carry before | A | N V Z C after |
|---|:---:|---:|---|
| `$50` + `$10` | 0 | `$60` | – – – – |
| `$50` + `$50` | 0 | `$A0` | N V – – |
| `$FF` + `$01` | 0 | `$00` | – – Z C |
| `$80` + `$80` | 0 | `$00` | – V Z C |
| `$10` + `$10` | 1 | `$21` | – – – – |
| `$50` − `$10` | 1 | `$40` | – – – C |
| `$50` − `$10` | 0 | `$3F` | – – – C |
| `$10` − `$20` | 1 | `$F0` | N – – – |
| `$80` − `$01` | 1 | `$7F` | – V – C |
| decimal 58 + 46 | 0 | `$04` | carry set: 104 |
| decimal 99 + 1 | 0 | `$00` | Z is **not** set |

## examples
This is a test of the tables, not a routine to copy.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

// Run an addition or subtraction and compare A and the flags N V Z C
.macro Adc(carry, a, b, result, flags) {
    .if (carry == 0) clc
    .if (carry == 1) sec
    lda #a
    adc #b
    Flags(result, flags)
}
.macro Sbc(carry, a, b, result, flags) {
    .if (carry == 0) clc
    .if (carry == 1) sec
    lda #a
    sbc #b
    Flags(result, flags)
}
.macro Flags(result, flags) {
    php
    cmp #result
    bne no
    pla
    and #%11000011              // N V Z C
    cmp #flags
    beq yes
no: jmp test_failed
yes:
}
.const N = $80
.const V = $40
.const Z = $02
.const C = $01

* = $0810
// ---- test ----
start:
    TestInit()
    Adc(0, $50, $10, $60, 0)
    Adc(0, $50, $50, $a0, N|V)          // 80 + 80 = 160 does not fit in -128 to 127
    Adc(0, $ff, $01, $00, Z|C)          // 255 + 1: carry; -1 + 1: no overflow
    Adc(0, $80, $80, $00, V|Z|C)
    Adc(1, $10, $10, $21, 0)            // the carry is added
    Sbc(1, $50, $10, $40, C)            // carry set: nothing was borrowed
    Sbc(0, $50, $10, $3f, C)            // carry clear: one less
    Sbc(1, $10, $20, $f0, N)
    Sbc(1, $80, $01, $7f, V|C)          // -128 - 1

    clv
    lda #$40                            // CMP: like SBC with the carry set, but V and A stay
    cmp #$30
    Flags($40, C)
    lda #$30
    cmp #$40
    bcc !+                              // carry clear: A is smaller, both without sign
    Fail()
!:  lda #$80                            // as signed numbers $80 is smaller than $01 ...
    cmp #$01
    bcs !+                              // ... but the carry says it is bigger
    Fail()
!:
    sed                                 // decimal mode: two figures in a byte
    clc
    lda #$58
    adc #$46
    php
    cld
    cmp #$04                            // 58 + 46 = 104
    Equal()
    pla
    lsr
    bcs !+
    Fail()
!:  sed
    clc
    lda #$99
    adc #$01
    php
    cld
    cmp #$00                            // the result is 0 ...
    Equal()
    pla
    and #Z                              // ... but Z is clear: it comes from the binary sum $9a
    Equal()
    sed
    sec
    lda #$42
    sbc #$13
    cld
    cmp #$29
    Equal()

    lda #<irq                           // an interrupt does not clear the decimal flag
    sta $0314
    lda #>irq
    sta $0315
    lda #$81
    sta $dc0d
    lda #$10
    sta $dc04
    lda #0
    sta $dc05
    sta seen
    sed
    lda #$19                            // timer A once
    sta $dc0e
    cli
!:  lda seen
    beq !-
    sei
    cld
    and #$08                            // D was set in the interrupt
    cmp #$08
    Equal()

    php                                 // PHP always saves bits 4 and 5 as 1
    pla
    and #$30
    cmp #$30
    Equal()

    lda #$c0                            // BIT: N and V come from the memory, Z from A AND memory
    sta seen
    lda #$01
    clc
    bit seen
    Flags($01, N|V|Z)

    tsx                                 // the stack: free byte at $0100 + S
    lda #$a7
    pha
    lda $0100,x
    cmp #$a7
    Equal()
    pla
    txa
    ldx #$00                            // it wraps: after $0100 comes $01ff
    txs
    ldy #$3c
    sty $01ff
    tay
    lda #$5b
    pha                                 // to $0100, S is now $ff
    tsx
    cpx #$ff
    bne bad
    pha                                 // to $01ff
    tya
    tax
    txs
    lda $0100
    cmp #$5b
    Equal()
    lda $01ff
    cmp #$5b
    Equal()
    jsr test_frame
passed:                                 //! pal: line=100 hits>=100
    jmp *-3
bad:
    Fail()
irq:
    php
    pla
    ora #1                              // never 0
    sta seen
    lda $dc0d
    jmp $ea81
seen: .byte 0

#import "measure.asm"
```

## constraints
- `CLC` MUST stand before `ADC`, and `SEC` before `SBC`, unless the carry is part of the sum.
- `CMP` with `BCC` and `BCS` is for numbers without sign. For numbers with sign see [../pitfalls.md](../pitfalls.md).
- In decimal mode only A and the carry can be used. Z, N and V follow other rules on this CPU.
- `STA`, `STX`, `STY`, `TXS`, `PHA` and the branches change no flag.
- The stack has 256 bytes and wraps around without a warning: after `$0100` comes `$01FF`.

## verification
- Covers: the tables on this page, in VICE. Real hardware has not been run.
- Every row of the calculations, `CMP`, `BIT`, `PHP`, decimal mode, the decimal flag inside an interrupt, and the stack at its end.
- B in the byte of an interrupt: see [../../irq/overview.md](../../irq/overview.md), where it is run.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects no overflow from `$50` + `$50`.

## links
- every instruction: [instruction-set.md](instruction-set.md)
- addressing: [addressing-modes.md](addressing-modes.md)
- mistakes: [../pitfalls.md](../pitfalls.md)
- interrupts: [../../irq/overview.md](../../irq/overview.md)

## sources
- measurement: [../../scripts/test-vice.ps1](../../scripts/test-vice.ps1) and [../../scripts/lib/measure.asm](../../scripts/lib/measure.asm), run against the example on this page.
- c64ref: [6502/cpu_6502.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/6502/cpu_6502.txt): names of the flags
- The code is this repository's own.
