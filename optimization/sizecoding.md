---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "ROM routines that clear, add, copy and set pointers in 3 bytes, with their effects checked; tested."
keywords: [sizecoding, small code, byte saving, KERNAL routines, BASIC ROM routines, BIT trick, $2C]
---

## lookup — clear
| call | sets to 0 | cycles |
|---|---|---:|
| `JSR $F345` | A, `$99` | 17 |
| `JSR $E6FC` | A, `$D3` | 17 |
| `JSR $ABBA` | X, `$13` | 17 |
| `JSR $B785` | X, `$0D`; also Y = A | 19 |
| `JSR $F498` | Y, `$02A1` | 18 |
| `JSR $B8F7` | A, `$61`, `$66` | 20 |
| `JSR $A687` | A, `$10`, `$3E` | 20 |
| `JSR $AF87` | Y, `$62`. Stores A in `$65`, X in `$64` and Y in `$63` first | 26 |

## lookup — add A to a 16-bit number
The carry before the call does not matter.

| call | number | afterwards |
|---|---|---|
| `JSR $A8FC` | `$7A/$7B` | |
| `JSR $B699` | `$35/$36` | |
| `JSR $B5F8` | `$22/$23` | A = low byte, X = high byte, Y = 0 |
| `JSR $B6CB` | `$33/$34` | stores X in `$22` and Y in `$23` |

## lookup — screen and memory
| call | before | effect |
|---|---|---|
| `JSR $E9F0` | X = row | screen address of the row in `$D1/$D2` |
| `JSR $EA24` | `$D1/$D2` | color address of the same place in `$F3/$F4` |
| `JSR $E9FF` | X = row | clears the row |
| `JSR $E8EA` | — | moves the screen up one row; 31,461 cycles |
| `JSR $E544` | — | clears the screen; 37,547 cycles |
| `JSR $A3E8` | X = pages, `$5A/$5B` = last source page, `$58/$59` = last target page | copies X × 256 bytes, last page first |
| `JSR $EEB3` | — | waits 937 cycles, about 1 ms; keeps X and Y |

## lookup — without the ROM
| trick | saves |
|---|---|
| `JMP` instead of `JSR` + `RTS` at the end | 1 byte |
| `.byte $2C` before a 2-byte instruction hides it | 1 byte against `BNE`, 2 against `JMP` |

## examples
Every call in the first three tables except the three slow ones is run, and its effect checked. The program reaches `passed` only when all are right:

```kickass
// ROM routines that save bytes. Each is called, and its effect is checked.
BasicUpstart2(start)

* = $0810
start:
    sei
    // clear one register and one or more bytes
    Clears($f345, List().add($99))
    Is(regA, 0)
    Clears($e6fc, List().add($d3))
    Is(regA, 0)
    Clears($abba, List().add($13))
    Is(regX, 0)
    Clears($b785, List().add($0d))
    Is(regX, 0)
    Is(regY, $55)
    Clears($f498, List().add($02a1))
    Is(regY, 0)
    Clears($b8f7, List().add($61, $66))
    Is(regA, 0)
    Clears($a687, List().add($10, $3e))
    Is(regA, 0)

    // store A, X and Y in a row, and 0 below them
    Call($af87)
    Is($62, 0)
    Is($63, $77)
    Is($64, $66)
    Is($65, $55)

    // add A to a 16-bit number: $12f0 + $55 = $1345
    Adds($a8fc, $7a)
    Adds($b699, $35)
    Adds($b5f8, $22)
    Is(regA, $45)
    Is(regX, $13)
    Adds($b6cb, $33)
    Is($22, $66)                // this one also stores X and Y
    Is($23, $77)

    // pointers to row 5 of the screen and of the colors
    ldx #5
    jsr $e9f0
    Is($d1, <($0400 + 5*40))
    Is($d2, >($0400 + 5*40))
    jsr $ea24
    Is($f3, <($d800 + 5*40))
    Is($f4, >($d800 + 5*40))

    // clear row 5
    lda #1
    sta $0400 + 5*40
    sta $0400 + 5*40 + 39
    ldx #5
    jsr $e9ff
    Is($0400 + 5*40, $20)
    Is($0400 + 5*40 + 39, $20)

    // copy X pages, the last page first
    lda #1
    sta $4000
    lda #2
    sta $42ff
    lda #0
    sta $5a
    sta $58
    lda #>$4200                 // the last of three pages
    sta $5b
    lda #>$6200
    sta $59
    ldx #3
    jsr $a3e8
    Is($6000, 1)
    Is($62ff, 2)

    // $2C hides the next two bytes: two entries, one routine
    jsr two
    Is(regA, 2)
    jsr one
    Is(regA, 1)
passed:                         //! pal: line=0-311 hits>=10
    jmp start
failed:
    inc $d020
    jmp failed

one:
    lda #1
    .byte $2c                   // BIT absolute: skips LDA #2
two:
    lda #2
    sta regA
    rts

.macro Call(routine) {
    lda #$55
    ldx #$66
    ldy #$77
    jsr routine
    sta regA
    stx regX
    sty regY
}
.macro Is(address, value) {
    lda address
    cmp #value
    beq !+
    jmp failed
!:
}
.macro Clears(routine, places) {
    lda #$ff
    .for (var i = 0; i < places.size(); i++) sta places.get(i)
    Call(routine)
    .for (var i = 0; i < places.size(); i++) Is(places.get(i), 0)
}
.macro Adds(routine, number) {
    lda #$f0
    sta number
    lda #$12
    sta number+1
    Call(routine)
    Is(number, $45)
    Is(number+1, $13)
}
regA: .byte 0
regX: .byte 0
regY: .byte 0
```

## constraints
- BASIC and KERNAL ROM MUST be switched in. `$01` is `$37` after start.
- The calls use zero page that BASIC and KERNAL also use. Do not return to BASIC in the middle of its work afterwards.
- `$2C` reads the address made of the two hidden bytes. It MUST NOT be a register that changes when it is read.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects X and Y the other way round after `$B6CB`.
- Cycles are with the display off, `JSR` included. `$E8EA`, `$E544` and `$EEB3` were run and measured on their own.

## links
- fast instead of small: [speed.md](speed.md)
- switching the ROM: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- KERNAL routines: [../kernal/INDEX.md](../kernal/INDEX.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: codebase64.net, [Sizecoding](https://codebase64.net/doku.php?id=base:sizecoding) — CC BY-NC-SA 4.0
