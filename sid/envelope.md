---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Attack, decay, sustain and release: all 16 times in cycles, and the shape of the curve."
keywords: [ADSR, envelope, attack, decay, sustain, release, ENV3]
---

# Attack, decay, sustain and release
The envelope controls how the volume of a note rises and falls. Here you can look up how long each setting takes, in cycles and in milliseconds, and see the shape of the curve.

## facts
- The envelope is a number from 0 to 255.
- When GATE goes on, the attack starts and runs up to 255. Then the decay goes down to the sustain level, and the envelope stays there.
- When GATE goes off, the release starts and runs down to 0.
- The attack is a straight line of 255 steps.
- Decay and release are a curve: the lower the level, the longer each step takes. Going from 255 to 0 takes as long as 756 steps, three times the attack.
- The sustain level is 17 × the value: 0, 17, 34 … 255.
- The SID counts all times in cycles of the computer. The times are therefore a little shorter on NTSC.
- A new value for attack, decay or release can take effect up to 33 ms late: see [../music/hard-restart.md](../music/hard-restart.md).

![Envelope of one note: green attack, yellow decay, white sustain, blue release](../images/sid-envelope.png)

One note, read from ENV3 every 5.9 ms: attack (green), decay (yellow), sustain (white), release (blue). The values are 9, 9, 8 and 9.

## lookup
| value | cycles per step | attack, cycles | on PAL | decay or release from 255 to 0, cycles | on PAL |
|---:|---:|---:|---:|---:|---:|
| 0 | 9 | 2295 | 2.3 ms | 6804 | 6.9 ms |
| 1 | 32 | 8160 | 8.3 ms | 24192 | 24.6 ms |
| 2 | 63 | 16065 | 16.3 ms | 47628 | 48.3 ms |
| 3 | 95 | 24225 | 24.6 ms | 71820 | 72.9 ms |
| 4 | 149 | 37995 | 38.6 ms | 112644 | 114 ms |
| 5 | 220 | 56100 | 56.9 ms | 166320 | 169 ms |
| 6 | 267 | 68085 | 69.1 ms | 201852 | 205 ms |
| 7 | 313 | 79815 | 81.0 ms | 236628 | 240 ms |
| 8 | 392 | 99960 | 101 ms | 296352 | 301 ms |
| 9 | 977 | 249135 | 253 ms | 738612 | 750 ms |
| 10 | 1954 | 498270 | 506 ms | 1477224 | 1.50 s |
| 11 | 3126 | 797130 | 809 ms | 2363256 | 2.40 s |
| 12 | 3907 | 996285 | 1.01 s | 2953692 | 3.00 s |
| 13 | 11720 | 2988600 | 3.03 s | 8860320 | 8.99 s |
| 14 | 19532 | 4980660 | 5.06 s | 14766192 | 14.99 s |
| 15 | 31251 | 7969005 | 8.09 s | 23625756 | 23.98 s |

| level | cycles for one step down |
|---|---|
| 255–94 | 1 × the number in the table |
| 93–55 | 2 × |
| 54–27 | 4 × |
| 26–15 | 8 × |
| 14–7 | 16 × |
| 6–1 | 30 × |

## examples
The whole program: [../examples/sid/envelope.asm](../examples/sid/envelope.asm)

## constraints
- The sustain level MUST be set before the decay ends. The decay only takes the time from 255 down to the sustain level, not the whole time in the table.
- A release that starts from a low sustain level is shorter than in the table.
- A program can only read the envelope of voice 3. All three voices are made the same way.
- The first step can come up to one step early or late, because the counter runs all the time.

## verification
- Covers: all times, levels and the picture, with both SID models, in VICE. Real hardware has not been run.
- The test checks all 16 attack times and all 16 decay times, within 1.5 steps, and all 16 sustain levels.
- The picture was compared with a separate model of the curve: no difference in any of the 320 columns.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong step time for value 2 fails the test, as it should.

## links
- registers: [registers.md](registers.md)
- start notes cleanly: [../music/hard-restart.md](../music/hard-restart.md)
- play a note: [play-note.md](play-note.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- registers: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io), Mapping the Commodore 64 and Programmer's Reference Guide.
