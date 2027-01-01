---
type: reference
domain: cpu
granularity: recipe
verified: vice
summary: "Which CPU runs the program: a 6510, a 65C02 or a 65816, in 13 bytes."
keywords: [detect CPU, 65C02, 65816, SuperCPU, 6510, 8500, 8502]
---

# Which CPU is running?
An accelerator can replace the CPU of the C64 with a newer one that lacks the illegal opcodes. This short routine tells your program whether it runs on a 6510, a 65C02 or a 65816.

## facts
- All original C64s have a 6510 or the later 8500, and the two behave the same. Only an accelerator such as the SuperCPU has another CPU: a 65816.
- This matters for [illegal opcodes](6502/illegal-opcodes.md), which do not exist on the 65816 and the 65C02. A program that uses them can say so instead of crashing.
- The trick: opcode `$1A` adds 1 to A on the newer CPUs and does nothing on a 6510.
- Opcode `$EB` then tells the two newer ones apart. On a 65816 it swaps A with a hidden second byte.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `detect` | which CPU |  | A = 0 and carry clear: 6510, 8500. Carry set: A = 1 is a 65C02, A = 2 a 65816 | 13 | 9 |

The bytes include `RTS`. The cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

## examples
The routine comes first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Which CPU? Out: A = 0 and carry clear: 6510 or 8500. A = 1: 65C02. A = 2: 65816. Carry set for both.
detect: {
    lda #0
    .byte $1a                   // INC A on the newer ones, nothing on a 6510
    cmp #1
    bcc old
    .byte $eb                   // XBA on a 65816: A and B change places. Nothing on a 65C02
    .byte $3a                   // DEC A
    .byte $eb
    .byte $1a                   // INC A
    sec
old:
    rts
}
detect_end:

// ---- test ----
.errorif detect_end - detect != 13, "size"
start:
    TestInit()
    ldx #5
    Timed(detect)
    bcc !+
    jmp test_failed
!:  cmp #0
    Equal()
    cpx #5
    Equal()
    Cycles(9, 9)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
#import "measure.asm"
```

## constraints
- On a 6510, the three opcodes after the first test MUST NOT run. There, `$EB` is an `SBC #` and takes the next byte with it.
- The routine changes A, but not X and Y.

## verification
- Covers: the results and cycles of the routine on this page, in VICE. Real hardware has not been run.
- On a 6510 the test checks the result, flags, X and cycles.
- The same routine was run once by hand in `xscpu64`, the SuperCPU of VICE: A = 2, carry set.
- The result for the 65C02 is from the source, because VICE has no C64 with that CPU.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the branch turned round fails the test, as it should.

## links
- opcodes that only the 6510 has: [6502/illegal-opcodes.md](6502/illegal-opcodes.md)
- model of the SID: [../sid/model-detect.md](../sid/model-detect.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- routine: Ullrich von Bassewitz, codebase64.net, [Detect CPU type](https://codebase64.net/doku.php?id=base:detect_cpu_type) — CC BY-NC-SA 4.0. Here in Kick Assembler.
