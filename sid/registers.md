---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "All 29 SID registers, their bits, and what can be read back."
keywords: [SID registers, 6581, 8580, control register, D418]
---

## facts
- The SID is at `$D400`. It has three voices with the same seven registers, one filter and one volume. The older chip is the 6581, the newer the 8580.
- Only the last four registers can be read: the two paddles, and the oscillator (OSC3) and the envelope (ENV3) of voice 3.
- **Reading any other register gives the value that was written last, to any SID register.** So `LDA $D418` can look right in a test. Keep your own copy of the volume and of the control registers.
- The oscillator runs also when GATE is off and when voice 3 is switched off in `$D418`. That makes voice 3 a free source of random numbers and of slow waves.
- The same registers come again every 32 bytes until `$D7FF`.

## lookup
Voice 1 is at `$D400`, voice 2 at `$D407`, voice 3 at `$D40E`.

| voice 1 | voice 2 | voice 3 | bits | content |
|---|---|---|---|---|
| `$D400` | `$D407` | `$D40E` | 7–0 | frequency, low byte |
| `$D401` | `$D408` | `$D40F` | 7–0 | frequency, high byte |
| `$D402` | `$D409` | `$D410` | 7–0 | pulse width, low byte |
| `$D403` | `$D40A` | `$D411` | 3–0 | pulse width, high bits: 0 to 4095 |
| `$D404` | `$D40B` | `$D412` | 7–0 | control, see below |
| `$D405` | `$D40C` | `$D413` | 7–4, 3–0 | attack, decay |
| `$D406` | `$D40D` | `$D414` | 7–4, 3–0 | sustain, release |

| address | bits | content |
|---|---|---|
| `$D415` | 2–0 | filter cutoff, bits 2–0 |
| `$D416` | 7–0 | filter cutoff, bits 10–3 |
| `$D417` | 7–4 | resonance |
| | 3 | 1: the audio input goes through the filter |
| | 2, 1, 0 | 1: voice 3, 2, 1 goes through the filter |
| `$D418` | 7 | 1: voice 3 is switched off |
| | 6, 5, 4 | 1: high-pass, band-pass, low-pass |
| | 3–0 | volume |
| `$D419` | 7–0 | paddle X, read only; 255 without a paddle |
| `$D41A` | 7–0 | paddle Y, read only; 255 without a paddle |
| `$D41B` | 7–0 | OSC3: the waveform of voice 3, read only |
| `$D41C` | 7–0 | ENV3: the envelope of voice 3, read only |

### control

| bit | value | name | when it is 1 |
|---:|---:|---|---|
| 7 | `$80` | noise | noise |
| 6 | `$40` | pulse | pulse |
| 5 | `$20` | sawtooth | sawtooth |
| 4 | `$10` | triangle | triangle |
| 3 | `$08` | TEST | the oscillator stands at 0 |
| 2 | `$04` | RING | the voice before turns the triangle over |
| 1 | `$02` | SYNC | the voice before starts this oscillator again |
| 0 | `$01` | GATE | 1 starts attack and decay, 0 starts release |

The voice before is voice 3 for voice 1, voice 1 for voice 2, and voice 2 for voice 3.

## examples
A test of the statements above that a program can check.

The whole program: [../examples/sid/registers.asm](../examples/sid/registers.asm)

## constraints
- The volume in `$D418` MUST NOT be 0, or nothing is heard.
- The filter bits and the volume share `$D418`. A write to one MUST also hold the other.
- Set all registers to 0 before the first note. The SID can still hold values from another program.
- Pulse width 0 gives no sound: the output is always high. See [waveforms.md](waveforms.md).
- The repetitions from `$D420` on SHOULD NOT be used. With a second SID in the computer, that can be its address.

## verification
- Covers: what a program can read back, with both SID models, in VICE. Real hardware has not been run.
- Tested: the paddle registers without paddles, a read of another register, OSC3 with GATE off and with bit 7 of `$D418`, TEST, frequency 0, pulse widths 0 and 4095, and all 31 repetitions.
- The other rows of the tables cannot be read back by a program. They were compared with the two manuals in `## sources`.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all of them are right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that looks for the registers every 16 bytes.

## links
- waveforms: [waveforms.md](waveforms.md)
- attack, decay, sustain, release: [envelope.md](envelope.md)
- notes: [frequency-table.md](frequency-table.md)
- play a note: [play-note.md](play-note.md)
- which SID is it: [model-detect.md](model-detect.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
