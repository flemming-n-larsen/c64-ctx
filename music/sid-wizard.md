---
type: reference
domain: music
granularity: lookup
verified: source
summary: "The .swm file of SID-Wizard: header, order lists, packed patterns and instruments, with a reader."
keywords: [SID-Wizard, swm, song format, music converter, patterns, order list, trackers]
---

# Song file of SID-Wizard
SID-Wizard is a music editor by Hermit that runs on the C64 itself. This page describes its song file, `.swm`, and the Python program below prints the patterns, instruments and tables of a song.

## facts
- After the two bytes of the load address comes a header of 64 bytes that starts with `SWM1`. The load address has no meaning for the song, and it differs from file to file.
- After the header come order lists, patterns, instruments, chords, tempos and two tempo bytes for each tune, in that order and without gaps.
- The size of each part is stored after it. Read the file from the end, because only then do you know where a part starts.
- A file can hold several tunes. Each has three order lists, and they share patterns and instruments.
- A row takes one byte when it is empty, and up to four with note, instrument, effect and value. Bit 7 tells that another byte follows.
- Note 1 is 16.35 Hz on PAL (C-0), and each number is one semitone. Patterns and instruments count from 1.

## lookup — header
| position | name in the source code | meaning |
|---:|---|---|
| `$00` | | `SWM1` |
| `$04` | `FSPEEDPOS` | calls of play per frame |
| `$0B` | `SWM_DEFP_POS` | length of a new pattern, for the editor |
| `$0C` | `SEQAMOPOS` | number of order lists: 3 for each tune |
| `$0D` | `PTAMOUPOS` | number of patterns |
| `$0E` | `INSTAMPOS` | number of instruments |
| `$0F` | `CHRDLEPOS` | bytes in the chord table |
| `$10` | `TMPLENPOS` | bytes in the table of tempo programs |
| `$13` | `DRIVERTYPE_POS` | which of the players the tune was made for |
| `$14` | `TUNINGTYPE_POS` | tuning: 0 = 440 Hz, 1 = 432 Hz, 2 = just intonation in C |
| `$18` | `AUTHORPOS` | author and title, 40 characters |

## lookup — order list
It is stored as its bytes and then one byte with their number.

| byte | meaning |
|---|---|
| `$01`–`$7F` | play this pattern |
| `$80`–`$9F` | transpose the patterns after it: `$90` is 0, `$91` one semitone up, `$8F` one down |
| `$A0`–`$AF` | volume of the whole tune |
| `$B0`–`$EF` | tempo of this voice |
| `$F0`–`$FD` | nothing: a mark for the composer |
| `$FE` | the tune ends |
| `$FF` | go back; the next byte is the position in this list, or from `$80` another tune |

## lookup — pattern
It is stored as the packed bytes, one byte with the size, and one byte with the number of rows. The size is that of the unpacked bytes and one end byte, so it does not tell how many bytes there are in the file.

Unpack from the end. A byte `$70`–`$77` stands for 2–9 empty rows if the byte before it is 0 or also `$70`–`$77`; otherwise it is an ordinary byte. Go on until you have one byte less than the size. If they give fewer rows than the number of rows says, the rest are empty.

| column | read it when | values |
|---|---|---|
| note | always | 0 nothing, 1–95 note, `$60`–`$6F` vibrato, `$78` glide to the next note, `$79`/`$7A` sync on/off, `$7B`/`$7C` ring modulation on/off, `$7D`/`$7E` GATE on/off |
| instrument | bit 7 of the note is set | 1–62 instrument, `$3F` change the pitch only, from `$40` an effect |
| effect | bit 7 of the instrument is set | `$01`–`$1F` effect with a value, from `$20` effect with its value in the low digit |
| value | the effect is `$01`–`$1F` | |

## lookup — instrument
It is stored without its last `$FF`, then one byte with the number of bytes before it, then a name of 8 characters.

| byte | meaning |
|---:|---|
| 0 | how the note starts, and the type of vibrato |
| 1–2 | attack/decay and sustain/release before the note (hard restart) |
| 3–4 | attack/decay and sustain/release of the note |
| 5–6 | vibrato, and its delay |
| 7–8 | speed of the arpeggio, number of the chord |
| 9 | transpose, signed |
| 10, 11 | where the pulse table and the filter table start, counted from byte 0 |
| 12–14 | where the three tables go on when GATE is switched off |
| 15 | waveform in the first frame |
| 16– | table for waveform and arpeggio, table for pulse width, table for filter |

Each table has rows of three bytes and ends with `$FF`. In the first one they are waveform, pitch and detune. The pitch is `$00`–`$7E` semitones up, `$7F` the next note of the chord, `$81`–`$DF` a fixed note, and `$E0`–`$FF` semitones down. A row that starts with `$FE` goes to the byte named in its second byte.

## lookup — tables at the end
| part | content |
|---|---|
| chords | semitones; each chord ends with `$7E` (go back to the instrument's table) or `$7F` (repeat the chord) |
| tempo programs | frames for each row; the last value of a program has bit 7 set |
| two bytes for each tune | frames for the even and the odd rows. If bit 7 of the first is set, it is used for all rows |

## examples
The program prints everything in the file: [../examples/music/swm-read.py](../examples/music/swm-read.py)

```text
python swm-read.py song.swm
```

Used as a module, `Song(data).rows(number)` gives the rows of a pattern, and `Song(data).orders` the order lists.

## constraints
- You MUST NOT look for `$FF` to find the end of a pattern. That byte is replaced by the size when the file is saved.
- Effects MAY change tempo and pitch. A converter that ignores them gets the notes at the wrong time in some tunes.
- This page is about `.swm` with one SID. Songs for two to four SIDs start with another mark and have more voices.

## verification
- Covers: the positions in the header, compared with Hermit's own description of the format by `scripts/test-sources.ps1`.
- `swm-read.py` read 41 songs that come with SID-Wizard. In each of them it ended exactly after the header, and the 2122 patterns unpacked to the number of rows that is stored with them.
- One of the songs was compared with the player by Hermit in VICE 3.11 on PAL, for 2500 frames. The file gives 296 places where a note or GATE starts, one row in six frames. At 294 of them the player started a note in exactly that frame, with the right waveform. The other two were a glide to a new pitch and a GATE that was on already.
- The pitch was compared on the two voices without chords, and all 217 notes were right.
- Effects, tempo programs and chords are from the manual and the source code, and were not tested.

## links
- the song files of two other editors: [goattracker.md](goattracker.md), [sid-factory-2.md](sid-factory-2.md)
- write your own player: [player.md](player.md)
- hard restart: [hard-restart.md](hard-restart.md)
- the editors: [../tools/music-editors.md](../tools/music-editors.md)

## sources
- source code and manual: [SID-Wizard 1.9](https://github.com/anarkiwi/sid-wizard/tree/60b50d9f31bd77de24402a89855b93c55901dc16/native) by Hermit (Mihály Horváth), in a copy kept by anarkiwi: `SWM-spec.src`, `packdepack.inc` and the user manual. Hermit lets everybody use it for anything.
- format notes: [pysidwizard](https://github.com/anarkiwi/pysidwizard) by anarkiwi, which reads, writes and plays these songs
- measurement: the example songs and `SWP-slowdown` from the same source, played in VICE
