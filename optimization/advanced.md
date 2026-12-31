---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "Small tricks next to the plain way: same result, fewer cycles; all measured."
keywords: [cycle saving, countdown loop, tail call, LAX, SBX, DCP, 16-bit compare, zero page loop]
---

## lookup
| plain | cycles | trick | cycles |
|---|---:|---|---:|
| 40 rounds up: `INX` `CPX #40` `BNE` | 481 | down: `DEX` `BPL` | 401 |
| `LDA` abs, `TAX` | 6 | `LAX` abs | 4 |
| X − 5: `TXA` `SEC` `SBC #5` `TAX` | 8 | `TXA` `SBX #5` | 4 |
| `DEC` zp, `LDA #`, `CMP` zp | 10 | `LDA #`, `DCP` zp | 7 |
| last call: `JSR` `RTS` | 24 | `JMP` | 15 |
| branch to another page, 40 rounds | 252 | same page | 213 |

## lookup — good to know
| fact | why |
|---|---|
| **A loop in zero page is not faster.** Here both take 573 cycles. | An opcode is read in 1 cycle everywhere. Only the *data* in zero page is faster. |
| Code that changes itself does gain in zero page. | `INC` is 5 cycles there instead of 6: [self-modifying-code.md](self-modifying-code.md). |
| `CMP` destroys the carry. | In a 16-bit subtraction, do not compare between the two `SBC`. |
| After `CMP` and `BCS`, the carry is 0. | `ADC` needs no `CLC`. |
| `CMP` low, `SBC` high compares two 16-bit numbers. | Carry is 1 when the first is larger or equal. Nothing is stored. |
| `LSR` on `$80` gives eight rounds without X or Y. | The bit falls into the carry in round 8, and `ROR` puts it back. |

## examples
Every trick is run, its result checked and its cycles counted. The program reaches `passed` only when all are right:

```kickass
// Tricks and the plain way, side by side: same result, fewer cycles.
BasicUpstart2(start)

.const zp = $fb
.const cases = 5
.const as = List().add($1234, $1234, $1234, $00ff, $8000)
.const bs = List().add($1234, $1235, $1134, $0100, $7fff)

* = $0810
start:
    sei
    lda #$0b                    // display off: no bad lines,
    sta $d011                   // but only from the next frame
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
    ldx #loopEnd-loopHere
!:  lda loopHere-1,x            // a copy of the loop in zero page
    sta $20-1,x
    dex
    bne !-
again:
    // count down to 0: no compare
    Begin()
    ldx #0
!:  sta $4000,x
    inx
    cpx #40
    bne !-
    End(481)
    Begin()
    ldx #39
!:  sta $4000,x
    dex
    bpl !-
    End(401)

    // a loop in zero page is not faster
    Begin()
    jsr loopHere
    End(573)
    Begin()
    jsr $20
    End(573)

    // the same loop, but its branch goes to another page
    Begin()
    jsr inside
    End(213)
    Begin()
    jsr across
    End(252)

    // last call in a routine: JMP instead of JSR + RTS
    Begin()
    jsr outer1
    End(24)
    Begin()
    jsr outer2
    End(15)

    // same value in A and X
    Begin()
    lda value
    tax
    End(6)
    Begin()
    lax value
    End(4)
    lax value
    cpx #$c5
    jne failed
    cmp #$c5
    jne failed

    // X = X - 5
    ldx #20
    Begin()
    txa
    sec
    sbc #5
    tax
    End(8)
    ldx #20
    txa
    sbx #5
    cpx #15
    jne failed
    Begin()
    txa
    sbx #5
    End(4)

    // count down in memory and compare
    lda #10
    sta zp
    Begin()
    dec zp
    lda #9
    cmp zp
    End(10)
    Begin()
    lda #8
    dcp zp
    End(7)
    lda #7
    dcp zp
    jne failed

    // eight rounds without a register
    lda #$80
    sta zp
    ldx #0
!:  inx
    lsr zp
    bcc !-
    ror zp                      // back to $80 for the next time
    cpx #8
    jne failed
    lda zp
    cmp #$80
    jne failed

    // CMP leaves the carry clear when A is smaller: no CLC
    lda #10
    cmp #20
    bcs failed
    adc #5
    cmp #15
    bne failed

    // compare two 16-bit numbers: CMP the low bytes, SBC the high bytes
    ldy #cases-1
!:  lda aLow,y
    cmp bLow,y
    lda aHigh,y
    sbc bHigh,y
    lda #0
    rol                         // 1 when a >= b
    cmp larger,y
    bne failed
    dey
    bpl !-
passed:                         //! pal: line=0-311 hits>=50
    jmp again
failed:
    inc $d020
    jmp failed

.pseudocommand jne target {
    beq !+
    jmp target
!:
}

.macro Begin2() {               // as Begin, but keeps A
    pha
    Begin()
    pla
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

inner:
    rts
outer1:
    jsr inner
    rts
outer2:
    jmp inner

value:  .byte $c5

.align $100
loopHere:
    ldx #40
!:  lda $4000,x
    sta $4100,x
    dex
    bne !-
    rts
loopEnd:
inside:
    ldx #40
!:  dex
    bne !-
    rts
    .align $100
    .fill $fc, 0
across:
    ldx #40
!:  dex                         // the last byte of the page
    bne !-
    rts

aLow:   .fill cases, <as.get(i)
aHigh:  .fill cases, >as.get(i)
bLow:   .fill cases, <bs.get(i)
bHigh:  .fill cases, >bs.get(i)
larger: .fill cases, as.get(i) >= bs.get(i) ? 1 : 0
```

## constraints
- `LAX`, `SBX` and `DCP` are not documented by MOS. They work on every C64, but not on a 65C02 or 65816: [../cpu/6502/illegal-opcodes.md](../cpu/6502/illegal-opcodes.md).
- Loops with `BPL` MUST start at 127 or lower.
- `SBX` subtracts from A **and** X. With `TXA` before it, they are equal.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects a faster loop in zero page.

## links
- big savings first: [speed.md](speed.md)
- tables for multiplication: [../math/multiply.md](../math/multiply.md)
- jump tables: [../tasks/dispatch.md](../tasks/dispatch.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: codebase64.net, [Advanced optimizing](https://codebase64.net/doku.php?id=base:advanced_optimizing) — CC BY-NC-SA 4.0
