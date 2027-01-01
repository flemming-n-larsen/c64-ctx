---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Switch the RESTORE key off by holding the NMI line with CIA 2; tested code."
keywords: [NMI, RESTORE key, NMI lock, disable RESTORE, CIA2 timer]
---

# Switch the RESTORE key off
The RESTORE key can interrupt your program at any time, even after `SEI`. This page shows how to make the key do nothing, with the KERNAL on or off.

## facts
- RESTORE makes an NMI, an interrupt that `SEI` cannot stop. It can break exact timing. With the KERNAL on, RUN/STOP + RESTORE leaves the program.
- The CPU starts an NMI when the NMI line goes from high to low. While the line stays low, no new NMI starts.
- The trick is to let a CIA 2 timer make one NMI, and not to read `$DD0D`. CIA 2 then keeps the line low, and RESTORE has no effect.

## lookup — 20 presses on RESTORE
| program | NMIs from the 20 presses |
|---|---:|
| handler with `RTI`, no lock | 20 |
| lock, KERNAL off, vector `$FFFA` | 0 |
| lock, KERNAL on, vector `$0318` | 0 |
| lock, then `LDA $DD0D` | 20 |

## examples
```kickass
// The RESTORE key does nothing: CIA 2 holds the NMI line, and an NMI needs a new edge.
BasicUpstart2(start)

* = $0810
start:
    sei
    lda #$35                    // BASIC and KERNAL off
    sta $01
    lda #$7f                    // all CIA interrupts off, waiting ones cleared
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    lda #0
    sta nmis
    sta $dd0e                   // stop timer A, then let it end at once
    sta $dd04
    sta $dd05
    lda #$81                    // timer A may make an NMI
    sta $dd0d
    lda #$01
    sta $dd0e
    ldx #0                      // the NMI arrives here
!:  dex
    bne !-

main:
    lda nmis                    // one NMI, and never another
    cmp #1
    bne main
locked:                         //! run: cycles=8000000
                                //! pal: line=0-311 hits>=1000
    jmp main

nmi:                            // $DD0D is not read, so the line stays low
    inc nmis
    rti

nmis: .byte 0
```

## constraints
- To use the lock with the KERNAL on, leave `$01` as it is and set `$0318`/`$0319` instead of `$FFFA`/`$FFFB`.
- Nothing may read `$DD0D` afterwards. Reading it opens the lock.
- With the lock on, CIA 2 cannot make NMIs for the program.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The program only reaches `locked` while exactly one NMI has come.
- The key presses were sent to the VICE window, 20 for each program, and the NMIs were counted in memory. The test does not repeat this.
- A copy that does not switch the timer NMI on fails the test, as it should.

## links
- vectors: [overview.md](overview.md)
- CIA 2: [../io/cia2.md](../io/cia2.md)
- keyboard: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- technique: NMI Lock by Ninja/The Dreams, and the version without KERNAL by Sokrates, both listed on codebase64.net [Interrupts and timing](https://codebase64.net/doku.php?id=base%3Ainterrupts) — CC BY-NC-SA 4.0
- c64ref: [KERNAL disassembly](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt), address `$FE43`.
