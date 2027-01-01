---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "ROM routines that clear, add, copy and set pointers in 3 bytes, with their effects checked; tested."
keywords: [sizecoding, small code, byte saving, KERNAL routines, BASIC ROM routines, BIT trick, $2C]
---

# Make a program small
The C64's ROM has routines that clear registers, add numbers and set pointers, and calling one takes only 3 bytes. Look up which routine does what, which memory it changes, and how many cycles it takes.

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
The program runs every call in the first three tables, except the three slow ones, and checks its effect. It reaches `passed` only when all are right.

The whole program: [../examples/optimization/sizecoding.asm](../examples/optimization/sizecoding.asm)

## constraints
- BASIC and KERNAL ROM MUST be switched in. `$01` is `$37` after start.
- The calls use zero page addresses that BASIC and KERNAL also use. Afterwards, do not return to BASIC in the middle of its work.
- `$2C` reads from the address made of the two hidden bytes. That address MUST NOT be a register that changes when it is read.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects X and Y the other way round after `$B6CB` fails the test, as it should.
- Cycles were measured with the display off and include the `JSR`. `$E8EA`, `$E544` and `$EEB3` were run and measured separately.

## links
- make a program fast instead of small: [speed.md](speed.md)
- switch the ROM on and off: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- KERNAL routines: [../kernal/README.md](../kernal/README.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Sizecoding](https://codebase64.net/doku.php?id=base:sizecoding), by Gordian — CC BY-NC-SA 4.0
