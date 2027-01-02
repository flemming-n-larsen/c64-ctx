---
type: reference
domain: music
granularity: lookup
verified: source
summary: "The .sf2 file of SID Factory II: header blocks, order lists, packed rows and tables, with a reader."
keywords: [SID Factory II, sf2, song format, music converter, sequences, order list, trackers]
---

# Song file of SID Factory II
SID Factory II is a music editor for the PC by JCH, Laxity and others. Its `.sf2` file holds a tune that can be read by your own converter. This page describes the file, and the Python program below prints the notes and the tables of a song.

## facts
- A `.sf2` file is a C64 program file: two bytes with the load address, then memory exactly as the editor had it. The player is inside the file, so the tune can be played without an export.
- At the load address is the word `$1337`, then a row of header blocks. They tell where everything else is, and the addresses differ from player to player.
- In all six tunes tested, init was `$1000` with the number 0 in A, and play was `$1006`. Read both from block 2.
- There are three levels. Each voice has an order list, the order list names sequences, and a sequence holds the rows.
- A sequence is packed. A byte tells how many empty rows follow a note, and it applies to all notes until the next such byte.
- All three voices step one row at the same time. The tempo table says how long a row lasts: 7 is 8 frames. `$7F` ends the table, and it starts over. With `07 05 7F` the rows take 8 and 6 frames in turn.
- Note 48 is 262 Hz on PAL (the C in the middle of a piano), and each number is one semitone.

## lookup — header blocks
A block is a number, its length in one byte, and the data. Number `$FF` ends the row of blocks. Words have the low byte first. Names are screen codes and end with 0.

| block | name in the source code | data |
|---:|---|---|
| 1 | `ID_Descriptor` | player type (1), size (2), name, address of the code (2), its size (2), version (2 or 3) |
| 2 | `ID_DriverCommon` | address of init, stop and play, then 15 words with the addresses of the player's variables, and 4 more bytes |
| 3 | `ID_DriverTables` | one entry for each table, see below; `$FF` ends them |
| 4 | `ID_DriverInstrumentDescriptor` | number of columns in an instrument, then a name for each |
| 5 | `ID_MusicData` | where order lists and sequences are, see below |
| 6 | `ID_TableColorRules` | colors in the editor |
| 7 | `ID_TableInsertDeleteRules` | what the editor corrects when you insert or delete a row |
| 8 | `ID_TableActionRules` | where the editor goes when you press Enter |
| 9 | `ID_DriverInstrumentDataDescriptor` | which tables an instrument points to |

A converter needs blocks 2, 3 and 5. Blocks 6–9 are for the editor, and a file may be without 8 and 9.

## lookup — block 5
| bytes | meaning |
|---:|---|
| 1 | number of voices |
| 2 + 2 | address of the low bytes and of the high bytes of the pointers to the order lists |
| 1 | number of sequences |
| 2 + 2 | address of the low bytes and of the high bytes of the pointers to the sequences |
| 2 + 2 | space for one order list, address of the first |
| 2 + 2 | space for one sequence, address of the first |

## lookup — order list
| byte | meaning |
|---|---|
| `$00`–`$7F` | play this sequence |
| `$80`–`$FD` | transpose the sequences after it: `$A0` is 0, `$AC` is one octave up, `$94` one octave down |
| `$FE` | the tune ends |
| `$FF` | go back; the next byte is the position in this list to go on from |

## lookup — sequence
The bytes of one row come in this order: command, instrument, duration, note. Only the note is always there.

| byte | meaning |
|---|---|
| `$00` | the note ends (`---` in the editor) |
| `$01`–`$6F` | note |
| `$70`–`$7D` | not used |
| `$7E` | the note goes on (`+++` in the editor) |
| `$7F` | end of the sequence |
| `$80`–`$8F` | 0–15 more rows after each note, until the next duration |
| `$90`–`$9F` | the same, and the next note is tied to the one before it. Notes after that one are not tied |
| `$A0`–`$BF` | instrument 0–31 |
| `$C0`–`$FF` | command 0–63, a row in the table of commands |

## lookup — one table in block 3
| bytes | meaning |
|---:|---|
| 1 | type: `$80` instruments, `$81` commands, `$00` other |
| 1 | number of the table |
| 1 | width of the text field in the editor |
| | name, ends with 0 |
| 1 | 0 = row after row, 1 = column after column |
| 4 | rules for the editor |
| 2 | address |
| 2 | columns |
| 2 | rows |
| 1 | rows visible in the editor |

What the columns mean depends on the player. In player 11 an instrument has six: attack/decay, sustain/release, flags, and the first row in the filter, pulse and wave table. Each player has its own [note file](https://github.com/Chordian/sidfactory2/tree/c0d58bb91fdc0a39419bd592e1fdbedc70989f40/dist/documentation).

## examples
The program prints the rows of all voices and then the tables: [../examples/music/sf2-read.py](../examples/music/sf2-read.py)

```text
python sf2-read.py song.sf2 500
```

Used as a module, `Song(data).rows(voice)` gives one item for each row, already with the transpose from the order list. That is the place to start a converter.

## constraints
- Read addresses from the blocks. Player 11 has its first order list at other addresses than player 12, and the load address differs too.
- The notes alone do not give the sound of the tune. Wave tables and commands change the pitch inside a note, and they belong to the player.
- A player MAY skip blocks it does not know by their length, and a reader MUST do the same.
- The file is for editing. For a demo or a game, pack the tune in the editor: that removes what the tune does not use and moves it to the address you choose.
- The source code is under the GPL. The tunes that come with the editor belong to their composers.

## verification
- Covers: the block numbers and the bytes in a sequence, compared with the source code of the editor by `scripts/test-sources.ps1`.
- `sf2-read.py` was compared with the player inside the file, in VICE 3.11 on PAL. Six tunes from the editor's own collection ran for 2500 frames each (players 11.00, 11.03, 12 and 14). All 8199 rows had the right note, instrument and command, and the right sequence and transpose. The 186 tied notes were the ones the player ties.
- The attack, decay, sustain and release that reached the SID were those of the instrument at every new note. The pitch was compared at the same notes, and it only differed in two tunes where a command changes it.
- Files with more than one song or for more than one SID were not tested, and neither were `$FE` and the other players. The end of a file holds extra data for the editor, such as names of instruments; it is not described here.

## links
- export a tune from another editor, and its file format: [goattracker.md](goattracker.md)
- play a tune from an interrupt: [irq-music-player.md](irq-music-player.md)
- write your own player: [player.md](player.md)
- the editors: [../tools/music-editors.md](../tools/music-editors.md)

## sources
- source code: [SID Factory II](https://github.com/Chordian/sidfactory2/tree/c0d58bb91fdc0a39419bd592e1fdbedc70989f40) by Thomas Egeskov Petersen (Laxity), Jens-Christian Huus (JCH), Michel de Bree and Thomas Jansson: `driver_info.h`, `driver_info.cpp`, `datasource_sequence.cpp` and `datasource_orderlist.cpp`
- manual: notes for each player in `dist/documentation` of the same repository
- measurement: the tunes in `SIDFactoryII/music` of the same repository, played in VICE
