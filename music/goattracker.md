---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Export a GoatTracker 2 song to any address, play it, and add sound effects; the .sng format."
keywords: [GoatTracker, gt2reloc, sng, music player, sound effects, zero page]
---

# Use a tune from GoatTracker 2
GoatTracker 2 is a music editor for the PC by Cadaver. This page shows how to export a song to the address you want, play it in your own program with sound effects on top, and how the song file is built.

## facts
- The exported file holds the player and the song. Init is at the start address, with the number of the song in A, counted from 0. Play is 3 bytes later, and you call it once per frame.
- The editor exports with F9. `gt2reloc`, in the same download, does it from the command line, so a build script can export the song each time it changes.
- The player only uses two bytes of zero page, `$FC` and `$FD` unless you choose others. It does not need them between two calls, so save and restore them if your program uses them.
- The packer leaves out the parts of the player that the song does not use. Size and time therefore depend on the song and on the options.
- The song itself is small: here 64 rows for three voices, five instruments and the whole player are 961 bytes.
- The first note sounds in the ninth call of play.
- The player and the files exported from it may be used freely for any purpose, also commercial, says its source code. The editor is under the GPL.

## lookup
One song with six exports, 768 calls of play each:

| `gt2reloc` option | what it does | bytes | cycles for one call |
|---|---|---:|---:|
| none | writes each value to the SID as soon as it is ready | 961 | 355–712 |
| `-B1` | writes one voice at a time | 1015 | 457–807 |
| `-D1` | sound effects, and also `-B1` | 1251 | 475–828 |
| `-C1` | writes to 25 bytes in zero page; you copy them to the SID | 946 | 302–644 |
| `-J0` | writes the values of the frame before, all at once | 1003 | 658–1011 |
| `-I0 -J1` | keeps all of the player | 1689 | |

With an effect started in every 32nd frame, `-D1` took 488–853 cycles. The cycles are without `JSR` and `RTS`, which take 12 together. The copy to the SID is not in the time for `-C1`.

| other option | meaning | without it |
|---|---|---|
| `-W20` | high byte of the start address: `$2000` | `$1000` |
| `-Z40` | first byte in zero page: `$40` | `$FC` |
| `-E1` | one more call that sets the volume | not there |
| `-H1` | the name of the author at start address + `$20` | not there |
| `-S2` | play is called twice per frame | once |

The ending of the output file chooses the format: `.prg`, `.sid` or `.bin`, which has no load address.

| call | registers |
|---|---|
| start + 0 | A = number of the song |
| start + 3 | none |
| start + 6, with `-D1` | A, Y = address of the effect, low byte in A; X = 0, 7 or 14 for voice 1, 2 or 3 |

## lookup — sound effect
| byte | meaning |
|---:|---|
| 0 | attack and decay |
| 1 | sustain and release |
| 2 | pulse width with its digits the other way round: `$08` is `$800` |
| 3– | one step per frame: a note `$82`–`$DF` (D-0 to B-7), and after it a waveform `$01`–`$81` if it changes |
| last | 0 |

An effect takes the voice from the tune until it ends. An effect at a higher address interrupts one at a lower address, and never the other way.

## lookup — song file `.sng`
| part | bytes |
|---|---|
| mark | `GTS5` |
| name, author, copyright | 32 each, filled with zeros |
| number of songs | 1 |
| for each song, three lists of patterns | 1 for the length *n*, then *n* + 1: patterns `$00`–`$CF`, repeat `$D0`–`$DF`, transpose `$E0`–`$FE`, then `$FF` and the place to start again |
| instruments | 1 for their number, then 25 for each: attack/decay, sustain/release, first row in the wave, pulse, filter and speed table, vibrato delay, ticks before the next note, first waveform, name of 16 |
| wave, pulse, filter and speed table | for each 1 for the number of rows, then the left bytes, then the right bytes |
| patterns | 1 for their number, then for each 1 for the rows and 4 for each row: note, instrument, command, parameter |

Notes are `$60` (C-0) to `$BC` (G#7). `$BD` is an empty row, `$BE` ends the note, `$BF` starts it again, and `$FF` ends the pattern. That last row counts as a row.

## examples
The example plays the tune from a raster interrupt and starts an effect every second.

The whole program: [../examples/music/goattracker.asm](../examples/music/goattracker.asm)

The most important lines:

```kickass excerpt
.const INIT   = $1000
.const PLAY   = $1003
.const EFFECT = $1006           // only in a tune exported with sound effects
// ...
music:                          // interrupt: once per frame
    jsr PLAY
    asl $d019
    jmp $ea31

shoot:                          // start the effect on voice 3
    lda #<shot
    ldy #>shot
    ldx #14                     // 0, 7 or 14: voice 1, 2 or 3
    jmp EFFECT

// attack/decay, sustain/release, pulse width with its digits the other way round, then notes and waveforms
shot:
    .byte $0a, $00, $08
    .byte $d0, $81, $c8, $41, $c0, $b8, $b0, $a8, $a0, $98, $90, 0
```

The song is made by a small Python program, [../examples/music/goattracker-song.py](../examples/music/goattracker-song.py). It shows the file format, and it can be the start of a converter. Export it like this:

```text
python goattracker-song.py tune.sng
gt2reloc tune.sng goattracker-tune.bin -W10 -D1
```

## constraints
- In `gt2reloc` 2.77, `-J` works the opposite way of the manual: `-J0` turns full buffering on, and `-J1` leaves it off. `-I0` turns it on too, so write `-I0 -J1` to only keep the whole player.
- Keep the `.sng` file. An exported tune cannot be loaded into the editor again.
- An interrupt that starts an effect MUST NOT come in the middle of play. Call both from the same interrupt, or start the effect with interrupts off.
- A tune in `-C1` format needs 27 bytes of zero page that nothing else uses.
- The tune is made for one speed. On the other video standard, see [pal-ntsc-playback.md](pal-ntsc-playback.md).

## verification
- Covers: two exports in the test, with and without sound effects, and the other options measured the same way, on PAL in VICE. NTSC and real hardware have not been run. The sound was not judged by ear.
- All 150 notes that the song starts in 768 frames were compared with the song: the pitch is within 1 % and the waveform is right, and they come in the calculated frame. This was done with the `-C1` export, where the values can be read.
- The effect was read from an export with `-C1 -D1`: nine notes and two waveforms in nine frames, after two frames of preparation.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the cycles are right. Measured with VICE 3.11 x64sc, Kick Assembler 5.25 and GoatTracker 2.77.
- A copy with another number of cycles fails the test, as it should.
- The table of the song file is from the manual of GoatTracker. Commands, repeat, transpose and the filter table were not used in the test.

## links
- play a tune from an interrupt: [irq-music-player.md](irq-music-player.md)
- sound effects for any tune: [sound-effects.md](sound-effects.md)
- a tune that writes to memory instead of the SID: [tune-integration.md](tune-integration.md)
- hard restart: [hard-restart.md](hard-restart.md)
- other editors: [../tools/music-editors.md](../tools/music-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- manual and source code: Cadaver (Lasse Öörni), [GoatTracker 2.77](https://sourceforge.net/projects/goattracker2/), `readme.txt`, `gt2reloc.c` and `player.s`
