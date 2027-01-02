---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "How the SID makes noise: a shift register of 23 bits, how to restart it, and what silences it."
keywords: [SID noise, shift register, LFSR, TEST bit, OSC3, drums, silent noise]
---

# How the noise of the SID works
The noise comes from a shift register of 23 bits. It always gives the same long row of values, and the frequency decides how fast the row is played. This page shows how to calculate the row, how to start it from the beginning, and what can make the noise fall silent.

## facts
- In each step, all bits move one place up. The new bit 0 is bit 22 EOR bit 17 from before the step.
- The register steps once for each 1,048,576 that the oscillator has counted, so 1048576 divided by the frequency value gives the cycles for a step. At `$1000` that is 256 cycles.
- The row repeats after 8,388,607 steps. All bits at 0 is the one state that is not part of it: a register with only zeros stays there.
- With GATE the noise goes on from where it was. A drum is therefore a little different each time it is played.
- TEST does not start the noise again at once. While it is on, the bits slowly become 1. When it is switched off, the register makes one step. A short TEST is only a step.
- Noise together with another waveform empties the register. After two frames of `$F0`, the noise was silent, on both SID models. Only TEST brings it back.

## lookup
| bit at `$D41B` | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| bit of the register | 20 | 18 | 14 | 11 | 9 | 5 | 2 | 0 |

| | value |
|---|---|
| the register after a long TEST | `$7FFFFF` |
| one step later, when TEST is switched off | `$7FFFFE` |
| the first values at `$D41B` | `$FE $FE $FC $FC $FC $F8 $F8 $F8 $F8 $F0` |

| how long TEST must be on, in VICE | 6581 | 8580 |
|---|---:|---:|
| enough | 3 frames | 500 frames, 10 seconds |
| not enough | 2 frames | 400 frames |

On a real chip the time varies.

## examples
The program calculates 256 values and compares them with voice 3. `shift` is one step, and `output` picks out the eight bits.

The whole program: [../examples/sid/noise.asm](../examples/sid/noise.asm)

The most important lines:

```kickass excerpt
// One step: everything moves one bit up, and bit 0 becomes bit 22 EOR bit 17
shift: {
    lda reg+2
    asl                         // bit 22 to bit 7
    sta high
    lda reg+2
    lsr
    lsr                         // bit 17 to carry
    lda #0
    ror
    eor high: #0
    asl                         // carry = the new bit
    rol reg
    rol reg+1
    rol reg+2
    lda reg+2
    and #$7f
    sta reg+2
    rts
}
```

## constraints
- Do not write a control value from `$90` to `$F0` in which noise stands with another waveform. In a player, a bad table of waveforms can do this, and the drums are then gone until the next long TEST.
- A hard restart with TEST for a frame or two does not reset the noise. On an 8580, no normal hard restart does.
- For random numbers, read `$D41B` no more often than the register steps. Else you get the same value again.
- Values that follow each other look alike, because the bits only move. Two values that are 21 steps apart have no bit in common.

## verification
- Covers: 256 values after each start, a short TEST, all waveforms together, and the silence after it, on the 6581 and the 8580 of VICE. Real chips have not been run.
- After the register was emptied, the 8580 of VICE needed TEST twice before the row began at its first value.
- The number of steps before the row repeats was counted with a program in Python.
- A copy that takes bit 18 in place of bit 17 fails the test, as it should.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- the other waveforms: [waveforms.md](waveforms.md)
- the registers: [registers.md](registers.md)
- hard restart: [../music/hard-restart.md](../music/hard-restart.md)
- random numbers from the SID: [../effects/rng.md](../effects/rng.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- the register and its bits: reSID by Dag Lem, [wave.h](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/resid/wave.h) and [wave.cc](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/resid/wave.cc)
- its first description, and that the time of TEST varies: codebase64.net, [Noise waveform](https://codebase64.net/doku.php?id=base:noise_waveform) by Asger Alstrup
