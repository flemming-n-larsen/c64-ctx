---
type: reference
domain: toolchains
granularity: recipe
verified: vice
summary: "Programs that test themselves: green or red border, exit codes for VICE, raster time as a stripe."
keywords: [self-testing, self-checking test, green border, red border, debugcart, exit code, raster time, automatic test]
---

# Let a program test itself
How to write a small program that runs your routine, compares the results with the right answers and shows green or red in the border. It works on a real C64 too, and VICE can run it without anybody looking at the screen.

## facts
- This is called a self-checking test. The border is a good place for the result: one write to `$D020` is enough, and it can be seen on any screen and in any mode.
- A routine that takes one byte has 256 possible inputs. Test them all. A few chosen ones are not enough: A × 26 / 256 looks like a division by 10 and is right for every number from 0 to 68, but wrong for 69.
- Find the right answers in another way than the routine does. The example divides, and its test counts. If both use the same method, they can have the same error.
- VICE can take the result from the program. With the option `-debugcart`, a write to `$D7FF` ends VICE, and the value becomes the exit code. Without the option, nothing happens.
- Also test the test: put an error into a copy of the routine and see the border turn red. A test that cannot fail says nothing.

## lookup
| you want to | do |
|---|---|
| see if a routine is right | green or red border, as in the first example |
| let a script check it | `-debugcart` and `$D7FF` |
| know how many lines a routine takes | change the border while it runs, as in the second example |
| know how many cycles it takes | [the stopwatch of VICE](vice.md#time-a-piece-of-code-without-changing-it), or `Timed` and `Cycles` in [measure.asm](../scripts/lib/measure.asm) |
| find out what went wrong | keep the input in a register and look with the [monitor](vice.md#commands-of-the-monitor) |
| test with too many inputs to try them all | random numbers: [../effects/rng.md](../effects/rng.md) |

## examples
### green or red
The whole program: [../examples/toolchains/self-testing.asm](../examples/toolchains/self-testing.asm). The test of `divide_10`, which gives A / 10 in X and the rest in A:

```kickass excerpt
start:
    ldy #0                      // the number to divide: every value from 0 to 255
next:
    tya
    jsr divide_10
    cpx tens                    // compare with the right answer
    bne bad
    cmp ones
    bne bad
    inc ones                    // the right answer for the next number, found by counting
    lda ones
    cmp #10
    bne !+
    lda #0
    sta ones
    inc tens
!:  iny
    bne next
good:
    lda #5                      // green
    sta $d020
    lda #0                      // for VICE: exit code 0
    sta $d7ff
passed:                         //! pal: line=0-311 hits>=1000
    jmp passed
bad:                            // Y = the number that went wrong
    lda #2                      // red
    sta $d020
    lda #1                      // for VICE: exit code 1
    sta $d7ff
    jmp *
tens: .byte 0
ones: .byte 0
```

Build it and let VICE run it:

```
java -jar KickAss.jar self-testing.asm
x64sc -default -warp -debugcart -limitcycles 9000000 -autostartprgmode 1 self-testing.prg
```

The exit code is 0 when everything is right and 1 when the program found an error. It is also 1 when the program hangs, because `-limitcycles` then ends VICE. Read it with `echo $?` in a Unix shell. In PowerShell, start VICE with `Start-Process -Wait -PassThru` and read `ExitCode`.

### raster time as a stripe
The old way to see how long a routine takes is to change the border color when it starts and change it back when it ends. The height of the stripe is the time.

```kickass excerpt
loop:
    lda #100                    // in the picture
    jsr wait
    inc $d020                   // another color
    jsr routine
    dec $d020                   // and back
```

![Two grey stripes in the border, one beside the text and one below it](../images/self-testing-stripes.png)

The whole program runs the same routine twice: [../examples/toolchains/raster-time.asm](../examples/toolchains/raster-time.asm). Beside the text it goes from line 100 to line 126. Below the text it goes from line 251 to line 275. The stripe beside the text is longer because of the [bad lines](../concepts/vic-bad-lines.md).

## constraints
- The test sees only what it compares. A routine that also changes a register or a byte it should leave alone passes, unless the test looks at that too.
- Start a program with interrupts many times, at different moments. An error can need a certain start: the interrupt in [../sid/samples-8bit.md](../sid/samples-8bit.md) first failed in only 3 of 12 starts.
- A stripe shows lines, and the routine gets fewer cycles in a line with sprites or in a bad line. Compare two versions of a routine at the same place on the screen: [../vic/timing.md](../vic/timing.md).
- An interrupt during the routine makes the stripe longer. The example switches them off.
- Remove the write to `$D7FF` from the finished program. It lies in the area where the registers of the SID are repeated.
- Green in VICE means "right in VICE". Run the program on a real C64 as well.

## verification
- Covers: `divide_10` with all 256 inputs, and the lines where both stripes end, on PAL in VICE. Real hardware has not been run.
- With `-debugcart` the example ended with exit code 0. A copy that calculates A × 26 / 256 in place of `divide_10` ended with 1, and the monitor showed that it stopped at 69.
- `scripts/test-vice.ps1` runs both programs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- options and monitor of VICE: [vice.md](vice.md)
- how this repository tests its pages: [../STYLE.md](../STYLE.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the examples of this page.
- manual: [VICE manual](https://vice-emu.sourceforge.io/vice_toc.html)
- The code is this repository's own.
