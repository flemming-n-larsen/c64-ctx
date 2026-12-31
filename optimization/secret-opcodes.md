---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "Creative uses of undocumented opcodes, flags and the stack pointer, against the plain way; tested."
keywords: [undocumented opcodes, illegal opcodes, SBX, SAX, DCP, stack pointer, decimal mode, V flag]
---

## lookup — one instruction for two
The bytes and cycles are for the whole row. Every pair gives the same result for all 256 values.

| goal | plain | bytes | cycles | short | bytes | cycles |
|---|---|---:|---:|---|---:|---:|
| X = X + 8 | `TXA` `CLC` `ADC #8` `TAX` | 5 | 8 | `TXA` `SBX #$F8` | 3 | 4 |
| X = low two bits of A, keep A | `TAY` `AND #3` `TAX` `TYA` | 5 | 8 | `LDX #3` `SBX #0` | 4 | 4 |
| store the high half of A, keep A | `TAX` `AND #$F0` `STA` zp `TXA` | 6 | 9 | `LDX #$F0` `SAX` zp | 4 | 5 |
| mask and halve | `AND #$F0` `LSR` | 3 | 4 | `ALR #$F0` | 2 | 2 |
| A = 0 and carry = 0 | `LDA #0` `CLC` | 3 | 4 | `ANC #0` | 2 | 2 |
| A = X = 0 | `LDA #0` `TAX` | 3 | 4 | `LAX #0` | 2 | 2 |
| signed number divided by 4 | `CMP #$80` `ROR`, twice | 6 | 8 | `CMP #$80` `ARR #$FF` `ROR` | 5 | 6 |
| double in memory, and load it | `ASL` zp `LDA` zp | 4 | 8 | `LDA #0` `SLO` zp | 4 | 7 |
| rotate left, and mask with it | `ROL` zp `AND` zp | 4 | 8 | `RLA` zp | 2 | 5 |
| halve, and exclusive-or with it | `LSR` zp `EOR` zp | 4 | 8 | `SRE` zp | 2 | 5 |
| rotate right, and add it | `ROR` zp `ADC` zp | 4 | 8 | `RRA` zp | 2 | 5 |
| add 1, and subtract it | `INC` zp `SEC` `SBC` zp | 5 | 10 | `SEC` `ISC` zp | 3 | 7 |
| 16-bit number minus 1 | `LDA` `BNE` `DEC` `DEC` | 8 | 11 | `LDA #$FF` `DCP` `BNE` `DEC` | 8 | 10 |

## lookup — ordinary instructions, unusual use
| goal | plain | cycles | short | cycles |
|---|---|---:|---|---:|
| rotate 8 bits without the carry between | `ASL` `BCC` `ORA #1` | 5–6 | `CMP #$80` `ROL` | 4 |
| A = A + X | `STX` zp `CLC` `ADC` zp | 8 | `CLC` `ADC` table,X where byte n is n | 6 |
| keep X for later | `STX` zp, `LDX` zp | 6 | `TXS`, `TSX` | 4 |
| fill memory from `$01FF` down | `STA` abs | 4 per byte | `PHA` | 3 per byte |

## lookup — fewer bytes
| goal | plain | bytes | cycles | short | bytes | cycles |
|---|---|---:|---:|---|---:|---:|
| clear the raster flag, keep A | `LDA #1` `STA $D019` | 5 | 6 | `ASL $D019` | 3 | 6 |
| 0–15 to the characters 0–9 and A–F | `AND` `CMP` `BCC` `ADC` `ADC` | 10 | 9–10 | `AND` `SED` `CMP #10` `ADC #$30` `CLD` | 8 | 10 |
| jump when a flag is known | `JMP` | 3 | 3 | for example `BNE` | 2 | 3 |
| skip two bytes, keep all flags | `JMP` | 3 | 3 | `.byte $0C` | 1 | 4 |

## lookup — flags as memory
| flag | use |
|---|---|
| V | A yes or no that stays: `BIT` sets it from bit 6, `CLV` clears it. `LDA`, `CMP`, `INX`, `ASL` and `EOR` do not touch it, but `ADC`, `SBC` and `ARR` do. |
| carry | Survives `LDA`, `STA`, `INX`, `DEX`, `AND`, `ORA`, `EOR`. Decide early, branch late. |
| D | Turns `ADC` into a converter from 0–15 to characters. |

## examples
Each pair is run with all 256 values, A, X, Y, the carry and two bytes are compared, and the cycles are counted. The assembler checks the bytes. The program reaches `passed` only when all are right:

```kickass
// Short ways with undocumented opcodes, flags and the stack pointer.
// Each pair of routines is run with all 256 values and must give the same result.
BasicUpstart2(start)
//! run: cycles=8000000

.const v  = $f9                 // the value that is tried
.const zp = $fb                 // two bytes the routines may change
.const NOT_A = 1                // results that may differ
.const NOT_X = 2
.const NOT_C = 4

* = $0810
start:
    sei
    lda #$0b                    // display off: no bad lines,
    sta $d011                   // but only from the next frame
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
again:
    Pair(store1, store2, 9, 5, NOT_X)
    Pair(step1, step2, 8, 4, NOT_A + NOT_C)
    Pair(minus1, minus2, 11, 10, NOT_A + NOT_C)
    Pair(half1, half2, 4, 2, 0)
    Pair(zero1, zero2, 4, 2, 0)
    Pair(both1, both2, 4, 2, 0)
    Pair(slo1, slo2, 8, 7, 0)
    Pair(rla1, rla2, 8, 5, 0)
    Pair(sre1, sre2, 8, 5, 0)
    Pair(rra1, rra2, 8, 5, 0)
    Pair(isc1, isc2, 10, 7, 0)
    Pair(hex1, hex2, 9, 10, NOT_C)
    Pair(low1, low2, 8, 4, NOT_C)
    Pair(quarter1, quarter2, 8, 6, NOT_C)
    Pair(rotate1, rotate2, 5, 4, NOT_C)
    Pair(sum1, sum2, 8, 9, 0)

    // the stack pointer keeps X: 4 cycles, no memory
    tsx
    stx oldStack
    ldx #$c5
    Begin()
    txs
    tsx
    End(4)
    ldx #$c5
    txs
    ldx #0
    tsx
    cpx #$c5
    jne failed
    // PHA is the fastest store: 3 cycles, and it moves on by itself
    ldx #$3f
    txs
    Begin()
    lda #$77
    .for (var i = 0; i < 64; i++) pha
    End(2 + 64*3)
    ldx #$3f
!:  lda $0100,x
    cmp #$77
    jne failed
    dex
    bpl !-
    ldx oldStack
    txs

    // V is a free yes or no: most instructions do not touch it
    lda #$40
    sta zp
    bit zp                      // V = bit 6
    lda #0
    tax
    inx
    cmp #3
    asl
    eor #$ff
    bvc bad
    clv
    bvs bad

    // $0C skips two bytes and keeps all flags
    lda #0
    sta $02a9                   // it reads this address: the bytes A9 02
    lda #$80                    // N = 1
    .byte $0c
    lda #2                      // skipped
    bpl bad
    cmp #$80
    beq !+
bad:
    jmp failed

    // ASL on $D019 clears the raster flag and keeps A
!:  lda $d012
!:  cmp $d012
    beq !-
    lda #$0b
    sta $d011
    lda #100
    sta $d012
!:  cmp $d012
    bne !-
!:  cmp $d012
    beq !-
    lda $d019
    and #1
    beq bad
    Begin()
    asl $d019
    End(6)                      // LDA #1, STA $D019 takes 6 too, but 5 bytes
    lda $d019
    and #1
    bne bad
    lda #200
!:  cmp $d012                   // report in line 200
    bne !-
passed:                         //! pal: line=200 hits>=4
    jmp again
failed:
    inc $d020
    jmp failed

// ---- the pairs: A = Y = value, X = value + 1, carry clear, zp = value, zp+1 = value eor $5a
store1:                         // store the high half of A, keep A
    tax
    and #$f0
    sta zp
    txa
    rts
store2:
    ldx #$f0
    sax zp
    rts
step1:                          // X = X + 8
    txa
    clc
    adc #8
    tax
    rts
step2:
    txa
    sbx #$f8                    // minus -8
    rts
minus1:                         // 16-bit number minus 1
    lda zp
    bne !+
    dec zp+1
!:  dec zp
    rts
minus2:
    lda #$ff
    dcp zp                      // equal when the low byte went from 0 to $ff
    bne !+
    dec zp+1
!:  rts
half1:                          // mask and halve
    and #$f0
    lsr
    rts
half2:
    alr #$f0
    rts
zero1:                          // A = 0, carry = 0
    lda #0
    clc
    rts
zero2:
    anc #0
    rts
both1:                          // A = X = 0
    lda #0
    tax
    rts
both2:
    lax #0
    rts
slo1:                           // double in memory, and load it
    asl zp
    lda zp
    rts
slo2:
    lda #0
    slo zp
    rts
rla1:                           // rotate left, and mask with it
    rol zp
    and zp
    rts
rla2:
    rla zp
    rts
sre1:                           // halve, and exclusive-or with it
    lsr zp
    eor zp
    rts
sre2:
    sre zp
    rts
rra1:                           // rotate right, and add it
    ror zp
    adc zp
    rts
rra2:
    rra zp
    rts
isc1:                           // add 1, and subtract it
    inc zp
    sec
    sbc zp
    rts
isc2:
    sec
    isc zp
    rts
hex1:                           // 0-15 to the characters 0-9 and A-F
    and #15
    cmp #10
    bcc !+
    adc #6
!:  adc #$30
    rts
hex2:
    and #15
    sed                         // decimal mode does the jump from 9 to A
    cmp #10
    adc #$30
    cld
    rts

low1:                           // X = the two low bits, keep A
    tay
    and #3
    tax
    tya
    rts
low2:
    ldx #3
    sbx #0
    rts
quarter1:                       // divide a signed number by 4
    cmp #$80
    ror
    cmp #$80
    ror
    rts
quarter2:
    cmp #$80
    arr #$ff
    ror
    rts
rotate1:                        // rotate 8 bits: bit 7 becomes bit 0
    asl
    bcc !+
    ora #1
!:  rts
rotate2:
    cmp #$80                    // bit 7 goes to the carry
    rol
    rts
sum1:                           // A = A + X
    stx zp
    clc
    adc zp
    rts
sum2:
    clc
    adc identity,x              // a table where byte n is n
    stx zp                      // (only to end up like the plain one)
    rts

// the bytes of each routine without RTS, checked by the assembler
.macro Bytes(from, next, count) {
    .errorif next - from - 1 != count, "wrong number of bytes"
}
Bytes(store1, store2, 6)
Bytes(store2, step1, 4)
Bytes(step1, step2, 5)
Bytes(step2, minus1, 3)
Bytes(minus1, minus2, 8)
Bytes(minus2, half1, 8)
Bytes(half1, half2, 3)
Bytes(half2, zero1, 2)
Bytes(zero1, zero2, 3)
Bytes(zero2, both1, 2)
Bytes(both1, both2, 3)
Bytes(both2, slo1, 2)
Bytes(slo1, slo2, 4)
Bytes(slo2, rla1, 4)
Bytes(rla1, rla2, 4)
Bytes(rla2, sre1, 2)
Bytes(sre1, sre2, 4)
Bytes(sre2, rra1, 2)
Bytes(rra1, rra2, 4)
Bytes(rra2, isc1, 2)
Bytes(isc1, isc2, 5)
Bytes(isc2, hex1, 3)
Bytes(hex1, hex2, 10)
Bytes(hex2, low1, 8)
Bytes(low1, low2, 5)
Bytes(low2, quarter1, 4)
Bytes(quarter1, quarter2, 6)
Bytes(quarter2, rotate1, 5)
Bytes(rotate1, rotate2, 5)
Bytes(rotate2, sum1, 3)

oldStack: .byte 0
first:    .fill 6, 0

.macro Input() {
    lda v
    sta zp
    eor #$5a
    sta zp+1
}
.macro Run(routine) {           // 13 cycles, 12 for JSR and RTS, and the routine
    ldx v
    inx
    lda v
    ldy v
    clc
    jsr routine
}
.macro Pair(plain, short, cyclesPlain, cyclesShort, ignore) {
    lda #0
    sta v
next:
    Input()
    Run(plain)
    php
    sta first
    stx first+1
    sty first+2
    pla
    and #1
    sta first+3
    lda zp
    sta first+4
    lda zp+1
    sta first+5
    Input()
    Run(short)
    php
    .if ((ignore & NOT_A) == 0) {
        cmp first
        jne failed
    }
    .if ((ignore & NOT_X) == 0) {
        cpx first+1
        jne failed
    }
    cpy first+2
    jne failed
    pla
    .if ((ignore & NOT_C) == 0) {
        and #1
        cmp first+3
        jne failed
    }
    lda zp
    cmp first+4
    jne failed
    lda zp+1
    cmp first+5
    jne failed
    inc v
    beq !+
    jmp next
!:
    lda #$35                    // and the cycles
    sta v
    Input()
    Begin()
    Run(plain)
    End(13 + 12 + cyclesPlain)
    Input()
    Begin()
    Run(short)
    End(13 + 12 + cyclesShort)
}
.pseudocommand jne target {
    beq !+
    jmp target
!:
}
.macro Begin() {
    lda #$ff
    sta $dd04
    sta $dd05
    lda #$11
    sta $dd0e
}
.macro End(expected) {          // stop the timer and compare
    lda #0
    sta $dd0e
    lda $dd04
    ldx $dd05
    cmp #<($ffff - 5 - expected)
    beq !+
    jmp failed
!:  cpx #>($ffff - 5 - expected)
    beq !+
    jmp failed
!:
}

.align $100
identity: .fill 256, i
```

## constraints
- These opcodes work on every NMOS 6510 and 8500, but not on a 65C02 or 65816: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).
- `LAX #` MUST only be used with 0. With other numbers the result is not the same on every machine.
- While the stack pointer holds something else, `JSR`, `RTS` and interrupts MUST NOT happen.
- **Decimal mode goes into interrupts.** With `SED` active, 9 + 1 in the interrupt routine gave `$10`. Use `SEI` around it, or `CLD` first in the interrupt.
- The pairs that name only A or X MAY leave another carry or register than the plain way. The names after each `Pair` in the program say which.
- `$0C` reads the address made of the two skipped bytes.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy where `SBX` adds 7 instead of 8.
- The interrupt in decimal mode was run on its own.

## links
- what each opcode does, and which are stable: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md)
- more tricks: [advanced.md](advanced.md)
- code that changes itself: [self-modifying-code.md](self-modifying-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: codebase64.net, [Advanced optimizing](https://codebase64.net/doku.php?id=base:advanced_optimizing) — CC BY-NC-SA 4.0
- background: NESdev Wiki, [Programming with unofficial opcodes](https://www.nesdev.org/wiki/Programming_with_unofficial_opcodes) and [6502 assembly optimisations](https://www.nesdev.org/wiki/6502_assembly_optimisations)
