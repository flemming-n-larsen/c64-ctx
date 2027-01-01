---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Start machine code with RUN: the BASIC line, and what the machine is like at the start."
keywords: [entry point, SYS line, BasicUpstart2, load address, autostart]
---

# Start a program with RUN
How to make a machine code program that starts when the user types `RUN`. The page explains the BASIC line it needs, and what the machine is like when your code begins.

## facts
- A program file starts with two bytes, its load address. Kick Assembler writes them.
- To start with `RUN`, a program needs one BASIC line at `$0801`: `10 SYS 2061`. In Kick Assembler, `BasicUpstart2(start)` makes such a line.
- The line is short, so your code can begin at `$080D`, which is 2061.
- You load a program without the BASIC line with `LOAD "NAME",8,1`, and start it with `SYS` and its address.

## lookup
| address | bytes | means |
|---:|---|---|
| `$0801` | `$0B $08` | address of the next line, `$080B` |
| `$0803` | `$0A $00` | line number 10 |
| `$0805` | `$9E` | token for `SYS` |
| `$0806` | `$32 $30 $36 $31` | "2061" |
| `$080A` | `$00` | end of the line |
| `$080B` | `$00 $00` | end of the program |
| `$080D` | | first byte of the code |

| at the start of the code | |
|---|---|
| `$01` | `$37`: the CPU sees BASIC, KERNAL and I/O |
| interrupts | on; the KERNAL's timer interrupt runs, through `$0314` = `$EA31` |
| `$2B`, `$2C` | `$0801`, the start of the BASIC program |

## examples
The BASIC line is written by hand here, to show its bytes.

```kickass
//! run: cycles=7000000
// The line 10 SYS 2061, by hand. BasicUpstart2(start) makes the same kind of line.
* = $0801
    .word next                  // address of the next line
    .word 10                    // line number
    .byte $9e                   // token for SYS
    .text "2061"                // address of the code in decimal: $080d
    .byte 0                     // end of the line
next:
    .word 0                     // no more lines

* = $080d
start:
    cld
    lda $01                     // what a program finds when BASIC has started it
    cmp #$37                    // BASIC, KERNAL and I/O are seen
    Equal()
    php                         // interrupts are on: bit 2 is clear
    pla
    and #%00000100
    Equal()
    lda $dc0e                   // the KERNAL's timer interrupt is running
    and #1
    bne !+
    Fail()
!:  lda $2b                     // BASIC text starts at $0801
    cmp #$01
    Equal()
    lda $2c
    cmp #$08
    Equal()
    lda $0314                   // the KERNAL's interrupt routine: $ea31
    cmp #$31
    Equal()
    lda $0315
    cmp #$ea
    Equal()
    TestInit()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- The BASIC line MUST be at `$0801`, or `RUN` does not find it.
- To return to BASIC, end with `RTS` and leave the stack, the interrupts, `$01` and BASIC's zero page as they were.
- A program that never returns can use almost all memory. It SHOULD stop the KERNAL's interrupts first; see [../irq/raster-interrupt.md](../irq/raster-interrupt.md).

## verification
- Covers: the results of every step, in VICE. Real hardware has not been run.
- The BASIC line starts the program, and the program checks the last table itself.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with `SYS 2060` fails the test, as it should.

## links
- `$01`: [bank-switch-rom-ram.md](bank-switch-rom-ram.md)
- interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- hello world: [../examples/README.md](../examples/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
