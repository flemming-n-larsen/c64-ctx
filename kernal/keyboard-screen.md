---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "Screen and keyboard calls of the KERNAL with their cost in cycles, and a line from the user."
keywords: [CHROUT, GETIN, CHRIN, PLOT, text input, cycles, scroll screen]
---

## facts
- `CHROUT` writes PETSCII at the cursor. The screen itself holds screen codes: see [../charset/screen-codes.md](../charset/screen-codes.md).
- `CHRIN` lets the user write a whole line with cursor and editing. The first call waits for RETURN. Every call then gives one character, and at last 13.
- `GETIN` takes one key from the buffer and never waits.
- The KERNAL is slow on the screen: one letter takes about four lines of raster time.

## lookup
| symbol | address | does | cycles |
|---|---:|---|---:|
| `CHROUT` | `$FFD2` | a letter | 266 |
| `CHROUT` | `$FFD2` | 13, a new line | 219 |
| `CHROUT` | `$FFD2` | 13 in the last row: the screen scrolls | 31680 |
| `CHROUT` | `$FFD2` | 147, clears the screen | 37683 |
| `PLOT` | `$FFF0` | sets the cursor | 108 |
| `GETIN` | `$FFE4` | no key | 18 |
| `GETIN` | `$FFE4` | one key in the buffer | 53 |
| `CHRIN` | `$FFCF` | reads a line | waits |
| `SCREEN` | `$FFED` | size of the screen: X = 40, Y = 25 | |
| `SCNKEY` | `$FF9F` | reads the keyboard; the interrupt of the KERNAL calls it | see [time-irq.md](time-irq.md) |
| `CINT` | `$FF81` | VIC-II and screen as after power on | |

Cycles are without `JSR` and `RTS`, and without bad lines. Registers: [registers.md](registers.md).

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const CHRIN  = $ffcf
.const CHROUT = $ffd2
.const GETIN  = $ffe4
.const SCREEN = $ffed
.const PLOT   = $fff0

* = $0810
// Let the user write a line, with cursor and editing. Out: text in line, X = its length
readline: {
    ldx #0
!:  jsr CHRIN                   // waits for RETURN, then gives the line, one character per call
    cmp #13
    beq !+
    sta line,x
    inx
    bne !-
!:  rts
}
line: .fill 80, 0

// ---- test ----
start:
    lda #1                      // no flashing cursor
    sta $cc
    TestInit()
    jsr SCREEN                  // 40 columns, 25 rows
    cpx #40
    Equal()
    cpy #25
    Equal()
    lda #147                    // clear the screen
    Timed(CHROUT)
    Cycles(37683, 37683)
    sec                         // cursor: row 0, column 0
    jsr PLOT
    cpx #0
    Equal()
    cpy #0
    Equal()

    ldy #20                     // letters in the middle of a row
!:  lda #'A'
    Timed(CHROUT)
    dey
    bne !-
    Cycles(266, 266)
    lda $0400                   // PETSCII $41 is screen code 1
    cmp #1
    Equal()
    lda #13                     // RETURN, no scrolling
    Timed(CHROUT)
    Cycles(219, 219)

    clc                         // set the cursor: row 24, column 0
    ldx #24
    ldy #0
    Timed(PLOT)
    Cycles(108, 108)
    lda #13                     // the screen scrolls
    Timed(CHROUT)
    Cycles(31680, 31680)

    lda #0                      // no key in the buffer
    sta $c6
    Timed(GETIN)
    Cycles(18, 18)
    lda #'X'                    // one key
    sta $0277
    inc $c6
    Timed(GETIN)
    cmp #'X'
    Equal()
    Cycles(53, 53)

    ldx #3                      // "HEY" and RETURN, as if the user wrote it
!:  lda keys,x
    sta $0277,x
    dex
    bpl !-
    lda #4
    sta $c6
    cli
    jsr readline
    sei
    cpx #3
    Equal()
!:  lda line - 1,x
    cmp keys - 1,x
    Equal()
    dex
    bne !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
.encoding "petscii_upper"
keys:   .text "HEY"
        .byte 13

#import "measure.asm"
```

## constraints
- `CHRIN` needs the interrupt of the KERNAL. Without it no key comes, and the program hangs.
- A line has at most 80 characters, two rows.
- If something already stands on the row in front of the cursor, the user can get it too. Start on an empty row.
- Scrolling takes more than one and a half PAL frames. Never let the text reach the last column of the last row while an effect runs.

## verification
- Covers: the cycles in the table and the reading of a line, in VICE. Real hardware has not been run.
- The cycles of every row, the size of the screen, and a line "HEY" through the keyboard buffer.
- `scripts/test-sources.ps1` compares every address with c64ref.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with one cycle less for a letter.

## links
- text with colors: [../tasks/print-to-screen.md](../tasks/print-to-screen.md)
- keys: [../tasks/read-keyboard.md](../tasks/read-keyboard.md)
- codes: [../charset/control-codes.md](../charset/control-codes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): the calls
- The code is this repository's own.
