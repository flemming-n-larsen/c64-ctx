---
type: reference
domain: cpu/6502
granularity: recipe
verified: vice
summary: "All addressing modes with cycles, page crossing, and the places where an address wraps around."
keywords: [addressing modes, page crossing, wraparound, indirect indexed, JMP indirect bug, double write]
---

## facts
- An address in page zero takes one byte less and one cycle less than a full address.
- A read with an index costs one cycle more when it crosses into the next page. A write, and `INC` or `ASL` and their like, always pay that cycle.
- In page zero the index never leaves page zero: `LDA $FB,X` with X = `$20` reads `$1B`.
- `INC`, `DEC`, `ASL`, `LSR`, `ROL` and `ROR` on memory write twice: first the old value, then the new one. So `INC $D019` clears the interrupts of the VIC-II.

## lookup
| mode | example | bytes | `LDA` cycles | `STA` cycles | reads |
|---|---|---:|---:|---:|---|
| immediate | `LDA #$12` | 2 | 2 | — | the number itself |
| zero page | `LDA $12` | 2 | 3 | 3 | `$0012` |
| zero page,X | `LDA $12,X` | 2 | 4 | 4 | `$12` + X, inside page zero |
| zero page,Y | `LDX $12,Y` | 2 | 4 | 4 | the same with Y; only `LDX` and `STX` |
| absolute | `LDA $1234` | 3 | 4 | 4 | `$1234` |
| absolute,X or Y | `LDA $1234,X` | 3 | 4, or 5 in the next page | 5 | `$1234` + X |
| (zero page),Y | `LDA ($12),Y` | 2 | 5, or 6 in the next page | 6 | address in `$12`/`$13`, plus Y |
| (zero page,X) | `LDA ($12,X)` | 2 | 6 | 6 | address in `$12` + X and the next byte |

| mode | example | bytes | cycles |
|---|---|---:|---:|
| implied | `INX`, `CLC` | 1 | 2 |
| accumulator | `ASL` | 1 | 2 |
| relative | `BNE` | 2 | 2, 3 when it jumps, 4 when it jumps into another page |
| indirect | `JMP ($1234)` | 3 | 5 |

| trap | what happens |
|---|---|
| `JMP ($12FF)` | the high byte comes from `$1200`, not from `$1300` |
| `LDA ($FF),Y` | the high byte comes from `$00`, the port of the 6510 |
| `LDA $FB,X` with a large X | stays in page zero |
| `LDA.ABS $00FB,X` in Kick Assembler | the long form: goes on into page 1 |

## examples
This is a test of the tables, not a routine to copy.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const ptr = $fb

* = $0810
// ---- test ----
start:
    TestInit()
    ldx #0                      // table: table[i] = i, and the next page i EOR $ff
!:  txa
    sta table,x
    eor #$ff
    sta table + $100,x
    inx
    bne !-

    ldx #$20                    // absolute,X reads: 4 cycles, 5 when the page changes
    Timed(read1)
    cmp #$30
    Equal()
    Cycles(4, 4)
    ldx #$20
    Timed(read2)
    cmp #$10 ^ $ff
    Equal()
    Cycles(5, 5)
    ldx #$20
    Timed(write1)               // writes: always 5
    Cycles(5, 5)
    ldx #$20
    Timed(write2)
    Cycles(5, 5)
    ldx #$20
    Timed(incr1)                // read and write: always 7
    Cycles(7, 7)

    lda #$f0                    // (ptr),Y: 5 cycles, 6 when the page changes
    sta ptr
    lda #>table
    sta ptr+1
    ldy #$05
    Timed(indirect)
    cmp #$f5
    Equal()
    Cycles(5, 5)
    ldy #$20
    Timed(indirect)
    cmp #$10 ^ $ff
    Equal()
    Cycles(6, 6)
    Timed(indirectw)            // writes: always 6
    Cycles(6, 6)

    lda #$77                    // zero page,X stays in zero page: $fb + $20 is $1b
    sta $1b
    lda #$88
    sta $011b
    ldx #$20
    lda $fb,x
    cmp #$77
    Equal()
    lda $00fb,x                 // Kick Assembler uses the short form here too
    cmp #$77
    Equal()
    lda.abs $00fb,x             // the long form goes on into the stack page
    cmp #$88
    Equal()

    lda #$34                    // (zp,X) finds the pointer at $fb + $20 = $1b
    sta $1b
    lda #>table
    sta $1c
    lda ($fb,x)
    cmp #$34
    Equal()

    lda #$56                    // a pointer at $ff has its high byte at $00, in the port!
    sta $ff
    ldy #0
    lda ($ff),y                 // address $2f56: $00 holds $2f
    cmp $2f56
    Equal()

    jmp (vector)                // JMP ($xxff) takes the high byte from $xx00
wrong:
    Fail()
right:
    jmp (good)
ok:

    lda #0                      // INC writes twice: first the old value, then the new one.
    sta $d01a
    lda #$ff
    sta $d019                   // no interrupts waiting
!:  lda $d011                   // wait until the raster interrupt bit comes
    lda $d019
    and #1
    beq !-
    inc $d019                   // the old value clears the bit
    lda $d019
    and #1
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

* = $0c00                       // fixed place: page changes are as in the tables
read1:     lda table + $10,x
           rts
read2:     lda table + $f0,x
           rts
write1:    sta junk + $10,x
           rts
write2:    sta junk + $f0,x
           rts
incr1:     inc junk + $10,x
           rts
indirect:  lda (ptr),y
           rts
indirectw: sta (ptr),y
           rts
good:      .word ok

* = $0d00
        .byte >right            // this is the high byte
* = $0dff
vector: .byte <right            // low byte at $0dff
        .byte >wrong            // $0e00: not used

.align $100
table:  .fill 512, 0
junk:   .fill 512, 0

#import "measure.asm"
```

## constraints
- Put tables that are read with an index inside one page when every cycle counts: `.align $100`.
- A pointer for `JMP ( )` MUST NOT begin at the last byte of a page.
- `LDA $12,Y` does not exist in page zero. The assembler uses the long form instead, with 3 bytes.
- A branch reaches 128 bytes back and 127 bytes forward, counted from the next instruction.
- The double write also hits other chips: `INC $D020` writes the border color twice.

## verification
- Covers: page crossing, wraparound and the double write, in VICE. Real hardware has not been run.
- The cycles of indexed reads and writes with and without a new page, and every trap in the last table.
- The other bytes and cycles are those of [instruction-set.md](instruction-set.md), where all 151 are compared with the source.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with 4 cycles for `STA` absolute,X.

## links
- every instruction: [instruction-set.md](instruction-set.md)
- flags: [registers-flags.md](registers-flags.md)
- page zero on the C64: [../../memory/zero-page.md](../../memory/zero-page.md)
- mistakes: [../pitfalls.md](../pitfalls.md)

## sources
- measurement: [../../scripts/test-vice.ps1](../../scripts/test-vice.ps1) and [../../scripts/lib/measure.asm](../../scripts/lib/measure.asm), run against the example on this page.
- c64ref: [6502/cpu_6502.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/6502/cpu_6502.txt): bytes and cycles
- The code is this repository's own.
